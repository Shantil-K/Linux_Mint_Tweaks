#!/bin/bash
# Install a built .deb in a clean Ubuntu container and check that Stremio starts.
# Usage: test.sh <package.deb>
set -euo pipefail
DEB=$(realpath "$1")
export DEBIAN_FRONTEND=noninteractive
[ "$(id -u)" = 0 ] || { echo "Run this as root in a container, not on your own system." >&2; exit 1; }

echo "==> Installing"
apt-get update -qq
apt-get install -y -qq --no-install-recommends "$DEB" xvfb xauth dbus curl libgl1-mesa-dri >/dev/null

echo "==> Checking libraries"
if dpkg-query -W -f '${Status}\n' libmpv1 2>/dev/null | grep -q '^install ok'; then echo "libmpv1 got installed" >&2; exit 1; fi
if ldd /opt/stremio/stremio | grep 'not found'; then exit 1; fi
ldd /opt/stremio/stremio | grep 'libmpv\.so\.2'
[ -s /opt/stremio/server.js ] || { echo "server.js is missing" >&2; exit 1; }

echo "==> Starting Stremio on a virtual screen"
LOG=$(mktemp) HOME=$(mktemp -d); export HOME QTWEBENGINE_DISABLE_SANDBOX=1 LIBGL_ALWAYS_SOFTWARE=1
dbus-run-session -- xvfb-run -a -s '-screen 0 1280x720x24' /opt/stremio/stremio >"$LOG" 2>&1 &
APP=$!
ok=
for _ in $(seq 45); do
    kill -0 $APP 2>/dev/null || break
    if curl -fsS -m 2 http://127.0.0.1:11470/settings >/dev/null 2>&1; then ok=1; break; fi
    sleep 1
done
if [ -n "$ok" ]; then sleep 5; kill -0 $APP 2>/dev/null || ok=; fi
pkill -x stremio 2>/dev/null || true
if grep -E 'module ".*" is not installed|is not a type|Cannot load library' "$LOG"; then ok=; fi
[ -n "$ok" ] || { echo "Stremio didn't start properly:" >&2; tail -40 "$LOG" >&2; exit 1; }
echo "==> Stremio started, stayed open and its streaming server answered"
