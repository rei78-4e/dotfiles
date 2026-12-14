#!/usr/bin/env bash

set -euo pipefail

if systemctl --user is-active noctalia.service; then
  noctalia msg panel-toggle clipboard
else
  # rofi の出力をいったん受ける。パイプで直接 wl-copy に繋ぐと、
  # キャンセル時 (rofi が出力なしで終了) に空データが wl-copy に渡り、
  # 現在のクリップボードが空で上書きされる。
  selected="$(cliphist list | rofi -dmenu -p ' ')" || exit 0
  [[ -n "$selected" ]] || exit 0

  # sleep 0.1
  printf '%s\n' "$selected" | cliphist decode | wl-copy

fi
