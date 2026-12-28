#!/usr/bin/env bash
# Add Papirus colours to Nemo's right-click folder colour menu.
# Usage: ./install_right_click_menu.sh [--uninstall]
set -euo pipefail

DIR="${XDG_DATA_HOME:-$HOME/.local/share}/nemo-python/extensions"
FILE=papirus-folder-color.py

if [ "${1:-}" = "--uninstall" ]; then
    rm -f "$DIR/$FILE"
    echo "Removed. Restart Nemo (nemo -q) to finish. Folders you coloured keep their colour."
    exit 0
fi

if [ ! -f /usr/share/nemo-python/extensions/nemo-folder-color-switcher.py ]; then
    echo "Mint's folder colour menu is missing. Install it with:"
    echo "  sudo apt install folder-color-switcher nemo-python"
    exit 1
fi
if [ ! -f /usr/share/icons/Papirus/64x64/places/folder-red.svg ]; then
    echo "Papirus isn't installed in /usr/share/icons. Install it with:"
    echo "  sudo apt install papirus-icon-theme"
    exit 1
fi

install -Dm644 "$(dirname "$(readlink -f "$0")")/$FILE" "$DIR/$FILE"
echo "Installed. Restart Nemo (nemo -q), then right-click a folder to pick a colour."
