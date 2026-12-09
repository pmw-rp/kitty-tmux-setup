# kitty + tmux terminal setup

kitty as the terminal, tmux for tabs/splits, and tmux-resurrect + tmux-continuum so
sessions come back after quitting kitty or rebooting. macOS, Apple Silicon (Homebrew
in `/opt/homebrew`).

## Install

```sh
./install.sh
```

Then quit kitty (Cmd+Q) and reopen it. The script is safe to re-run; anything it
replaces is moved to `<name>.backup-<timestamp>`.

It:

- installs `tmux` (and kitty, if `/Applications/kitty.app` is missing) with Homebrew
- copies **SF Mono Terminal** from Terminal.app into `~/Library/Fonts` (Apple's font
  isn't stored in this repo)
- symlinks `~/.config/kitty` → `kitty/` and `~/.tmux.conf` → `tmux/tmux.conf`
- installs TPM and the resurrect/continuum plugins
- sources `zsh/ssh-term.zsh` from `~/.zshrc`
- installs the k9s transparent skin and selects it

Because `~/.config/kitty` points at this repo, changes made by kitty's theme picker
land here too and show up in `git diff`.

## Layout

| Path | What |
|---|---|
| `kitty/kitty.conf` | Font, window, tmux key mappings, theme include |
| `kitty/tmux-launch.sh` | kitty's `shell`: asks *Attach to tmux session 'main'? [Y/n]* |
| `kitty/current-theme.conf` | Active theme (written by the theme picker) |
| `kitty/themes/` | Custom themes shown in the picker: **Clear Dark** (from Terminal.app's profile), **Dracula** |
| `tmux/tmux.conf` | tmux settings, mouse/scroll handling, status bar, plugins |
| `zsh/ssh-term.zsh` | `ssh` wrapper sending `TERM=xterm-256color` to remote hosts |
| `k9s/skins/transparent.yaml` | k9s skin that uses the terminal's background |

## Sessions

- Every new kitty window asks: **Enter** attaches to tmux session `main`, **n** gives a
  plain zsh.
- continuum saves every 15 minutes and restores automatically when the tmux server
  starts (e.g. after a reboot). Save by hand with `Ctrl-b Ctrl-s` before quitting.
- Restored: sessions, windows, splits, working directories, pane contents, and
  `vim`/`less`/`man`/… plus `claude` (restarted as `claude -c`).
- Quitting kitty doesn't stop the tmux server. After editing `tmux.conf`, run
  `tmux source-file ~/.tmux.conf`.

## Shortcuts

In a kitty window attached to tmux (in plain-shell windows these keep kitty's own
behaviour):

| Keys | Action |
|---|---|
| `Cmd+T` / `Ctrl+Shift+T` | New tmux window (tab), in the current directory |
| `Cmd+W` | Close window (asks y/n) |
| `Cmd+1` … `Cmd+9` | Go to window 1–9 |
| `Ctrl+Shift+←/→`, `Cmd+Shift+[ / ]`, `Ctrl+(Shift+)Tab` | Previous / next window |
| `Cmd+Enter` | Split top/bottom |
| `Cmd+Shift+Enter`, `Ctrl+Shift+Enter` | Split side-by-side |

Everywhere:

| Keys | Action |
|---|---|
| `Cmd+Shift+T` | Theme picker |
| `Cmd+click` (or `Shift+click`) | Open link |
| `Ctrl+Cmd+,` | Reload kitty config |

tmux (`Ctrl-b` then …): `,` rename window · `z` zoom pane · `x` close pane ·
arrows move between panes · `Space` cycle layouts · `s` pick session · `d` detach.

## Mouse

- Wheel in full-screen apps that don't use the mouse (k9s, less, man) sends arrow keys.
- In `hx` the wheel always sends arrow keys, so it also moves through pickers.
- Apps with their own mouse support (Claude Code, vim) get real wheel events.
- At a shell prompt, scrolling up enters tmux scrollback (`q` to leave).

## Notes

- tmux is launched by absolute path (`/opt/homebrew/bin/tmux`) because kitty starts it
  without a login shell; `tmux.conf` also adds Homebrew to the server's `PATH` so the
  plugins' autosave/restore can find `tmux`.
- Kittens (e.g. `kitten themes`) don't get full keyboard input through tmux, which is
  why the theme picker is bound to a kitty overlay.
