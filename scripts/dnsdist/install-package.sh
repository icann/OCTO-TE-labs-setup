#!/usr/bin/env bash
# Run only inside the dedicated dnsdist container, before its first start.
# Installs the current revision from one explicitly approved vendor series.
# It deliberately leaves dnsdist masked; the lifecycle enables it only after
# installing the LAB Lua and persistent systemd drop-in.

_dnsdist_candidate () {
    # Read the entire producer output; do not cause SIGPIPE under pipefail.
    awk '$1 == "Candidate:" { count++; value=$2 }
         END { if (count != 1 || value == "" || value == "(none)") exit 1;
               print value }'
}

_dnsdist_candidate_origin () {
    local candidate="$1" repository="$2" suite="$3"
    awk -F '|' -v version="$candidate" -v repository="$repository" -v suite="$suite" '
        {
            for (n=1; n<=NF; n++) gsub(/^[ \t]+|[ \t]+$/, "", $n);
            if ($1 == "dnsdist" && $2 == version) {
                split($3, fields, /[ \t]+/);
                if (fields[1] == repository && fields[2] == suite "/main") found=1;
            }
        }
        END { exit !found }'
}

install_dnsdist_package () (
    set +x
    set -euo pipefail
    export LC_ALL=C DEBIAN_FRONTEND=noninteractive
    umask 022

    fail () { echo "ERROR: $*" >&2; exit 1; }
    [ "$(id -u)" -eq 0 ] || fail "run the dnsdist installer as root."
    [ "$#" -eq 1 ] || fail "usage: install-package.sh <package-source.env>"
    policy=$(readlink -f -- "$1")
    [ -f "$policy" ] && [ ! -L "$1" ] || fail "policy must be a regular, non-symlink file."
    [ "$(stat -c %u "$policy")" = 0 ] || fail "policy is not owned by root."
    mode=$(stat -c %a "$policy")
    (( (8#$mode & 8#022) == 0 )) || fail "policy is writable by group or others."

    # The policy is a trusted repository artifact staged by the lifecycle.
    . "$policy"
    for variable in DNSDIST_SOURCE_POLICY_VERSION DNSDIST_VALIDATED_PLATFORM \
        DNSDIST_RELEASE_SERIES DNSDIST_REPOSITORY_URL DNSDIST_KEY_URL \
        DNSDIST_KEY_FINGERPRINT
    do
        [ -n "${!variable:-}" ] || fail "policy value is missing: $variable"
    done
    [ "$DNSDIST_SOURCE_POLICY_VERSION" = 1 ] || fail "unsupported source-policy schema."
    [[ "$DNSDIST_RELEASE_SERIES" =~ ^[0-9]+\.[0-9]+$ ]] || fail "invalid release series."
    [[ "$DNSDIST_KEY_FINGERPRINT" =~ ^[0-9A-F]{40}$ ]] || fail "invalid key fingerprint."
    [[ "$DNSDIST_REPOSITORY_URL" =~ ^https://[a-zA-Z0-9.-]+/[a-zA-Z0-9/_-]+$ ]] \
        || fail "repository must be an explicit HTTPS URL."
    [[ "$DNSDIST_KEY_URL" =~ ^https://[a-zA-Z0-9./_-]+$ ]] || fail "invalid HTTPS key URL."

    . /etc/os-release
    architecture=$(dpkg --print-architecture)
    platform="${ID}:${VERSION_ID}:${VERSION_CODENAME:-}:${architecture}"
    [ "$platform" = "$DNSDIST_VALIDATED_PLATFORM" ] \
        || fail "unvalidated platform: $platform; review package-source.env before proceeding."
    suite="${VERSION_CODENAME}-dnsdist-${DNSDIST_RELEASE_SERIES//./}"
    origin="${DNSDIST_REPOSITORY_URL#https://}"
    origin="${origin%%/*}"

    for tool in curl gpg timeout apt-get apt-cache dpkg-query systemctl flock; do
        command -v "$tool" >/dev/null || fail "required command is missing: $tool"
    done
    if systemctl is-active --quiet dnsdist.service; then
        fail "refusing to run the bootstrap installer over an active dnsdist service."
    fi

    # P1 requires rebuilt templates. Do not silently edit inherited vendor
    # sources or recover a partially prepared legacy hostX in place.
    source_file=/etc/apt/sources.list.d/octo-te-dnsdist.list
    for file in /etc/apt/sources.list /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do
        [ -f "$file" ] || continue
        [ "$file" = "$source_file" ] && continue
        if grep -Fq 'repo.powerdns.com' "$file"; then
            fail "legacy or competing PowerDNS source in $file; rebuild the template with P1."
        fi
    done

    exec 9>/run/lock/octo-te-dnsdist-install.lock
    flock -n 9 || fail "another dnsdist installation is running."
    work=$(mktemp -d /var/tmp/octo-te-dnsdist-install.XXXXXX)
    restore_timers=()
    policy_saved=0
    policy_changed=0
    cleanup () {
        status=$?
        trap - EXIT
        set +e
        if [ "$policy_changed" -eq 1 ]; then
            if [ "$policy_saved" -eq 1 ]; then
                cp -a --remove-destination "$work/policy-rc.d" /usr/sbin/policy-rc.d || status=1
            else
                rm -f /usr/sbin/policy-rc.d || status=1
            fi
        fi
        for unit in "${restore_timers[@]}"; do
            timeout --kill-after=5s 20s systemctl start "$unit" || status=1
        done
        rm -rf -- "$work" || status=1
        if [ "$status" -ne 0 ]; then
            echo "ERROR: dnsdist package preparation failed; do not publish DNS; status=$status." >&2
        else
            echo "DNSdist package prepared; service remains masked: OK"
        fi
        exit "$status"
    }
    trap cleanup EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    for unit in apt-daily.timer apt-daily-upgrade.timer; do
        if systemctl is-active --quiet "$unit"; then
            restore_timers+=("$unit")
            timeout --kill-after=5s 20s systemctl stop "$unit"
        fi
    done
    # No lock-file removal and no automatic killing of background apt/dpkg.
    timeout --kill-after=5s 20s systemctl mask --now dnsdist.service
    if [ -e /usr/sbin/policy-rc.d ] || [ -L /usr/sbin/policy-rc.d ]; then
        [ ! -d /usr/sbin/policy-rc.d ] || fail "policy-rc.d is a directory."
        cp -a /usr/sbin/policy-rc.d "$work/policy-rc.d"
        policy_saved=1
    fi
    printf '#!/bin/sh\nexit 101\n' > "$work/no-start"
    chmod 0755 "$work/no-start"
    policy_changed=1
    rm -f /usr/sbin/policy-rc.d
    install -o root -g root -m 0755 "$work/no-start" /usr/sbin/policy-rc.d

    curl --disable --fail --silent --show-error --location \
        --proto '=https' --proto-redir '=https' --max-redirs 3 \
        --connect-timeout 5 --max-time 30 --retry 0 \
        --output "$work/key.asc" "$DNSDIST_KEY_URL"
    install -d -m 0700 "$work/gnupg"
    key_info=$(gpg --homedir "$work/gnupg" --batch --with-colons --show-keys "$work/key.asc")
    fingerprint=$(printf '%s\n' "$key_info" | awk -F: '
        $1=="pub" { primary=1; count++ }
        $1=="sub" { primary=0 }
        $1=="fpr" && primary { value=$10; primary=0 }
        END { if (count != 1 || value == "") exit 1; print value }')
    [ "$fingerprint" = "$DNSDIST_KEY_FINGERPRINT" ] || fail "unexpected repository signing key."
    install -d -m 0755 /etc/apt/keyrings /etc/apt/sources.list.d /etc/apt/preferences.d
    keyring=/etc/apt/keyrings/octo-te-powerdns.asc
    install -o root -g root -m 0644 "$work/key.asc" "$keyring"
    printf 'deb [arch=%s signed-by=%s] %s %s main\n' \
        "$architecture" "$keyring" "$DNSDIST_REPOSITORY_URL" "$suite" > "$work/source.list"
    install -o root -g root -m 0644 "$work/source.list" "$source_file"
    printf 'Package: dnsdist\nPin: origin %s\nPin-Priority: 600\n' "$origin" > "$work/preference"
    install -o root -g root -m 0644 "$work/preference" /etc/apt/preferences.d/octo-te-dnsdist

    # Refresh only this newly added source. Keep the authenticated distribution
    # indexes inherited from hostX; do not repeat its full repository refresh.
    install -d -m 0755 "$work/empty-sources"
    apt_options=(
        -o Acquire::Retries=0
        -o Acquire::http::Timeout=15
        -o Acquire::https::Timeout=15
        -o Acquire::Languages=none
        -o Acquire::AllowInsecureRepositories=false
        -o Acquire::AllowDowngradeToInsecureRepositories=false
        -o APT::Get::AllowUnauthenticated=false
        -o DPkg::Lock::Timeout=30
    )
    started=$SECONDS
    timeout --signal=TERM --kill-after=5s 90s apt-get "${apt_options[@]}" \
        -o "Dir::Etc::sourcelist=$source_file" \
        -o "Dir::Etc::sourceparts=$work/empty-sources" \
        -o APT::Get::List-Cleanup=false --error-on=any update
    refresh_seconds=$((SECONDS - started))

    policy_output=$(apt-cache policy dnsdist)
    candidate=$(printf '%s\n' "$policy_output" | _dnsdist_candidate) \
        || fail "no unique dnsdist candidate in authenticated metadata."
    madison_output=$(apt-cache madison dnsdist)
    printf '%s\n' "$madison_output" | _dnsdist_candidate_origin \
        "$candidate" "$DNSDIST_REPOSITORY_URL" "$suite" \
        || fail "APT candidate is not supplied by the selected dnsdist source."
    version_without_epoch="${candidate#*:}"
    case "$version_without_epoch" in
        "$DNSDIST_RELEASE_SERIES".[0-9]*) ;;
        *) fail "candidate $candidate is outside the selected series." ;;
    esac
    printf 'DNSdist source: %s %s\nDNSdist selected revision: %s\n' \
        "$DNSDIST_REPOSITORY_URL" "$suite" "$candidate"

    started=$SECONDS
    # Exact argument freezes only this transaction's authenticated candidate.
    # No exact revision pin/hold is written into the policy or APT preferences.
    timeout --signal=TERM --kill-after=10s 300s apt-get "${apt_options[@]}" \
        --no-remove --no-install-recommends -y install "dnsdist=$candidate"
    install_seconds=$((SECONDS - started))
    [ "$(dpkg-query -W -f='${Status}' dnsdist)" = 'install ok installed' ] \
        || fail "dnsdist is not fully installed."
    installed=$(dpkg-query -W -f='${Version}' dnsdist)
    [ "$installed" = "$candidate" ] || fail "installed dnsdist differs from the selected revision."
    binary_version=$(dnsdist --version 2>&1)
    printf '%s\n' "$binary_version"
    [ "$(systemctl is-enabled dnsdist.service 2>/dev/null || true)" = masked ] \
        || fail "dnsdist is no longer masked."
    if systemctl is-active --quiet dnsdist.service; then
        fail "dnsdist unexpectedly started during installation."
    fi

    install -d -m 0755 /etc/octo-te /var/lib/octo-te
    install -o root -g root -m 0644 "$policy" /etc/octo-te/dnsdist-package-source.env
    policy_hash=$(sha256sum "$policy")
    {
        printf 'DNSDIST_INSTALL_STATE="1"\n'
        printf 'PLATFORM="%s"\n' "$platform"
        printf 'SOURCE="%s"\nSUITE="%s"\n' "$DNSDIST_REPOSITORY_URL" "$suite"
        printf 'INSTALLED_VERSION="%s"\n' "$installed"
        printf 'POLICY_SHA256="%s"\n' "${policy_hash%% *}"
        printf 'KEY_FINGERPRINT="%s"\n' "$fingerprint"
        printf 'APT_REFRESH_SECONDS="%s"\nPACKAGE_INSTALL_SECONDS="%s"\n' \
            "$refresh_seconds" "$install_seconds"
    } > "$work/state.env"
    install -o root -g root -m 0644 "$work/state.env" /var/lib/octo-te/dnsdist-install-state.env
    printf 'DNSDIST_APT_REFRESH_SECONDS=%s\nDNSDIST_PACKAGE_INSTALL_SECONDS=%s\n' \
        "$refresh_seconds" "$install_seconds"
)

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    install_dnsdist_package "$@"
fi
