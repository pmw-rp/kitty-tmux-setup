# Remote hosts often lack terminfo for xterm-kitty / tmux-256color; send a TERM they all know.
ssh() { TERM=xterm-256color command ssh "$@"; }
