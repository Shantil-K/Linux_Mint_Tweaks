#!/usr/bin/env bash
# Dark Windows 10 look for Linux Mint Cinnamon, in one go:
#   - the Windows-10-Dark theme and the Windows 10 Theme Tweaks app, applied
#   - Papirus icons
#   - Nemo: empty folders look empty, and a right-click menu to colour folders
#
# Usage: bash theme-setup.sh [--accent NAME|#RRGGBB]
#        bash theme-setup.sh --uninstall
set -euo pipefail

REPO=Shantil-K/Linux_Mint_Tweaks
REF=main                       # releases replace this with their own tag
THEME=Windows-10-Dark
THEME_COMMIT=10e4bd54b8ca14f5efb741c891d19090493ff476
STATE="$HOME/.local/share/mint-theme-setup"
KEYS="org.cinnamon.desktop.interface:gtk-theme
org.gnome.desktop.interface:gtk-theme
org.cinnamon.desktop.interface:icon-theme
org.gnome.desktop.interface:icon-theme
org.cinnamon.desktop.wm.preferences:theme
org.x.apps.portal:color-scheme"

say() { printf '\n\033[1;32m==>\033[0m %s\n' "$*"; }
die() { echo "Error: $*" >&2; exit 1; }

action=install; accent=
while [ $# -gt 0 ]; do
    case "$1" in
        --uninstall) action=uninstall ;;
        --accent) accent="${2:-}"; [ -n "$accent" ] || die "--accent needs a colour"; shift ;;
        -h|--help) sed -n '2,9s/^# \{0,1\}//p' "$0"; exit 0 ;;
        *) die "unknown option: $1" ;;
    esac
    shift
done
case "${accent,,}" in
    ""|green|aqua|blue|teal|purple|pink|red|orange|sand|grey) ;;
    *) [[ $accent =~ ^#[0-9a-fA-F]{6}$ ]] || die "unknown accent: $accent" ;;
esac

[ "$(id -u)" != 0 ] || die "run this as your normal user, without sudo. It asks for your password when needed."
[ -f /etc/linuxmint/info ] || die "this is only for Linux Mint."
command -v cinnamon >/dev/null || die "this needs the Cinnamon edition of Linux Mint."

WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT

# Use the copy of the repo this script is in, or download it.
SRC="$(dirname "$(dirname "$(readlink -f "$0")")")"
if [ ! -f "$SRC/Windows 10 Theme Tweaks/win10-theme-tweaks" ]; then
    say "Downloading the tweaks ($REF)"
    mkdir "$WORK/repo"
    wget -qO "$WORK/repo.tar.gz" "https://codeload.github.com/$REPO/tar.gz/$REF" || die "the download failed."
    tar -xzf "$WORK/repo.tar.gz" -C "$WORK/repo" --strip-components=1
    SRC="$WORK/repo"
fi

has_key() { gsettings writable "$1" "$2" >/dev/null 2>&1; }
set_key() { if has_key "$1" "$2"; then gsettings set "$1" "$2" "$3"; fi; }

if [ "$action" = uninstall ]; then
    say "Removing the Nemo extensions"
    sh "$SRC/Nemo Empty Folder Icon/install.sh" --uninstall
    bash "$SRC/Papirus Folder Color/install_right_click_menu.sh" --uninstall
    say "Restoring the original theme and your old settings"
    app="$HOME/.local/bin/win10-theme-tweaks"
    if [ -x "$app" ] && [ -d "$HOME/.themes/$THEME" ]; then
        "$app" --restore || echo "Couldn't restore the original theme files; carrying on."
    fi
    rm -f "$app" "$HOME/.local/share/applications/win10-theme-tweaks.desktop"
    if [ -f "$STATE/previous" ]; then
        while IFS=$'\t' read -r schema key value; do set_key "$schema" "$key" "$value"; done < "$STATE/previous"
    fi
    if [ -f "$STATE/root-link" ]; then
        echo "Your password is needed to remove the theme from admin apps."
        sudo sh -c "[ ! -L '/root/.themes/$THEME' ] || rm '/root/.themes/$THEME'"
    fi
    rm -rf "$STATE"
    say "Removed. Log out and back in to finish."
    echo "The theme (~/.themes/$THEME) and the Papirus package are still installed."
    exit 0
fi

say "Installing packages"
need=()
for p in papirus-icon-theme folder-color-switcher python-nemo python3-gi python3-pil; do
    dpkg-query -W -f '${Status}' "$p" 2>/dev/null | grep -q 'ok installed' || need+=("$p")
done
if [ ${#need[@]} -gt 0 ]; then
    sudo apt-get update
    sudo apt-get install -y "${need[@]}"
else
    echo "Already installed."
fi

# Remember the current settings once, so --uninstall can bring them back.
mkdir -p "$STATE"
if [ ! -f "$STATE/previous" ]; then
    for k in $KEYS; do
        if has_key "${k%:*}" "${k#*:}"; then
            printf '%s\t%s\t%s\n' "${k%:*}" "${k#*:}" "$(gsettings get "${k%:*}" "${k#*:}")"
        fi
    done > "$STATE/previous"
fi

if [ ! -d "$HOME/.themes/$THEME" ]; then
    say "Downloading the $THEME theme"
    wget -qO "$WORK/theme.tar.gz" "https://codeload.github.com/B00merang-Project/$THEME/tar.gz/$THEME_COMMIT" \
        || die "the download failed."
    mkdir -p "$WORK/$THEME" "$HOME/.themes"
    tar -xzf "$WORK/theme.tar.gz" -C "$WORK/$THEME" --strip-components=1
    mv "$WORK/$THEME" "$HOME/.themes/$THEME"
fi

say "Installing and applying Windows 10 Theme Tweaks"
sh "$SRC/Windows 10 Theme Tweaks/install.sh"
"$HOME/.local/bin/win10-theme-tweaks" --apply --no-restart ${accent:+--accent "$accent"}
set_key org.cinnamon.desktop.wm.preferences theme "$THEME"
set_key org.x.apps.portal color-scheme prefer-dark

say "Turning on Papirus icons"
set_key org.cinnamon.desktop.interface icon-theme Papirus
set_key org.gnome.desktop.interface icon-theme Papirus

say "Adding the Nemo extensions"
sh "$SRC/Nemo Empty Folder Icon/install.sh"
bash "$SRC/Papirus Folder Color/install_right_click_menu.sh"

# Apps that run as root (Software Sources, Users, Timeshift...) look for themes in
# root's home, so without this they open in a light default look.
say "Theming admin apps"
if sudo sh -c "mkdir -p /root/.themes && { [ -L '/root/.themes/$THEME' ] || [ ! -e '/root/.themes/$THEME' ]; } && ln -sfn '$HOME/.themes/$THEME' '/root/.themes/$THEME'"; then
    touch "$STATE/root-link"
else
    echo "Skipped: root already has its own copy of the theme, or the password was refused."
fi

say "Done. Log out and back in to see it everywhere."
echo "To change the accent colour or options, open \"Windows 10 Theme Tweaks\" from the menu."
