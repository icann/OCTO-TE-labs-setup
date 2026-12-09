#!/bin/bash
#
# PHP package, service, and nginx routing security controls.
#

PHP_MINIMUM_SECURE_VERSION="${PHP_MINIMUM_SECURE_VERSION:-8.3.6-0ubuntu0.24.04.13}"
PHP_FPM_PACKAGE="${PHP_FPM_PACKAGE:-php8.3-fpm}"
PHP_FPM_SERVICE="${PHP_FPM_SERVICE:-php8.3-fpm.service}"
PHP_FPM_SOCKET="${PHP_FPM_SOCKET:-/run/php/php-fpm.sock}"
PHP_APT_LOCK_TIMEOUT_SECONDS="${PHP_APT_LOCK_TIMEOUT_SECONDS:-300}"
PHP_APT_UPDATE_TIMEOUT="${PHP_APT_UPDATE_TIMEOUT:-5m}"
PHP_APT_INSTALL_TIMEOUT="${PHP_APT_INSTALL_TIMEOUT:-10m}"
# Limits for local HTTP authorization checks; these are not fixed waits.
PHP_HTTP_CONNECT_TIMEOUT_SECONDS="${PHP_HTTP_CONNECT_TIMEOUT_SECONDS:-3}"
PHP_HTTP_MAX_TIME_SECONDS="${PHP_HTTP_MAX_TIME_SECONDS:-10}"

PHP_RUNTIME_PACKAGES=(
    php8.3-cli
    php8.3-common
    php8.3-fpm
    php8.3-opcache
    php8.3-readline
)

wait_for_apt_locks () {
    local elapsed=0
    local interval=5
    local lock
    local busy
    local -a locks=(
        /var/lib/apt/lists/lock
        /var/lib/dpkg/lock
        /var/lib/dpkg/lock-frontend
    )

    if ! command -v fuser >/dev/null 2>&1; then
        echo "WARNING: fuser is unavailable; APT will perform its own lock checks." >&2
        return 0
    fi

    while true; do
        busy=0

        for lock in "${locks[@]}"; do
            if [ -e "$lock" ] && fuser "$lock" >/dev/null 2>&1; then
                busy=1
            fi
        done

        if [ "$busy" -eq 0 ]; then
            return 0
        fi

        if [ "$elapsed" -ge "$PHP_APT_LOCK_TIMEOUT_SECONDS" ]; then
            echo "ERROR: APT/DPKG locks remained busy for ${elapsed} seconds." >&2

            for lock in "${locks[@]}"; do
                if [ -e "$lock" ]; then
                    fuser -v "$lock" 2>&1 || true
                fi
            done

            return 1
        fi

        echo "Waiting for APT/DPKG locks: ${elapsed}/${PHP_APT_LOCK_TIMEOUT_SECONDS}s"
        sleep "$interval"
        elapsed=$((elapsed + interval))
    done
}

pause_apt_background_updates () {
    echo "Pausing automatic APT activity during platform provisioning..."

    systemctl stop \
        apt-daily.timer \
        apt-daily-upgrade.timer \
        >/dev/null 2>&1 \
        || true

    timeout 2m \
        systemctl stop \
            apt-daily.service \
            apt-daily-upgrade.service \
        >/dev/null 2>&1 \
        || true

    wait_for_apt_locks
}

resume_apt_background_updates () {
    echo "Restoring automatic APT timers..."

    systemctl start \
        apt-daily.timer \
        apt-daily-upgrade.timer \
        >/dev/null 2>&1 \
        || true
}

refresh_apt_metadata_strict () {
    echo "Refreshing APT metadata with strict error handling..."

    if ! wait_for_apt_locks; then
        return 1
    fi

    if ! timeout "$PHP_APT_UPDATE_TIMEOUT" \
        apt-get \
            -o Acquire::Retries=3 \
            -o Acquire::http::Timeout=30 \
            -o Acquire::https::Timeout=30 \
            -o DPkg::Lock::Timeout="$PHP_APT_LOCK_TIMEOUT_SECONDS" \
            --error-on=any \
            -yq \
            update; then
        echo "ERROR: strict APT metadata refresh failed." >&2
        return 1
    fi

    echo "Strict APT metadata refresh: OK"
}

