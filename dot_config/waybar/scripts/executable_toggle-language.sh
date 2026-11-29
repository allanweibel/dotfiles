#!/usr/bin/env bash
set -u

# Cycle XKB layout across all keyboards
hyprctl switchxkblayout all next >/dev/null 2>&1 || true

# Query active keymap from Hyprland JSON
kb="$(hyprctl devices -j 2>/dev/null | jq -r '([.keyboards[] | select(.main == true) | .active_keymap] + [.keyboards[].active_keymap]) | first // empty')"
[ -n "$kb" ] || kb="Unknown"

if [[ "$kb" == *"English"* || "$kb" == *"US"* ]]; then
    ICON="$HOME/.config/mako/icons/US.png"
else
    ICON="$HOME/.config/mako/icons/CH.png"
fi

# Dismiss competing OSD notifications if visible
makoctl list 2>/dev/null | awk '
  /^Notification [0-9]+:/ { id = $2; sub(/:$/, "", id) }
  /App name: (volume-osd|volume-osd-muted|brightness-osd)$/ { if (id != "") system("makoctl dismiss -n " id) }
' || true

notify-send -a "lang-osd" \
  -h string:x-canonical-private-synchronous:lang \
  -i "$ICON" \
  "Keyboard Layout" "Switched to $kb" \
  -u low
