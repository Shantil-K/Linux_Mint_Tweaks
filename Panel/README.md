# Panel

My Cinnamon panel on Linux Mint 27 (Cinnamon 6.8): a 40px bar at the bottom, with the menu and apps on the left, workspaces in the middle, and the tray and clock on the right.

| File | What it sets |
|---|---|
| `Start Menu/config.json` | Menu size, sidebar and the Windows logo (`Windows.png`) |
| `Grouped Window List/config.json` | Pinned apps, window previews and badges |
| `Workspace Switcher/config.json` | Small previews instead of numbers |
| `Calendar/config.json` | Clock as `Wednesday, December 30, 3:45:10 PM`, with week numbers |
| `layout.ini` | Panel height, icon sizes, and which applets go where |

## Use an applet's settings

1. If it's the menu, first open `config.json` and change `menu-icon` to where you saved `Windows.png`.
2. Right-click the applet and choose **Configure**.
3. Open the **⋮** menu, choose **Import from a file**, and pick the `config.json`.

## Use the whole layout

This **replaces your current panel**, so save it first:

```bash
dconf dump /org/cinnamon/ > ~/cinnamon-backup.ini
dconf load / < layout.ini
```

Log out and back in, then import the applet settings above. To go back, run `dconf load /org/cinnamon/ < ~/cinnamon-backup.ini`.

The layout includes two applets that don't come with Mint: [G-Mode Fan Boost](../G-Mode%20Fan%20Boost/) and `kdecapplet@joejoetv` (KDE Connect, from **System Settings > Applets > Download**).
