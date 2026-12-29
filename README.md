# Linux Mint Tweaks

Personal repository for Linux Mint customizations, scripts, and tweaks.

## Contents

- [Fix NTFS Partition Nemo Action](#fix-ntfs-partition-nemo-action)
- [Papirus Folder Color](#papirus-folder-color)
- [Nemo Empty Folder Icon](Nemo%20Empty%20Folder%20Icon/)
- [H.264 Video Playback Codecs](#h264-video-playback-codecs)
- [Package Dependencies Report](#package-dependencies-report)
- [Firefox Touchpad Zoom & Smooth Scrolling (X11)](#firefox-touchpad-zoom--smooth-scrolling-x11)
- [Panel Configurations](Panel/)
- [Text Extractor](Text%20Extractor/)
- [Windows Alternative Programs](Windows%20Alternative%20Programs/)
- [Theme Setup: the whole dark look in one script](Theme%20Setup/)
- [Windows 10 Theme Tweaks](#windows-10-theme-tweaks)
- [KDE Connect Dark Theme and Icons](KDE%20Connect%20Dark%20Theme/)
- [Taskbar Line Thickness](Taskbar%20Line%20Thickness/)
- [Terminal: velocitty and Powerlevel10k](Terminal%20%28velocitty%20%2B%20Powerlevel10k%29/)
- [Fingerprint Reader (Goodix 53xc)](#fingerprint-reader-goodix-53xc)
- [GRUB "Linux Mint" Entry That Follows Kernel Updates](#grub-linux-mint-entry-that-follows-kernel-updates)
- [G-Mode Fan Boost (Dell G3)](#g-mode-fan-boost-dell-g3)
- [Battery Charge Limit](#battery-charge-limit)
- [Linux Mint Shortcuts](#linux-mint-shortcuts)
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

# H.264 Video Playback Codecs

If you want H.264 video playback support (or experience playback issues with MP4/H.264 videos in media players or browsers), run:

```bash
sudo apt update && sudo apt install libavcodec-extra60 ffmpeg
```

See [Media Codecs](Media%20Codecs/) for more info or the helper script.

---

# Package Dependencies Report

Export forward and reverse dependency trees for all manually installed packages on your system.

See [Package Dependencies](Package%20Dependencies/) for prerequisites and the complete script.

### Quick Start
```bash
sudo apt update && sudo apt install -y apt-rdepends
./"Package Dependencies"/export_dependencies.sh
```

---

# Windows 10 Theme Tweaks

A small app that fixes the Windows-10-Dark GTK theme's title bar buttons (so the close button's red highlight fills the corner) and gives the theme an accent colour of your choice (any Mint accent or a custom colour), dark checkboxes, radio buttons and switches, grey buttons, and accent-coloured main buttons. It also has preview windows showing every control for each kind of Mint app (GTK3, libhandy, GTK4/libadwaita).

See [Windows 10 Theme Tweaks](Windows%2010%20Theme%20Tweaks/) for details.

### Quick Start
```bash
cd "Windows 10 Theme Tweaks" && ./install.sh
```

---

# Firefox Touchpad Zoom & Smooth Scrolling (X11)

Enables pinch-to-zoom gestures, smooth kinetic scrolling, and touchscreen gestures in Firefox, Waterfox, and other Gecko browsers on X11. Needs two things: `MOZ_USE_XINPUT2=1` set systemwide, and the **libinput** touchpad driver (the older synaptics driver can't send pinch gestures to apps).

See [Firefox Zoom (X11)](Firefox%20Zoom%20(X11)/) for the helper script, driver check and verification instructions.

### Quick Commands (Systemwide)
```bash
# 1. Environment variable
grep -qxF 'MOZ_USE_XINPUT2=1' /etc/environment || echo 'MOZ_USE_XINPUT2=1' | sudo tee -a /etc/environment

# 2. libinput driver for touchpads (instead of synaptics)
sudo apt install xserver-xorg-input-libinput
sudo mkdir -p /etc/X11/xorg.conf.d
printf 'Section "InputClass"\n    Identifier "touchpad libinput override"\n    MatchIsTouchpad "on"\n    MatchDevicePath "/dev/input/event*"\n    Driver "libinput"\n    Option "Tapping" "on"\nEndSection\n' | sudo tee /etc/X11/xorg.conf.d/90-touchpad-libinput.conf
```
*(Log out and log back in for changes to take effect across all application menus and launchers).*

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

# GRUB "Linux Mint" Entry That Follows Kernel Updates

If you renamed the "Ubuntu" boot entry to "Linux Mint" with Grub Customizer, the copied entry has the kernel version hard-coded, so kernel updates install but never get booted. This points the entry at the `/boot/vmlinuz` and `/boot/initrd.img` symlinks so it always boots the newest kernel and keeps the name.

See [GRUB Linux Mint Entry](GRUB%20Linux%20Mint%20Entry/) for how to check, the fix, and how to undo it.

### Quick Start
```bash
uname -r; readlink /boot/vmlinuz           # different versions = pinned
cd "GRUB Linux Mint Entry" && ./fix_custom_entry_kernel.sh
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

# Linux Mint Shortcuts

Keyboard shortcut helpers for Cinnamon. `super_switch.sh` makes one shortcut do two things: in a fullscreen window it sends `Super+S` (to show the panel/desklets), otherwise it sends `Shift+Super+Home` (to open the menu). Needs `xdotool` and X11.

See [Linux Mint Shortcuts](Linux%20Mint%20Shortcuts/) for setup.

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
