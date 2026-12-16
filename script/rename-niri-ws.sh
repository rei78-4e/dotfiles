#!/usr/bin/env sh

ws=$(niri msg -j workspaces)

echo "$ws" \
  | jq -r '.[] | select(.name != null and .active_window_id == null) | .name' \
  | while IFS= read -r name; do
      niri msg action unset-workspace-name "$name"
    done

# フォーカス中が空の名前付きなら、移動して片付けさせる
if echo "$ws" | jq -e 'any(.[]; .is_focused and .name != null and .active_window_id == null)' >/dev/null; then
  niri msg action focus-workspace-previous
fi

names=$(niri msg -j workspaces | jq -r '.[] | select(.name != null) | .name')
n=$(printf '%s\n' "$names" | rofi -dmenu -p 'ws') || exit
[ -z "$n" ] && exit
if printf '%s\n' "$names" | grep -qx "$n"; then
  niri msg action focus-workspace "$n"
else
  niri msg action set-workspace-name "$n"
fi
