#!/usr/bin/env bash
set -u

HISTORY="$(makoctl history 2>/dev/null || true)"
COUNT="$(printf '%s\n' "$HISTORY" | awk '
  BEGIN { count = 0 }
  /^  App name:/ {
    app = $3
    if (app != "volume-osd" &&
        app != "volume-osd-muted" &&
        app != "brightness-osd" &&
        app != "lang-osd") {
      count++
    }
  }
  END { print count }
')"

if (( COUNT > 0 )); then
  printf '{"text": "<span size='\''14000'\''>󰅸</span>", "tooltip": "%d notification(s) in history (click to restore, right-click to clear)"}\n' "$COUNT"
else
  printf '{"text": "<span size='\''14000'\''>󰂜</span>", "tooltip": "No notifications in history"}\n'
fi
