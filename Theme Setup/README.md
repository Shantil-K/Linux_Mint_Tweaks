# Theme Setup

One script that gives Linux Mint Cinnamon a dark Windows 10 look:

- Downloads the [Windows-10-Dark](https://github.com/B00merang-Project/Windows-10-Dark) theme, installs [Windows 10 Theme Tweaks](../Windows%2010%20Theme%20Tweaks/) and applies it
- Installs and turns on [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) icons
- Makes [empty folders look empty](../Nemo%20Empty%20Folder%20Icon/) in Files (Nemo)
- Adds a [right-click menu to colour single folders](../Papirus%20Folder%20Color/#colour-single-folders-from-the-right-click-menu). It doesn't change the colour of all folders.

## Install

```bash
wget https://github.com/Shantil-K/Linux_Mint_Tweaks/releases/latest/download/theme-setup.sh
bash theme-setup.sh
```

Run it as your normal user, without `sudo`. It asks for your password when it needs it. **Log out and back in** when it's done.

The accent is Mint green. To choose another, use a Mint accent name or any colour:

```bash
bash theme-setup.sh --accent orange
bash theme-setup.sh --accent '#0078D7'
```

If you've cloned this repo, run `./theme-setup.sh` here instead. You can run it again at any time.

## Which apps are covered

| Apps | Covered |
|---|---|
| Mint's own and other GTK3 apps (Files, Settings, Text Editor...) | Yes |
| Disks, Passwords and Keys | Yes. They normally switch to the GNOME look, so they get a small launcher that stops it |
| Admin apps that run as root (Software Sources, Users, Timeshift...) | Yes. Root gets a link to your theme in `/root/.themes` |
| libadwaita apps (Calculator, Celluloid, Fonts...) | On Linux Mint 27. Older versions can't theme them |
| KDE apps, such as KDE Connect | No. Use [KDE Connect Dark Theme](../KDE%20Connect%20Dark%20Theme/) |
| Other Qt apps (OBS, KeePassXC, VLC...), browsers, Electron apps and games | No. They use their own themes, which you change in their settings |
| The Cinnamon panel and menu | Not changed. Pick a style in System Settings > Themes |

## Uninstall

```bash
bash theme-setup.sh --uninstall
```

This brings back the theme and icon settings you had before. The Papirus package and the plain theme in `~/.themes` stay installed.

## New release

Push a tag such as `theme-setup-v1.0.1`. GitHub Actions publishes the script, set to download the files from that same tag.
