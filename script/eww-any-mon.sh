#!/usr/bin/env sh

n=$(niri msg --json outputs | jq length)
for i in $(seq 0 $((n - 1))); do
  eww open clock --id "clock$i" --arg monitor="$i"
done
