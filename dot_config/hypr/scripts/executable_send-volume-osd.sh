#!/usr/bin/env bash
set -u

volume_info="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true)"
[ -n "$volume_info" ] || exit 0

VOLUME="$(awk '{print int($2 * 100 + 0.5)}' <<< "$volume_info")"
IS_MUTED="$(grep -q MUTED <<< "$volume_info" && echo 1 || echo 0)"

# Dismiss competing OSD notifications if visible
makoctl list 2>/dev/null | awk -v muted="$IS_MUTED" '
  /^Notification [0-9]+:/ { id = $2; sub(/:$/, "", id) }
  /App name: volume-osd$/       { if (muted == 1 && id != "") system("makoctl dismiss -n " id) }
  /App name: volume-osd-muted$/ { if (muted == 0 && id != "") system("makoctl dismiss -n " id) }
  /App name: brightness-osd$/   { if (id != "") system("makoctl dismiss -n " id) }
  /App name: lang-osd$/         { if (id != "") system("makoctl dismiss -n " id) }
' || true

if [ "$IS_MUTED" -eq 1 ]; then
    ICON="<span foreground='#f38ba8'> </span>"
    TITLE="${ICON} <span foreground='#ffffff'>Muted</span>"
    APP_NAME="volume-osd-muted"
else
    ICON="<span foreground='#8AADF4'> </span>"
    TITLE="${ICON} <span foreground='#ffffff'>Volume: ${VOLUME}%</span>"
    APP_NAME="volume-osd"
fi

notify-send -a "$APP_NAME"   -h string:x-canonical-private-synchronous:volume   -h int:value:"$VOLUME" "" "$TITLE"   -u low
