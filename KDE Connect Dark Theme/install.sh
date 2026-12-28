#!/usr/bin/env bash
# Dark mode and working icons for KDE Connect (and other KDE apps) on Cinnamon.
# Usage: ./install.sh [accent colour, e.g. '#35A854']
#        ./install.sh --uninstall
set -euo pipefail

HERE="$(dirname "$(readlink -f "$0")")"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/kdeglobals"
BACKUP="$CONF.before-dark-theme"
MARK="Name=Mint Dark Green"

if [ "${1:-}" = "--uninstall" ]; then
    if ! grep -qsxF "$MARK" "$CONF"; then echo "The dark theme isn't installed."; exit 0; fi
    if [ -e "$BACKUP" ]; then mv "$BACKUP" "$CONF"; else rm "$CONF"; fi
    echo "Removed. Close KDE Connect and open it again."
    exit 0
fi

accent="${1:-#35A854}"
if ! [[ $accent =~ ^#?[0-9a-fA-F]{6}$ ]]; then
    echo "The accent colour must look like #35A854" >&2
    exit 1
fi
hex="${accent#\#}"
rgb="$((16#${hex:0:2})),$((16#${hex:2:2})),$((16#${hex:4:2}))"

# Icons: Mint 27 has Qt's SVG icon plugin in a separate package. On Mint 22 it
# comes with Qt itself.
if ! ls /usr/lib/*/qt6/plugins/iconengines/libqsvgicon.so >/dev/null 2>&1; then
    echo "Installing Qt's SVG icon plugin..."
    sudo apt-get install -y qt6-svg-plugins
fi

if [ -e "$CONF" ] && ! grep -qxF "$MARK" "$CONF"; then
    cp "$CONF" "$BACKUP"
    echo "Your old settings are saved in $BACKUP"
fi
icons=breeze-dark
if [ -d /usr/share/icons/Papirus-Dark ] || [ -d "$HOME/.local/share/icons/Papirus-Dark" ] || [ -d "$HOME/.icons/Papirus-Dark" ]; then
    icons=Papirus-Dark
fi
mkdir -p "$(dirname "$CONF")"
sed -e "s/53,168,84/$rgb/" -e "s/^Theme=.*/Theme=$icons/" "$HERE/kdeglobals" > "$CONF"
echo "Installed with accent #$hex and $icons icons. Close KDE Connect and open it again."
