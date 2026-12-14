#!/bin/bash
#
# dnsdist public DNS frontend management
#
# Container:
#   dnsdist
#
# Role:
#   Public DNS frontend / dispatcher
#
# Addresses:
#   IPv4: 100.64.0.53
#   IPv6: $IPv6prefix:0::53
#


# LXD operations are local and bounded. No remote-client default is assumed.
_dnsdist_lxc () {
    local limit="$1"
    shift
    timeout --signal=TERM --kill-after=5s "$limit" lxc --force-local "$@"
}

prepare_dnsdist_package () {
    local staging
    local status=0

    for file in ../configs/dnsdist/package-source.env ./dnsdist/install-package.sh; do
        if [ ! -s "$file" ]; then
            echo "ERROR: required dnsdist installation input is missing: $file" >&2
            return 1
        fi
    done
    staging=$(_dnsdist_lxc 15s exec dnsdist -- \
        mktemp -d /root/octo-te-dnsdist-stage.XXXXXX) || return 1
    case "$staging" in
        /root/octo-te-dnsdist-stage.*) ;;
        *) echo "ERROR: unexpected dnsdist staging directory." >&2; return 1 ;;
    esac

    _dnsdist_lxc 20s file push --uid 0 --gid 0 --mode 0600 \
        ../configs/dnsdist/package-source.env \
        "dnsdist${staging}/package-source.env" || status=$?
    if [ "$status" -eq 0 ]; then
        _dnsdist_lxc 20s file push --uid 0 --gid 0 --mode 0700 \
            ./dnsdist/install-package.sh \
            "dnsdist${staging}/install-package.sh" || status=$?
    fi
    if [ "$status" -eq 0 ]; then
        _dnsdist_lxc 650s exec dnsdist -T -- \
            timeout --signal=TERM --kill-after=10s 620s \
            bash "${staging}/install-package.sh" "${staging}/package-source.env" || status=$?
    fi
    if ! _dnsdist_lxc 15s exec dnsdist -- rm -rf -- "$staging"; then
        echo "ERROR: unable to remove dnsdist installation staging." >&2
        [ "$status" -ne 0 ] || status=1
    fi
    if [ "$status" -ne 0 ]; then
        echo "ERROR: dnsdist package preparation failed; status=$status." >&2
    fi
    return "$status"
}

validate_dnsdist_runtime () {
    # Validate the selected unit and its four required DNS listeners. This is
    # intentionally not the 220-query maintenance/compatibility test matrix.
    _dnsdist_lxc 25s exec dnsdist -T -- python3 - "$IPv6prefix" <<'DNSDIST_RUNTIME_EOF'
import ipaddress
from pathlib import Path
import subprocess
import sys


def output(*args):
    return subprocess.check_output(args, text=True, timeout=5).strip()


try:
    if output('systemctl', 'is-active', 'dnsdist.service') != 'active':
        raise RuntimeError('dnsdist.service is not active')
    if output('systemctl', 'is-enabled', 'dnsdist.service') != 'enabled':
        raise RuntimeError('dnsdist.service is not enabled')
    unit = output('systemctl', 'show', 'dnsdist.service', '--property=ExecStart', '--value')
    if '-C /etc/dnsdist/dnsdist.conf' not in unit:
        raise RuntimeError('dnsdist.service does not select the LAB Lua explicitly')
    if not Path('/var/lib/octo-te/dnsdist-install-state.env').is_file():
        raise RuntimeError('dnsdist installation provenance is missing')
    expected = {
        (transport, ipaddress.ip_address(address), '53')
        for transport in ('udp', 'tcp')
        for address in ('100.64.0.53', sys.argv[1] + ':0::53')
    }
    observed = set()
    for line in output('ss', '-H', '-lntu').splitlines():
        fields = line.split()
        if len(fields) < 5 or fields[0] not in ('udp', 'tcp'):
            continue
        address, port = fields[4].rsplit(':', 1)
        try:
            address = ipaddress.ip_address(address.strip('[]'))
        except ValueError:
            continue
        observed.add((fields[0], address, port))
    if not expected.issubset(observed):
        raise RuntimeError('required IPv4/IPv6 UDP/TCP DNS listener is missing')
except (RuntimeError, ValueError, OSError, subprocess.SubprocessError) as exc:
    print('ERROR: dnsdist runtime validation failed: ' + str(exc), file=sys.stderr)
    sys.exit(1)
print('DNSdist explicit Lua service and IPv4/IPv6 UDP/TCP listeners: OK')
DNSDIST_RUNTIME_EOF
}

