#!/usr/bin/env bash
# Stop an unplugged Ethernet port from hijacking traffic to the local network.
#
#   ./ignore_linkdown_routes.sh            Show whether the fix is on
#   ./ignore_linkdown_routes.sh enable     Turn it on now and on every boot
#   ./ignore_linkdown_routes.sh disable    Remove it (back to the kernel default)
#
# When an Ethernet cable is unplugged, its routes stay in the table marked
# "linkdown". Ethernet has a better metric than Wi-Fi (100 vs 600), so the
# kernel keeps sending LAN traffic (router page, NAS, printer) to the dead
# cable. net.ipv{4,6}.conf.*.ignore_routes_with_linkdown = 1 makes the kernel
# skip those routes, so Wi-Fi is used until the cable is plugged back in.

set -e

CONF=/etc/sysctl.d/99-ignore-linkdown-routes.conf

as_root() {
    if [ "$(id -u)" -eq 0 ]; then sh -c "$1"
    elif command -v pkexec >/dev/null 2>&1 && [ -n "$DISPLAY$WAYLAND_DISPLAY" ]; then pkexec sh -c "$1"
    else sudo sh -c "$1"; fi
}

status() {
    echo "Config file: $([ -f "$CONF" ] && echo "$CONF" || echo "not installed")"
    for f in /proc/sys/net/ipv4/conf/*/ignore_routes_with_linkdown; do
        i=${f#/proc/sys/net/ipv4/conf/}; i=${i%/*}
        [ "$i" = lo ] && continue
        printf '  %-12s %s\n' "$i" "$([ "$(cat "$f")" = 1 ] && echo on || echo off)"
    done
}

case "${1:-status}" in
    enable)
        as_root "printf '%s\n' \
'# Ignore routes on interfaces with no carrier (e.g. unplugged Ethernet).' \
'net.ipv4.conf.all.ignore_routes_with_linkdown = 1' \
'net.ipv4.conf.default.ignore_routes_with_linkdown = 1' \
'net.ipv6.conf.all.ignore_routes_with_linkdown = 1' \
'net.ipv6.conf.default.ignore_routes_with_linkdown = 1' > $CONF
for f in /proc/sys/net/ipv4/conf/*/ignore_routes_with_linkdown /proc/sys/net/ipv6/conf/*/ignore_routes_with_linkdown; do echo 1 > \"\$f\"; done"
        echo "✅ Enabled."; status ;;
    disable)
        as_root "rm -f $CONF
for f in /proc/sys/net/ipv4/conf/*/ignore_routes_with_linkdown /proc/sys/net/ipv6/conf/*/ignore_routes_with_linkdown; do echo 0 > \"\$f\"; done"
        echo "✅ Disabled."; status ;;
    status) status ;;
    *) echo "Usage: $0 [status|enable|disable]"; exit 1 ;;
esac