validate_secure_php_candidate () {
    local candidate
    local policy_output
    local policy_status

    # Read the complete producer output before parsing it. An early-exiting
    # consumer can otherwise terminate apt-cache with SIGPIPE under pipefail.
    if policy_output=$(LC_ALL=C apt-cache policy "$PHP_FPM_PACKAGE"); then
        :
    else
        policy_status=$?
        echo "ERROR: unable to read APT policy for $PHP_FPM_PACKAGE; status=$policy_status." >&2
        return "$policy_status"
    fi

    if ! candidate=$(
        LC_ALL=C awk '
            $1 == "Candidate:" {
                candidate_count++
                candidate_value = $2
            }
            END {
                if (candidate_count != 1 || candidate_value == "") {
                    exit 1
                }
                print candidate_value
            }
        ' <<< "$policy_output"
    ); then
        echo "ERROR: unable to parse exactly one APT candidate for $PHP_FPM_PACKAGE." >&2
        return 1
    fi

    if [ -z "$candidate" ] || [ "$candidate" = "(none)" ]; then
        echo "ERROR: no candidate is available for $PHP_FPM_PACKAGE." >&2
        return 1
    fi

    echo "$PHP_FPM_PACKAGE candidate: $candidate"
    echo "Minimum secure PHP version: $PHP_MINIMUM_SECURE_VERSION"

    if ! dpkg --compare-versions \
        "$candidate" ge "$PHP_MINIMUM_SECURE_VERSION"; then
        echo "ERROR: APT exposes a vulnerable PHP-FPM candidate: $candidate" >&2
        return 1
    fi

    echo "Secure PHP-FPM candidate: OK"
}

validate_secure_php_packages () {
    local package
    local version
    local failed=0

    for package in "${PHP_RUNTIME_PACKAGES[@]}"; do
        if ! version=$(
            dpkg-query -W \
                -f='${Version}' \
                "$package" \
                2>/dev/null
        ); then
            echo "ERROR: required PHP package is not installed: $package" >&2
            failed=1
            continue
        fi

        if dpkg --compare-versions \
            "$version" ge "$PHP_MINIMUM_SECURE_VERSION"; then
            echo "$package $version: PATCHED"
        else
            echo "$package $version: VULNERABLE" >&2
            failed=1
        fi
    done

    if [ "$failed" -ne 0 ]; then
        return 1
    fi

    echo "Installed PHP package set: PATCHED - OK"
}

validate_secure_php_runtime () {
    local socket_path

    if ! validate_secure_php_packages; then
        return 1
    fi

    if ! systemctl is-active --quiet "$PHP_FPM_SERVICE"; then
        echo "ERROR: $PHP_FPM_SERVICE is not active." >&2
        return 1
    fi

    socket_path=$(readlink -f "$PHP_FPM_SOCKET" 2>/dev/null || true)

    if [ -z "$socket_path" ] || [ ! -S "$socket_path" ]; then
        echo "ERROR: PHP-FPM socket is unavailable: $PHP_FPM_SOCKET" >&2
        return 1
    fi

    echo "PHP-FPM runtime: active and patched - OK"
}

install_secure_php_runtime () {
    if ! validate_secure_php_candidate; then
        systemctl stop "$PHP_FPM_SERVICE" >/dev/null 2>&1 || true
        return 1
    fi

    if ! wait_for_apt_locks; then
        return 1
    fi

    if ! DEBIAN_FRONTEND=noninteractive \
        timeout "$PHP_APT_INSTALL_TIMEOUT" \
        apt-get \
            -o DPkg::Lock::Timeout="$PHP_APT_LOCK_TIMEOUT_SECONDS" \
            -yq \
            install \
            "${PHP_RUNTIME_PACKAGES[@]}"; then
        echo "ERROR: secure PHP runtime installation failed." >&2
        return 1
    fi

    systemctl enable "$PHP_FPM_SERVICE"
    systemctl restart "$PHP_FPM_SERVICE"

    validate_secure_php_runtime
}

_validate_php_http_timeouts () {
    local name
    local value

    for name in PHP_HTTP_CONNECT_TIMEOUT_SECONDS PHP_HTTP_MAX_TIME_SECONDS; do
        value="${!name:-}"
        if [[ ! "$value" =~ ^[1-9][0-9]?$ ]] || [ "$value" -gt 60 ]; then
            echo "ERROR: $name must be an integer from 1 to 60 seconds." >&2
            return 1
        fi
    done

    if [ "$PHP_HTTP_CONNECT_TIMEOUT_SECONDS" -gt "$PHP_HTTP_MAX_TIME_SECONDS" ]; then
        echo "ERROR: PHP HTTP connection timeout exceeds the total request timeout." >&2
        return 1
    fi
}

_php_curl () {
    if ! _validate_php_http_timeouts; then
        return 1
    fi

    # Ignore curlrc and proxies so local checks cannot inherit extra retries,
    # redirects, credentials, or an external proxy from the execution context.
    command curl --disable \
        --noproxy '*' \
        --connect-timeout "$PHP_HTTP_CONNECT_TIMEOUT_SECONDS" \
        --max-time "$PHP_HTTP_MAX_TIME_SECONDS" \
        --retry 0 \
        "$@"
}

