# Linux Mint Tweaks

Personal repository for Linux Mint customizations, scripts, and tweaks.

## Contents

- [Fix NTFS Partition Nemo Action](#fix-ntfs-partition-nemo-action)
- [Papirus Folder Color](#papirus-folder-color)
- [Nemo Empty Folder Icon](Nemo%20Empty%20Folder%20Icon/)
- [Panel Configurations](Panel/)
- [Text Extractor](Text%20Extractor/)
- [Theme Setup: the whole dark look in one script](Theme%20Setup/)
- [Windows 10 Theme Tweaks](#windows-10-theme-tweaks)
- [KDE Connect Dark Theme and Icons](KDE%20Connect%20Dark%20Theme/)
- [Taskbar Line Thickness](Taskbar%20Line%20Thickness/)
- [Terminal: velocitty and Powerlevel10k](Terminal%20%28velocitty%20%2B%20Powerlevel10k%29/)
- [Fingerprint Reader (Goodix 53xc)](#fingerprint-reader-goodix-53xc)
- ["Linux Mint" in the Boot Menu](GRUB%20Linux%20Mint%20Entry/)
- [G-Mode Fan Boost (Dell G3)](#g-mode-fan-boost-dell-g3)
- [Battery Charge Limit](#battery-charge-limit)
- [Show Panel in Fullscreen Apps (X11)](#show-panel-in-fullscreen-apps-x11)
- [Unplugged Ethernet Route Fix](#unplugged-ethernet-route-fix)
- [Stremio for libmpv2 (separate repo)](https://github.com/Shantil-K/stremio-libmpv2)
- [Clean Install (backup and restore everything)](#clean-install)

---

# Fix NTFS Partition Nemo Action

This Nemo action allows you to run `ntfsfix` on an NTFS partition directly from the Nemo file manager.

## Installation

1.  Copy the `fix-ntfs.nemo_action` file to `~/.local/share/nemo/actions/`.
2.  Restart Nemo.

## Usage

1.  Open Nemo and navigate to the directory where your NTFS partition is mounted.
2.  Right-click on the directory.
3.  Select "Fix NTFS Partition" from the context menu.

This will execute the `fix_ntfs_gui.sh` script, which in turn runs `ntfsfix` on the selected partition.

---

# Papirus Folder Color

Customize Papirus folder icon colors systemwide (e.g. to yellow) using `papirus-folders`.

See the [Papirus Folder Color guide and script](Papirus%20Folder%20Color/) for full details and automation.

It also brings back Nemo's [right-click folder colour menu](Papirus%20Folder%20Color/#colour-single-folders-from-the-right-click-menu), which Mint only offers for its own icons.

### Quick Command (Set to Yellow)
```bash
for theme in Papirus Papirus-Dark Papirus-Light; do
    sudo papirus-folders -C yellow --theme "$theme"
done
nemo -q
```

### Colored Icons at Smallest Zoom Level (66% or 33%) — Permanent Fix
By default, Papirus falls back to monochrome 16x16 folder assets at small zoom levels. To keep colored folders at 33% and 66% zoom:
```bash
# 1. Replace 16x16 places with colored 32x32 assets
sudo cp -r /usr/share/icons/Papirus/32x32/places/* /usr/share/icons/Papirus/16x16/places/

# 2. Refresh icon cache and Nemo
sudo gtk-update-icon-cache /usr/share/icons/Papirus/
nemo -q
```
*(See [Papirus Folder Color](Papirus%20Folder%20Color/) for the automated script with backup/restore options)*


---

# Windows 10 Theme Tweaks

A small app that fixes the Windows-10-Dark GTK theme's title bar buttons (so the close button's red highlight fills the corner) and gives the theme an accent colour of your choice (any Mint accent or a custom colour), dark checkboxes, radio buttons and switches, grey buttons, and accent-coloured main buttons. It also has preview windows showing every control for each kind of Mint app (GTK3, libhandy, GTK4/libadwaita).

See [Windows 10 Theme Tweaks](Windows%2010%20Theme%20Tweaks/) for details.

### Quick Start
```bash
cd "Windows 10 Theme Tweaks" && ./install.sh
```

---

# Fingerprint Reader (Goodix 53xc)

Makes the Goodix fingerprint reader found in Dell laptops (e.g. the G3 3590, sensor `27c6:530c`) work for login, the lock screen and `sudo`, using Dell's proprietary `libfprint-2-tod1-goodix` driver. Also covers dual booting with Windows.

See [Fingerprint (Goodix 53xc)](Fingerprint%20(Goodix%2053xc)/) for details.

### Quick Start
```bash
cd "Fingerprint (Goodix 53xc)" && ./install.sh
fprintd-enroll -f right-index-finger
```

---

# "Linux Mint" in the Boot Menu

Mint's boot menu calls it "Ubuntu". This changes the text to "Linux Mint" without touching how it boots, and new kernels keep working.

See [GRUB Linux Mint Entry](GRUB%20Linux%20Mint%20Entry/) for how it works and how to undo it.

### Quick Start
```bash
cd "GRUB Linux Mint Entry" && ./install.sh
```

---

# G-Mode Fan Boost (Dell G3)

Makes the G key and a Cinnamon panel applet control the fans on a Dell G-series laptop, like Game Shift on Windows. Fan speed = Dell's automatic curve + a boost from 0 to 100. The G key cycles through your levels (default Automatic, +33, +66, +100), and the applet shows fan speeds and temperatures with a level menu, a slider, and scroll-to-adjust. Needs kernel 6.15 or newer (`alienware_wmi` fan boost).

See [G-Mode Fan Boost](G-Mode%20Fan%20Boost/) for how it works, measured fan speeds, and settings.

### Quick Start
```bash
cd "G-Mode Fan Boost" && ./install.sh
g-fan-boost status
```

---

# Battery Charge Limit

Keeps a plugged-in laptop battery from sitting at 96–100% all the time, which wears it out faster. In **Custom** mode it only charges below 50% and stops at 90%. Switch to **Standard** when you need a full charge.

See [Battery Charge Limit](Battery%20Charge%20Limit/) for the script, manual commands and how to make it stick in the BIOS.

### Quick Start
```bash
./"Battery Charge Limit"/battery_charge_mode.sh custom      # 50–90%
./"Battery Charge Limit"/battery_charge_mode.sh standard    # charge to 100%
```

---

# Show Panel in Fullscreen Apps (X11)

Reach the panel or menu from a fullscreen game, video or browser. `super_switch.sh` makes one shortcut do two things: in a fullscreen window it sends `Super+S` (to show the panel/desklets), otherwise it sends `Shift+Super+Home` (to open the menu). Needs `xdotool` and an X11 session; it doesn't work on Wayland.

See [Show Panel in Fullscreen Apps (X11)](Show%20Panel%20in%20Fullscreen%20Apps%20%28X11%29/) for setup.

---

# Unplugged Ethernet Route Fix

After unplugging an Ethernet cable, the router page (`192.168.0.1`) and other LAN devices can stop responding while Wi-Fi internet still works. The dead port's routes stay in the table and beat Wi-Fi's. Setting `ignore_routes_with_linkdown = 1` makes the kernel skip them.

See [Unplugged Ethernet Route Fix](Unplugged%20Ethernet%20Route%20Fix/) for the explanation, manual commands and how to undo it.

### Quick Start
```bash
./"Unplugged Ethernet Route Fix"/ignore_linkdown_routes.sh enable
```

---

# Clean Install

Back up this whole setup and put it back on a fresh Linux Mint, LMDE or newer Mint: apps and repositories, Cinnamon panels, applets, shortcuts and themes, kitty and zsh, Helium settings, the GRUB menu, `/etc` tweaks, and this repo's fingerprint and G-Mode installers. Secrets (SSH keys, browser logins, Wi-Fi passwords, tokens) go into a separate private archive that is never committed.

See [Clean Install](Clean%20Install/) for the install-time partition choices and every step.

### Quick Start
```bash
# old system
cd "Clean Install" && ./backup.sh        # copy ~/mint-private-backup-<date>.tar to a USB drive
# new system
cd "Clean Install" && ./restore.sh --private /media/$USER/<usb>/mint-private-backup-<date>.tar
```
