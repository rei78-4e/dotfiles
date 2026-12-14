#!/usr/bin/env bash
self=$(realpath "$0")
S=quad

if [ "$1" != pane ]; then
  tmux kill-session -t "$S" 2>/dev/null
  tmux new-session -d -s "$S" "nix shell nixpkgs#fortune nixpkgs#cowsay -c '$self' pane"
  if [ -n "$TMUX" ]; then tmux switch-client -t "$S"; else tmux attach -t "$S"; fi
  exit
fi

split() { tmux split-window "$@" -P -F '#{pane_id}' -e "PATH=$PATH" "'$self' pane"; }

while true; do
  read -r w h < <(tmux display -p -t "$TMUX_PANE" '#{pane_width} #{pane_height}')
  COLUMNS=$w LINES=$h sl -e | lolcat
  #  (( w < 60 || h < 16 )) && continue        # 小さすぎるペインは分割しない
  r=$(split -h -t "$TMUX_PANE") || continue
  split -v -t "$TMUX_PANE" >/dev/null
  split -v -t "$r" >/dev/null
done
