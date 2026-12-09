#!/bin/zsh
# kitty's `shell`: ask whether to attach to tmux or start a plain shell.

printf "Attach to tmux session 'main'? [Y/n] "
read -sk 1 reply
echo

if [[ $reply == [nN] ]]; then
  exec "$SHELL" -l
fi

# Mark this kitty window as running tmux, so the tmux key mappings in kitty.conf apply to it.
printf '\e]1337;SetUserVar=in_tmux=%s\a' "$(printf 1 | base64)"
exec /opt/homebrew/bin/tmux new-session -A -s main
