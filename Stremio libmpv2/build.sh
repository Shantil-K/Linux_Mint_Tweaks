#!/bin/bash
# Compile Stremio from source against libmpv2 and package it as a .deb.
#
# Run it as root inside a clean Ubuntu container (24.04 for Mint 22, 26.04 for
# Mint 27). The GitHub workflow does exactly this:
#   docker run --rm -v "$PWD:/w" -w /w ubuntu:26.04 ./build.sh out
#
# Usage: build.sh [output folder]     STREMIO_REF=<branch, tag or commit> to pick a source
set -euo pipefail

OUT=$(realpath -m "${1:-out}")
REF=${STREMIO_REF:-master}
REPO=https://github.com/Stremio/stremio-shell.git
REVISION=1
export DEBIAN_FRONTEND=noninteractive

[ "$(id -u)" = 0 ] || { echo "Run this as root in a container, not on your own system." >&2; exit 1; }
. /etc/os-release

echo "==> Installing build tools"
apt-get update -qq
apt-get install -y -qq --no-install-recommends \
    ca-certificates git wget build-essential cmake pkg-config dpkg-dev librsvg2-bin \
    libmpv-dev libssl-dev qtbase5-dev qtdeclarative5-dev qtwebengine5-dev libqt5webchannel5-dev libqt5opengl5-dev >/dev/null

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
SRC=$WORK/src ROOT=$WORK/root