create_dnsdist () {
    echo "Start - Create dnsdist"

    for file in ../configs/dnsdist/package-source.env \
        ../configs/dnsdist/dnsdist.service.d/10-octo-te-lua.conf \
        ./dnsdist/install-package.sh
    do
        if [ ! -s "$file" ]; then
            echo "ERROR: required dnsdist deployment input is missing: $file" >&2
            return 1
        fi
    done

    _dnsdist_lxc 90s copy hostX dnsdist || return 1
    _dnsdist_lxc 45s start dnsdist || return 1
    _dnsdist_lxc 250s exec dnsdist -- \
        timeout --kill-after=5s 240s cloud-init status --wait || return 1

    #
    # Network
    #
    _dnsdist_lxc 20s config device add dnsdist eth0 nic \
        name=eth0 \
        nictype=bridged \
        parent=net-bb || return 1

    sed -e "s|%GRP%|0|g" \
        -e "s|%NET%|0|g" \
        -e "s|%IP%|53|g" \
        -e "s|%IPv6pfx%|$IPv6prefix|g" \
        ../configs/netplan/bb-lxc.yaml \
        > "$workdir/bb-lxc.yaml.dnsdist" || return 1

    _dnsdist_lxc 20s file push \
        "$workdir/bb-lxc.yaml.dnsdist" \
        dnsdist/etc/netplan/bb-lxc.yaml || return 1

    _dnsdist_lxc 20s exec dnsdist -- sh -c \
        'chmod 600 /etc/netplan/bb-lxc.yaml' || return 1

    #
    # Host identity
    #
    _dnsdist_lxc 20s exec dnsdist -- sh -c \
        "echo dnsdist.$DOMAIN >/etc/hostname" || return 1

    _dnsdist_lxc 20s exec dnsdist -- sh -c \
        "hostname dnsdist.$DOMAIN" || return 1

    _dnsdist_lxc 20s exec dnsdist -- sh -c \
        "echo 127.0.0.222 dnsdist.$DOMAIN >>/etc/hosts" || return 1

    _dnsdist_lxc 60s exec dnsdist -- netplan apply || return 1

    #
    # Install dnsdist
    #
    prepare_dnsdist_package || return 1

    #
    # Generate base dnsdist configuration
    #
    sed -e "s|%DOMAIN%|$DOMAIN|g" \
        -e "s|%IPv6pfx%|$IPv6prefix|g" \
        ../configs/dnsdist/dnsdist.conf \
        > "$workdir/dnsdist.conf" || return 1

    #
    # Group authoritative pools and routing rules
    #
    # These pools are only needed when student authoritative
    # DNS servers are part of the selected lab.
    #
    if [ "$StudentAuth" = "YES" ]; then
        for grp in $(seq 1 $NETWORKS)
        do
            cat >> "$workdir/dnsdist.conf" <<EOF || return 1

--
-- grp${grp} authoritative DNS
--
newServer({
    address="${IPv6prefix}:${grp}:128::130",
    pool="grp${grp}",
    healthCheckMode='lazy',
    checkInterval=30
}):setUp()

newServer({
    address="${IPv6prefix}:${grp}:128::131",
    pool="grp${grp}",
    healthCheckMode='lazy',
    checkInterval=30
}):setUp()

newServer({
    address="100.100.${grp}.130",
    pool="grp${grp}",
    healthCheckMode='lazy',
    checkInterval=30
}):setUp()

newServer({
    address="100.100.${grp}.131",
    pool="grp${grp}",
    healthCheckMode='lazy',
    checkInterval=30
}):setUp()

--
-- The DS for grp${grp}.${DOMAIN} belongs to the parent zone
-- and must therefore be answered by auth-platform.
--
addAction(
    AndRule({
        QNameRule("grp${grp}.${DOMAIN}"),
        QTypeRule(DNSQType.DS)
    }),
    PoolAction("auth-platform")
)

--
-- All other queries at or below grp${grp}.${DOMAIN} are answered
-- by the authoritative servers belonging to the group.
--
grp${grp}Suffix = newSuffixMatchNode()
grp${grp}Suffix:add("grp${grp}.${DOMAIN}")

addAction(
    SuffixMatchNodeRule(grp${grp}Suffix),
    PoolAction("grp${grp}")
)
EOF
        done
    fi

    #
    # Platform authoritative DNS
    #
    # Queries not matched by a group rule are handled by ns1.
    #
    cat >> "$workdir/dnsdist.conf" <<EOF || return 1

--
-- Platform authoritative DNS
--
addAction(
    AllRule(),
    PoolAction("auth-platform")
)
EOF

    #
    # Push dnsdist configuration
    #
    _dnsdist_lxc 20s file push --uid 0 --gid 0 --mode 0644 \
        "$workdir/dnsdist.conf" \
        dnsdist/etc/dnsdist/dnsdist.conf || return 1

    _dnsdist_lxc 15s exec dnsdist -- install -d -m 0755 \
        /etc/systemd/system/dnsdist.service.d || return 1
    _dnsdist_lxc 20s file push --uid 0 --gid 0 --mode 0644 \
        ../configs/dnsdist/dnsdist.service.d/10-octo-te-lua.conf \
        dnsdist/etc/systemd/system/dnsdist.service.d/10-octo-te-lua.conf || return 1

    # The service remains masked until its explicit LAB configuration passes.
    _dnsdist_lxc 30s exec dnsdist -- \
        dnsdist --check-config -C /etc/dnsdist/dnsdist.conf || return 1
    _dnsdist_lxc 20s exec dnsdist -- systemctl daemon-reload || return 1
    _dnsdist_lxc 20s exec dnsdist -- systemctl unmask dnsdist.service || return 1
    _dnsdist_lxc 20s exec dnsdist -- systemctl enable dnsdist.service || return 1

    #
    # dnsdist memory limit
    #
    _dnsdist_lxc 15s config set dnsdist limits.memory 8GB || return 1

    #
    # Restart server to apply final configuration
    #
    _dnsdist_lxc 50s stop dnsdist --timeout 30 || return 1
    _dnsdist_lxc 45s start dnsdist || return 1
    _dnsdist_lxc 250s exec dnsdist -- \
        timeout --kill-after=5s 240s cloud-init status --wait || return 1
    _dnsdist_lxc 40s exec dnsdist -- systemctl start dnsdist.service || return 1

    # Fail before installing any public DNAT rule if the service is not ready.
    if ! validate_dnsdist_runtime; then
        _dnsdist_lxc 40s exec dnsdist -- systemctl mask --now dnsdist.service \
            || echo "ERROR: unable to contain failed dnsdist service." >&2
        return 1
    fi

    #
    # Public DNS DNAT
    #
    iptables -t nat -A PREROUTING \
        -i eth0 \
        -p udp \
        --dport 53 \
        -j DNAT \
        --to-destination 100.64.0.53:53 || return 1

    iptables -t nat -A PREROUTING \
        -i eth0 \
        -p tcp \
        --dport 53 \
        -j DNAT \
        --to-destination 100.64.0.53:53 || return 1

    ip6tables -t nat -A PREROUTING \
        -i eth0 \
        -p udp \
        --dport 53 \
        -j DNAT \
        --to-destination [$IPv6prefix:0::53]:53 || return 1

    ip6tables -t nat -A PREROUTING \
        -i eth0 \
        -p tcp \
        --dport 53 \
        -j DNAT \
        --to-destination [$IPv6prefix:0::53]:53 || return 1

    #
    # Save firewall rules for reboot
    #
    iptables-save > /etc/iptables/rules.v4 || return 1
    ip6tables-save > /etc/iptables/rules.v6 || return 1

    echo "Done - Create dnsdist"
}


