#!/usr/bin/env bash
# Show "Linux Mint" instead of "Ubuntu" in the GRUB menu.
# Usage: ./install.sh [--uninstall]
set -euo pipefail
HERE="$(dirname "$(readlink -f "$0")")"
G=/etc/grub.d
CFG=/boot/grub/grub.cfg

if [ "${1:-}" = "--uninstall" ]; then
    sudo chmod +x "$G/10_linux"
    sudo rm -f "$G/10_linuxmint"
    sudo update-grub
    echo "Removed. The boot menu says \"Ubuntu\" again."
    exit 0
fi

[ -f /etc/linuxmint/info ] || { echo "This is only for Linux Mint." >&2; exit 1; }
[ -f "$G/10_linux" ] || { echo "$G/10_linux is missing." >&2; exit 1; }

undo() {
    sudo chmod +x "$G/10_linux"
    sudo rm -f "$G/10_linuxmint" "$CFG.linuxmint-test"
    echo "Something went wrong, so nothing was changed." >&2
}
trap undo ERR

sudo install -m 755 -o root -g root "$HERE/10_linuxmint" "$G/10_linuxmint"
sudo chmod -x "$G/10_linux"     # 10_linuxmint runs it instead

# Try it on a separate file first. It must be valid and have a Linux Mint entry.
sudo grub-mkconfig -o "$CFG.linuxmint-test" 2>/dev/null
sudo grub-script-check "$CFG.linuxmint-test"
sudo grep -q "^menuentry 'Linux Mint'" "$CFG.linuxmint-test"
sudo rm "$CFG.linuxmint-test"
trap - ERR

sudo update-grub
echo "Done. The boot menu now says \"Linux Mint\"."