echo "==> Getting the source ($REF)"
git init -q "$SRC"
cd "$SRC"
git remote add origin "$REPO"
git fetch -q --depth 1 origin "$REF"
git checkout -q FETCH_HEAD
git submodule update -q --init --depth 1
COMMIT=$(git rev-parse --short HEAD)
VERSION=$(./dist-utils/common/get-version.sh)
SERVER_URL=$(tr -d '[:space:]' < server-url.txt)
SERVER_VERSION=$(sed -nE 's#.*/v([0-9][0-9.]*)/.*#\1#p' <<<"$SERVER_URL")
[[ $VERSION =~ ^[0-9.]+$ && $SERVER_VERSION =~ ^[0-9.]+$ && $SERVER_URL =~ ^https://dl\.strem\.io/[A-Za-z0-9./_-]+$ ]] ||
    { echo "Can't read upstream's versions: '$VERSION' '$SERVER_URL'" >&2; exit 1; }

# Stremio bundles libmpv 1 headers. Replace them with the real libmpv 2 ones, so
# the program is compiled for the library it will use. qthelper.hpp stays: it is
# only a header, and mpv itself no longer ships it.
rm -f deps/libmpv/include/mpv/{client,render,render_gl,stream_cb,opengl_cb}.h
cp /usr/include/mpv/{client,render,render_gl,stream_cb}.h deps/libmpv/include/mpv/

# libmpv 2 dropped the unused third field (extra_exts) of this struct.
sed -i 's/{get_proc_address_mpv, nullptr, nullptr}/{get_proc_address_mpv, nullptr}/' mpv.cpp

echo "==> Compiling Stremio $VERSION ($COMMIT)"
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5 >/dev/null
cmake --build build -j"$(nproc)"
readelf -d build/stremio | grep -q 'NEEDED.*libmpv\.so\.2' || { echo "Not linked to libmpv.so.2" >&2; exit 1; }

echo "==> Checksum of Stremio's streaming server $SERVER_VERSION"
SERVER_SHA=$(wget -qO- "$SERVER_URL" | sha256sum | cut -d' ' -f1)
[ "$SERVER_SHA" != "$(sha256sum </dev/null | cut -d' ' -f1)" ] || { echo "Empty server.js" >&2; exit 1; }

echo "==> Packaging"
install -Dm755 -s build/stremio "$ROOT/opt/stremio/stremio"
ln -s /usr/bin/node "$ROOT/opt/stremio/node"
mkdir -p "$ROOT/usr/bin"
ln -s /opt/stremio/stremio "$ROOT/usr/bin/stremio"
install -Dm644 smartcode-stremio.desktop "$ROOT/usr/share/applications/smartcode-stremio.desktop"
install -Dm644 LICENSE.md "$ROOT/usr/share/doc/stremio/copyright"
for size in 16 22 24 32 64 128; do
    icons=$ROOT/usr/share/icons/hicolor/${size}x$size/apps
    mkdir -p "$icons"
    rsvg-convert -w $size images/stremio.svg -o "$icons/smartcode-stremio.png"
    rsvg-convert -w $size images/stremio_tray_white.svg -o "$icons/smartcode-stremio-tray.png"
done

# server.js is Stremio's own closed-source file, so it isn't put in the package.
# It is downloaded from Stremio during installation and checked.
cat > "$ROOT/opt/stremio/get-server" <<EOF
#!/bin/sh
# Download Stremio's streaming server and check that it is the expected file.
set -e
url='$SERVER_URL'
sha='$SERVER_SHA'
file=/opt/stremio/server.js
if [ -f "\$file" ] && echo "\$sha  \$file" | sha256sum -c --status; then exit 0; fi
tmp=\$(mktemp /opt/stremio/.server.XXXXXX)
trap 'rm -f "\$tmp"' EXIT
wget -q --tries=3 --timeout=30 -O "\$tmp" "\$url"
echo "\$sha  \$tmp" | sha256sum -c --status || { echo "The downloaded server.js isn't the expected file." >&2; exit 1; }
chmod 644 "\$tmp"
mv "\$tmp" "\$file"
EOF
chmod 755 "$ROOT/opt/stremio/get-server"

mkdir -p "$WORK/shlibs/debian" "$ROOT/DEBIAN"
printf 'Source: stremio\n\nPackage: stremio\nArchitecture: any\n' > "$WORK/shlibs/debian/control"
LIBS=$(cd "$WORK/shlibs" && dpkg-shlibdeps -O "$ROOT/opt/stremio/stremio" 2>/dev/null | sed -n 's/^shlibs:Depends=//p')
QML=$(printf 'qml-module-%s, ' qtquick2 qtquick-window2 qtquick-controls qtquick-dialogs qt-labs-platform \
    qt-labs-folderlistmodel qt-labs-settings qtwebchannel qtwebengine)

cat > "$ROOT/DEBIAN/control" <<EOF
Package: stremio
Version: $VERSION+server$SERVER_VERSION-$REVISION~ubuntu$VERSION_ID
Architecture: $(dpkg --print-architecture)
Maintainer: Shantil-K <Shantil-K@users.noreply.github.com>
Installed-Size: $(du -sk "$ROOT" | cut -f1)
Depends: nodejs, wget, ca-certificates, ${QML}$LIBS
Section: video
Priority: optional
Homepage: https://www.stremio.com
Description: The next generation media center
 Unofficial build of Stremio's desktop app, compiled from source for libmpv2.
 Source: https://github.com/Stremio/stremio-shell at commit $COMMIT.
EOF
cat > "$ROOT/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = configure ] && ! /opt/stremio/get-server; then
    echo "Stremio is installed, but its streaming server couldn't be downloaded." >&2
    echo "Once you're online, run: sudo /opt/stremio/get-server" >&2
fi
EOF
cat > "$ROOT/DEBIAN/postrm" <<'EOF'
#!/bin/sh
set -e
case "$1" in remove|purge) rm -f /opt/stremio/server.js; rmdir /opt/stremio 2>/dev/null || true ;; esac
EOF
chmod 755 "$ROOT"/DEBIAN/post*

if grep -q 'libmpv1' "$ROOT/DEBIAN/control" || ! grep -q '^Depends:.*libmpv2' "$ROOT/DEBIAN/control"; then
    echo "Wrong libmpv dependency:" >&2; grep '^Depends' "$ROOT/DEBIAN/control" >&2; exit 1
fi

mkdir -p "$OUT"
DEB=$OUT/stremio_$VERSION-server$SERVER_VERSION-${REVISION}_ubuntu${VERSION_ID}_$(dpkg --print-architecture).deb
dpkg-deb --root-owner-group -Zxz -b "$ROOT" "$DEB" >/dev/null
echo "==> Built $DEB"
dpkg-deb -f "$DEB" Version Depends
