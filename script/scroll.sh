#!/usr/bin/env bash
# Emit one wheel step in the given direction.
# Key repeat is handled by niri (bind ... repeat=true), so no loop here.
# Tune speed with SCROLL_STEP (wheel clicks per event).

delta="${SCROLL_STEP:-4}"

x_delta=0
y_delta=0

case "$1" in
up | u)
  y_delta=-$delta
  ;;
down | d)
  y_delta=$delta
  ;;
left | l)
  x_delta=-$delta
  ;;
right | r)
  x_delta=$delta
  ;;
*)
  echo "Usage: $0 {up|down|left|right}" >&2
  exit 1
  ;;
esac

exec wlrctl pointer scroll "$y_delta" "$x_delta"
