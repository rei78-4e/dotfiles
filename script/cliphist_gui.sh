#!/usr/bin/env bash

set -euo pipefail

selected="$(cliphist list | rofi -dmenu -p '')" || exit 0
[[ -n "$selected" ]] || exit 0

printf '%s\n' "$selected" | cliphist decode | wl-copy
