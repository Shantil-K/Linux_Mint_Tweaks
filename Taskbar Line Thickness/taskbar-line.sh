#!/usr/bin/env bash
# Change how thick the accent-coloured line under open apps is in Cinnamon's
# grouped window list.
# Usage: ./taskbar-line.sh [thickness in pixels, 0 to 12, default 5]
#        ./taskbar-line.sh --undo
set -euo pipefail

SCHEMA=org.cinnamon.theme
SUFFIX=-Taskbar

reload() {  # Cinnamon only rereads a theme's file when the theme changes.
    gsettings set "$SCHEMA" name Mint-Y-Dark-Aqua; sleep 1
    gsettings set "$SCHEMA" name "$1"
}

theme="$(gsettings get "$SCHEMA" name)"; theme="${theme//\'/}"
css="$HOME/.themes/$theme/cinnamon/cinnamon.css"

if [ "${1:-}" = "--undo" ]; then
    if [[ $theme == *"$SUFFIX" ]] && [ -f "$HOME/.themes/$theme/.made-by-taskbar-line" ]; then
        gsettings set "$SCHEMA" name "${theme%"$SUFFIX"}"
        rm -r "${HOME:?}/.themes/$theme"
        echo "Back to ${theme%"$SUFFIX"}."
    elif [ -f "$css.before-taskbar-line" ]; then
        mv "$css.before-taskbar-line" "$css"
        reload "$theme"
        echo "Restored $theme."
    else
        echo "Nothing to undo in $theme."
    fi
    exit 0
fi

px="${1:-5}"
if ! [[ $px =~ ^([0-9]|1[0-2])$ ]]; then
    echo "The thickness must be a whole number from 0 to 12" >&2
    exit 1
fi

# Mint's own themes are read-only and replaced by updates, so work on a copy.
if ! [ -f "$css" ]; then
    source="/usr/share/themes/$theme"
    if ! [ -f "$source/cinnamon/cinnamon.css" ]; then
        echo "The theme '$theme' has no cinnamon.css. Choose another desktop theme in System Settings > Themes." >&2
        exit 1
    fi
    theme="$theme$SUFFIX"
    css="$HOME/.themes/$theme/cinnamon/cinnamon.css"
    if ! [ -f "$css" ]; then
        mkdir -p "$HOME/.themes/$theme"
        cp -rL "$source/cinnamon" "$HOME/.themes/$theme/"
        touch "$HOME/.themes/$theme/.made-by-taskbar-line"
    fi
elif ! [ -f "$HOME/.themes/$theme/.made-by-taskbar-line" ] && ! [ -f "$css.before-taskbar-line" ]; then
    cp "$css" "$css.before-taskbar-line"
fi

python3 - "$css" "$px" <<'PY'
import re, sys
path, px = sys.argv[1:]
css = open(path).read()
rule = re.compile(r"(\.grouped-window-list-item-box\.(?:top|bottom|left|right)\s*\{[^}]*?border-(?:bottom|left|right)-width:\s*)\d+px")
css, count = rule.subn(lambda m: m[1] + px + "px", css)
if not count:
    sys.exit("This theme doesn't draw the line in a way this script knows.")
open(path, "w").write(css)
PY
reload "$theme"
echo "The line is now ${px}px in $theme."
