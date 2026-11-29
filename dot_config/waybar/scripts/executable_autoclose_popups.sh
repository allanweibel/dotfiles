#!/usr/bin/env bash
set -u

while true; do
    active_class="$(hyprctl activewindow -j 2>/dev/null | jq -r '.class // empty')"

    for popup in "popup-wlan" "popup-bt"; do
        if [ "$active_class" != "$popup" ]; then
            hyprctl clients -j 2>/dev/null | jq -r --arg CLASS "$popup" '.[] | select(.class == $CLASS) | .address' | while read -r win; do
                [ -n "$win" ] && hyprctl dispatch "hl.dsp.window.close({ window = 'address:$win' })" >/dev/null 2>&1 || true
            done
        fi
    done

    popup_count="$(hyprctl clients -j 2>/dev/null | jq '[.[] | select(.class | test("^popup-"))] | length' 2>/dev/null || echo 0)"
    if [ "${popup_count:-0}" -eq 0 ]; then
        break
    fi

    sleep 0.3
done
