# Taskbar Line Thickness

Makes the accent-coloured line under open apps in Cinnamon's taskbar (the **Grouped window list** applet) thicker. Mint's themes draw it 2px thick and have no setting for it.

```bash
./taskbar-line.sh        # 5px
./taskbar-line.sh 3      # any size from 0 to 12px
./taskbar-line.sh --undo
```

It changes the desktop (Cinnamon) theme you're using now, straight away:

- **A theme in `~/.themes`** is edited in place, and the original is kept next to it as `cinnamon.css.before-taskbar-line`.
- **One of Mint's own themes** is copied to `~/.themes` first, such as `Mint-Y-Dark-Taskbar`, and that copy is used. Mint's updates to the original don't reach the copy; to get them, run `--undo` and then the script again.

On a side panel, the line at the side of the button gets thicker instead.

The line's colour comes from the theme, so choose another accent in **System Settings → Themes** to change it, then run the script again.

Tested on Linux Mint 27 with Mint-Y-Dark and a theme based on it.
