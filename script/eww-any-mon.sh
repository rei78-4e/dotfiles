#!/usr/bin/env sh

n=$(niri msg --json outputs | jq length)

for w in clock ws-show; do
    for i in $(seq 0 $((n - 1))); do
        eww open "$w" --id "$w$i" --arg monitor="$i"
    done
done
