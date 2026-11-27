#!/usr/bin/env bash
set -u

BRIGHTNESS="$(brightnessctl get 2>/dev/null || true)"
MAX="$(brightnessctl max 2>/dev/null || true)"
[ -n "$BRIGHTNESS" ] && [ -n "$MAX" ] && [ "$MAX" -gt 0 ] || exit 0

PERCENT=$(( 100 * BRIGHTNESS / MAX ))

makoctl list 2>/dev/null | awk '
  /^Notification [0-9]+:/ { id = $2; sub(/:$/, "", id) }
  /App name: (volume-osd|volume-osd-muted|lang-osd)$/ { if (id != "") system("makoctl dismiss -n " id) }
' || true

notify-send -a "brightness-osd"   -h string:x-canonical-private-synchronous:brightness   -h int:value:"$PERCENT" "" "🔆 Brightness: ${PERCENT}%"   -u low
