# Terminal: velocitty and Powerlevel10k

Three fixes for a [Powerlevel10k](https://github.com/romkatv/powerlevel10k) prompt in velocitty, the terminal in Linux Mint 27:

| Problem | Cause | Fix |
|---|---|---|
| **Prompt icons are tiny** (Mint logo, home, clock) | The "Mono" Nerd Fonts shrink every icon to one character wide | Use `FiraCode Nerd Font` instead of `FiraCode Nerd Font Mono`. The letters are the same. |
| **A 1px line under the slanted separators** | The font's slants (`\uE0BA`, `\uE0BC`) can end partway through the last row of pixels | Use `◢` (`\u25E2`) and `◤` (`\u25E4`), which the terminal draws itself, so they fit exactly |
| **No transparency setting** | velocitty doesn't have one | A colour palette with a clear background, plus a small GTK 4 style that sets how see-through the window is |

It also makes programs that ask for bold text get the regular weight.

## Install

```bash
./install.sh          # 94% solid
./install.sh 0.85     # more see-through
```

Then close **all** terminal windows and open one again. A terminal that was open while the font was installed can't see it, and shows widely spaced text instead.

The script:

- downloads FiraCode Nerd Font (Light, Regular, Retina and Medium) from [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) if you don't have it
- changes the four separator lines in `~/.p10k.zsh`, only where they use the slants
- adds the "Kitty" palette to velocitty, and a marked block to `~/.config/gtk-4.0/gtk.css`
- sets velocitty's font to size 11

It doesn't install zsh or Powerlevel10k. Without velocitty (Mint 22), it still fixes the font and separators; choose `FiraCode Nerd Font` in your terminal's settings yourself.

**Running `p10k configure` again** rewrites `~/.p10k.zsh`, so run `./install.sh` afterwards.

## Fix only the separators

In `~/.p10k.zsh`, change these four lines, then run `exec zsh`:

```zsh
typeset -g POWERLEVEL9K_LEFT_SEGMENT_SEPARATOR='\u25E4'
typeset -g POWERLEVEL9K_RIGHT_SEGMENT_SEPARATOR='\u25E2'
typeset -g POWERLEVEL9K_LEFT_PROMPT_FIRST_SEGMENT_START_SYMBOL='\u25E2'
typeset -g POWERLEVEL9K_RIGHT_PROMPT_LAST_SEGMENT_END_SYMBOL='\u25E4'
```

## Uninstall

```bash
./install.sh --uninstall
```

This restores the separators and velocitty's previous font and palette. The font files stay.

Tested on Linux Mint 27 (Cinnamon, Wayland).
