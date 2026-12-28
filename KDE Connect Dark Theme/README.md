# KDE Connect Dark Theme and Icons

Fixes KDE Connect on Cinnamon when it stays in light mode, or when its icons are missing. Tested on Linux Mint 27.

| Problem | Cause |
|---|---|
| Missing icons | On Mint 27, Qt 6's SVG icon plugin is in its own package, `qt6-svg-plugins`, and KDE Connect doesn't install it |
| Light mode | KDE apps don't follow Mint's theme. They read their colours from `~/.config/kdeglobals`, which doesn't exist on Cinnamon |

## Install

```bash
./install.sh
```

This installs the icon plugin if it's missing, and creates `kdeglobals` with dark colours that go with [Windows-10-Dark](../Windows%2010%20Theme%20Tweaks/), Papirus-Dark icons (or Breeze Dark if you don't have Papirus) and Mint-Y green. For another accent colour:

```bash
./install.sh '#0078D7'
```

Then close KDE Connect and open it again.

## Good to know

- Other KDE apps use the same file, so they turn dark too.
- It doesn't follow Mint's theme. If you change your accent colour, run the installer again.
- If you already had a `kdeglobals`, it's saved as `kdeglobals.before-dark-theme` and replaced.

To only fix the icons, run `sudo apt install qt6-svg-plugins`.

## Uninstall

```bash
./install.sh --uninstall
```

This brings back your old settings, if you had any. The icon plugin stays installed.
