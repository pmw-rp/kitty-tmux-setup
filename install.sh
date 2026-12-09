#!/usr/bin/env bash
# Install the kitty + tmux setup from this repo. Safe to re-run: anything it
# would replace is moved aside to <name>.backup-<timestamp> first.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

step() { printf '\n==> %s\n' "$*"; }

# link SRC DST: make DST a symlink to SRC, backing up whatever is there.
link() {
  local src=$1 dst=$2
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "ok      $dst"
    return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst.backup-$STAMP"
    echo "backup  $dst -> $dst.backup-$STAMP"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "linked  $dst -> $src"
}

step "Homebrew packages"
BREW="$(command -v brew || echo /opt/homebrew/bin/brew)"
[ -x "$BREW" ] || { echo "Homebrew is required: https://brew.sh" >&2; exit 1; }
if "$BREW" list --formula tmux >/dev/null 2>&1; then echo "ok      tmux"; else "$BREW" install tmux; fi
if [ -d /Applications/kitty.app ]; then echo "ok      kitty"; else "$BREW" install --cask kitty; fi

step "Font: SF Mono Terminal (copied from Terminal.app)"
FONTS=/System/Applications/Utilities/Terminal.app/Contents/Resources/Fonts
for f in SFMono-Terminal.ttf SFMonoItalic-Terminal.ttf; do
  if [ -f "$HOME/Library/Fonts/$f" ]; then
    echo "ok      $f"
  elif [ -f "$FONTS/$f" ]; then
    cp "$FONTS/$f" "$HOME/Library/Fonts/" && echo "copied  $f"
  else
    echo "missing $FONTS/$f — kitty will fall back to another font" >&2
  fi
done

step "Config links"
link "$REPO/kitty"          "$HOME/.config/kitty"
link "$REPO/tmux/tmux.conf" "$HOME/.tmux.conf"

step "tmux plugins (TPM, resurrect, continuum)"
if [ -d "$HOME/.tmux/plugins/tpm" ]; then
  echo "ok      tpm"
else
  git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi
BREW_BIN="$("$BREW" --prefix)/bin"
PATH="$BREW_BIN:$PATH" "$HOME/.tmux/plugins/tpm/bin/install_plugins"
if "$BREW_BIN/tmux" has-session 2>/dev/null; then
  "$BREW_BIN/tmux" source-file "$HOME/.tmux.conf" && echo "reloaded running tmux server"
fi

step "zsh: ssh TERM fix"
SOURCE_LINE="source \"$REPO/zsh/ssh-term.zsh\""
if grep -qF "$SOURCE_LINE" "$HOME/.zshrc" 2>/dev/null; then
  echo "ok      ~/.zshrc"
else
  printf '\n# kitty/tmux setup (%s)\n%s\n' "$REPO" "$SOURCE_LINE" >> "$HOME/.zshrc"
  echo "added   source line to ~/.zshrc"
fi

step "k9s: transparent skin"
K9S="${XDG_CONFIG_HOME:+$XDG_CONFIG_HOME/k9s}"
K9S="${K9S:-$HOME/Library/Application Support/k9s}"
link "$REPO/k9s/skins/transparent.yaml" "$K9S/skins/transparent.yaml"
if [ ! -f "$K9S/config.yaml" ]; then
  printf 'k9s:\n  ui:\n    skin: transparent\n' > "$K9S/config.yaml"
  echo "created $K9S/config.yaml"
elif grep -qE '^ +skin:' "$K9S/config.yaml"; then
  echo "ok      skin already set: $(grep -E '^ +skin:' "$K9S/config.yaml" | xargs)"
elif grep -qE '^  ui:$' "$K9S/config.yaml"; then
  cp "$K9S/config.yaml" "$K9S/config.yaml.backup-$STAMP"
  sed -i '' 's/^  ui:$/  ui:\
    skin: transparent/' "$K9S/config.yaml"
  echo "set     skin: transparent in $K9S/config.yaml"
else
  echo "add 'skin: transparent' under k9s.ui in $K9S/config.yaml by hand" >&2
fi

step "Done"
echo "Restart kitty (Cmd+Q, reopen) to pick everything up."