_php_https_status () {
    local path="$1"
    local username="${2:-}"
    local password="${3:-}"
    local -a curl_args=(
        --insecure
        --silent
        --show-error
        --resolve "${DOMAIN}:443:127.0.0.1"
        --output /dev/null
        --write-out '%{http_code}'
    )

    if [ -n "$username" ]; then
        curl_args+=(--user "${username}:${password}")
    fi

    _php_curl \
        "${curl_args[@]}" \
        "https://${DOMAIN}${path}"
}

_expect_php_https_status () {
    local path="$1"
    local expected="$2"
    local username="${3:-}"
    local password="${4:-}"
    local actual

    if ! actual=$(
        _php_https_status \
            "$path" \
            "$username" \
            "$password"
    ); then
        echo "ERROR: request failed for $path." >&2
        return 1
    fi

    printf '%-32s expected=%s actual=%s\n' \
        "$path" \
        "$expected" \
        "$actual"

    if [ "$actual" != "$expected" ]; then
        echo "ERROR: unexpected HTTP status for $path." >&2
        return 1
    fi
}

validate_php_web_security () {
    local group
    local group_password
    local labuser_password
    local cross_group_password
    local default_status
    local default_body

    echo "Validate - patched PHP runtime and nginx authorization"
    if ! _validate_php_http_timeouts; then
        return 1
    fi

    if [ -z "${DOMAIN:-}" ] || [ -z "${NETWORKS:-}" ]; then
        echo "ERROR: DOMAIN and NETWORKS must be configured." >&2
        return 1
    fi

    if ! validate_secure_php_runtime; then
        return 1
    fi

    if ! nginx -t; then
        echo "ERROR: nginx configuration validation failed." >&2
        return 1
    fi

    if ! systemctl is-active --quiet nginx; then
        echo "ERROR: nginx is not active." >&2
        return 1
    fi

    _expect_php_https_status "/grp1/" 401 || return 1
    _expect_php_https_status "/grp1/index.php" 401 || return 1
    _expect_php_https_status "/grp1/index.php/extra" 404 || return 1
    _expect_php_https_status "/not-allowed.php" 404 || return 1

    labuser_password=$(get_labuser_password)

    if [ -z "$labuser_password" ]; then
        echo "ERROR: labuser password is unavailable." >&2
        return 1
    fi

    for group in $(seq 1 "$NETWORKS"); do
        group_password=$(get_grp_password "$group")

        if [ -z "$group_password" ]; then
            echo "ERROR: password is unavailable for grp${group}." >&2
            return 1
        fi

        _expect_php_https_status \
            "/grp${group}/index.php" \
            200 \
            "grp${group}" \
            "$group_password" \
            || return 1

        _expect_php_https_status \
            "/grp${group}/index.php" \
            200 \
            labuser \
            "$labuser_password" \
            || return 1

        unset group_password
    done

    cross_group_password=$(get_grp_password 2)

    _expect_php_https_status \
        "/grp1/index.php" \
        401 \
        grp2 \
        "$cross_group_password" \
        || return 1

    unset cross_group_password labuser_password

    if ! default_status=$(
        _php_curl \
            --silent \
            --show-error \
            --output /dev/null \
            --write-out '%{http_code}' \
            http://127.0.0.1/index.php
    ); then
        echo "ERROR: default protocol endpoint request failed." >&2
        return 1
    fi

    echo "/index.php (default vhost) expected=200 actual=$default_status"

    if [ "$default_status" != "200" ]; then
        echo "ERROR: unexpected HTTP status for the default protocol endpoint." >&2
        return 1
    fi

    if ! default_body=$(
        _php_curl \
            --silent \
            --show-error \
            http://127.0.0.1/index.php
    ); then
        echo "ERROR: default protocol endpoint body request failed." >&2
        return 1
    fi

    if ! printf '%s\n' "$default_body" \
        | grep -Fq 'You connected over IPv4'; then
        echo "ERROR: default protocol endpoint returned unexpected content." >&2
        return 1
    fi

    if ! default_status=$(
        _php_curl \
            --silent \
            --show-error \
            --output /dev/null \
            --write-out '%{http_code}' \
            http://127.0.0.1/not-allowed.php
    ); then
        echo "ERROR: blocked default PHP request failed." >&2
        return 1
    fi

    echo "/not-allowed.php (default vhost) expected=404 actual=$default_status"

    if [ "$default_status" != "404" ]; then
        echo "ERROR: unexpected HTTP status for blocked default PHP." >&2
        return 1
    fi

    echo "Done - Validate patched PHP runtime and nginx authorization"
}