delete_dnsdist () {
    echo "Start - Delete dnsdist"

    lxc delete dnsdist

    iptables -t nat -D PREROUTING \
        -i eth0 \
        -p udp \
        --dport 53 \
        -j DNAT \
        --to-destination 100.64.0.53:53

    iptables -t nat -D PREROUTING \
        -i eth0 \
        -p tcp \
        --dport 53 \
        -j DNAT \
        --to-destination 100.64.0.53:53

    ip6tables -t nat -D PREROUTING \
        -i eth0 \
        -p udp \
        --dport 53 \
        -j DNAT \
        --to-destination [$IPv6prefix:0::53]:53

    ip6tables -t nat -D PREROUTING \
        -i eth0 \
        -p tcp \
        --dport 53 \
        -j DNAT \
        --to-destination [$IPv6prefix:0::53]:53

    #
    # Save firewall rules for reboot
    #
    iptables-save > /etc/iptables/rules.v4
    ip6tables-save > /etc/iptables/rules.v6

    echo "Done - Delete dnsdist"
}


start_dnsdist () {
    echo "Start - dnsdist"

    _dnsdist_lxc 45s start dnsdist || return 1
    _dnsdist_lxc 250s exec dnsdist -- \
        timeout --kill-after=5s 240s cloud-init status --wait || return 1
    _dnsdist_lxc 40s exec dnsdist -- systemctl start dnsdist.service || return 1
    if ! validate_dnsdist_runtime; then
        _dnsdist_lxc 40s exec dnsdist -- systemctl mask --now dnsdist.service \
            || echo "ERROR: unable to contain failed dnsdist service." >&2
        return 1
    fi

    echo "Done - Start dnsdist"
}


stop_dnsdist () {
    echo "Start - Stop dnsdist"

    lxc stop -f dnsdist

    echo "Done - Stop dnsdist"
}
