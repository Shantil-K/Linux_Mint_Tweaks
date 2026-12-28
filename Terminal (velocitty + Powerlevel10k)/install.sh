#!/usr/bin/env bash
# Full-size prompt icons, clean Powerlevel10k slants and a see-through background
# for velocitty, Linux Mint 27's terminal.
# Usage: ./install.sh [opacity, 0 to 1, default 0.94]
#        ./install.sh --uninstall
set -euo pipefail

HERE="$(dirname "$(readlink -f "$0")")"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
FONTS="$DATA/fonts/FiraCodeNerdFont"
FONTCONF="$CONFIG/fontconfig/conf.d/99-firacode-no-fake-bold.conf"
PALETTE="$DATA/velocitty/palettes/Kitty.palette"
CSS="$CONFIG/gtk-4.0/gtk.css"
P10K="$HOME/.p10k.zsh"
STATE="$DATA/velocitty/before-terminal-tweaks"
SCHEMA=org.x.velocitty
URL=https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.tar.xz
BEGIN='/* velocitty see-through background: start */'
END='/* velocitty see-through background: end */'

has_velocitty() { gsettings list-schemas | grep -qx "$SCHEMA"; }

remove_css() {
    [ -f "$CSS" ] || return 0
    sed -i '\#^/\* velocitty see-through background: start \*/$#,\#^/\* velocitty see-through background: end \*/$#d' "$CSS"
    [ -s "$CSS" ] || rm "$CSS"
}

# Swap the separator characters only on the four lines that use the slants.
# $1/$2: old and new upper-left triangle, $3/$4: old and new lower-right triangle.
swap_slants() {
    [ -f "$P10K" ] || return 0
    sed -i -E \
        -e "/POWERLEVEL9K_(LEFT_SEGMENT_SEPARATOR|RIGHT_PROMPT_LAST_SEGMENT_END_SYMBOL)=/s/\\\\u$1/\\\\u$2/" \
        -e "/POWERLEVEL9K_(RIGHT_SEGMENT_SEPARATOR|LEFT_PROMPT_FIRST_SEGMENT_START_SYMBOL)=/s/\\\\u$3/\\\\u$4/" \
        "$P10K"
}

if [ "${1:-}" = "--uninstall" ]; then
    swap_slants 25E4 E0BC 25E2 E0BA
    remove_css
    if has_velocitty && [ -f "$STATE" ]; then
        while IFS=$'\t' read -r key value; do gsettings set "$SCHEMA" "$key" "$value"; done < "$STATE"
        rm "$STATE"
    fi
    rm -f "$PALETTE" "$FONTCONF"
    echo "Removed. The font is still in $FONTS; delete that folder if you don't want it."
    echo "Close all terminal windows and open one again."
    exit 0
fi

opacity="${1:-0.94}"
if ! [[ $opacity =~ ^(0(\.[0-9]+)?|1(\.0+)?)$ ]]; then
    echo "The opacity must be between 0 (clear) and 1 (solid), like 0.94" >&2
    exit 1
fi

# The normal version of the font, not "Mono": Mono shrinks every icon to one character.
if ! [ -f "$FONTS/FiraCodeNerdFont-Regular.ttf" ]; then
    echo "Downloading FiraCode Nerd Font..."
    tmp="$(mktemp -d)"; trap 'rm -r "$tmp"' EXIT
    curl -fsSL "$URL" -o "$tmp/font.tar.xz"
    mkdir "$tmp/font" && tar -xJf "$tmp/font.tar.xz" -C "$tmp/font"
    mkdir -p "$FONTS"
    cp "$tmp"/font/FiraCodeNerdFont-{Light,Regular,Medium,Retina}.ttf "$FONTS/"
fi
mkdir -p "$(dirname "$FONTCONF")"
cp "$HERE/99-firacode-no-fake-bold.conf" "$FONTCONF"
fc-cache -f "$FONTS"

if [ -f "$P10K" ]; then
    swap_slants E0BC 25E4 E0BA 25E2
    echo "Powerlevel10k: slanted separators are now drawn by the terminal."
else
    echo "No ~/.p10k.zsh found, so there was no prompt to fix."
fi

if has_velocitty; then
    mkdir -p "$(dirname "$PALETTE")" "$(dirname "$CSS")"
    if ! [ -f "$STATE" ]; then
        for key in palette font use-system-font; do
            printf '%s\t%s\n' "$key" "$(gsettings get "$SCHEMA" "$key")"
        done > "$STATE"
    fi
    cp "$HERE/Kitty.palette" "$PALETTE"
    remove_css
    cat >> "$CSS" <<CSSEND
$BEGIN
/* Used with the "Kitty" palette, whose own background is fully clear.
   1 = solid, lower = more see-through. */
window.terminal { background-color: rgba(28, 28, 28, $opacity); }
window.terminal vte-terminal,
window.terminal .term-scroller { background-color: transparent; }
$END
CSSEND
    gsettings set "$SCHEMA" palette Kitty
    gsettings set "$SCHEMA" font 'FiraCode Nerd Font 11'
    gsettings set "$SCHEMA" use-system-font false
    echo "velocitty: font, colours and see-through background set."
else
    echo "velocitty isn't installed. In your terminal, choose the font 'FiraCode Nerd Font'."
fi
echo "Done. Close all terminal windows and open one again."
