#!/usr/bin/env bash
set -u

APP_ID="${1:?Missing app id}"
COMMAND="${2:?Missing command}"
shift 2
KITTY_EXTRA_ARGS=("$@")
CLASS_NAME="popup-$APP_ID"

# If this popup is already open, close it (toggle behavior)
EXISTING_WIN_ID="$(hyprctl clients -j 2>/dev/null | jq -r --arg CLASS "$CLASS_NAME" '.[] | select(.class == $CLASS) | .address' | head -n 1)"
if [ -n "$EXISTING_WIN_ID" ]; then
    hyprctl dispatch "hl.dsp.window.close({ window = 'address:$EXISTING_WIN_ID' })" >/dev/null 2>&1 || true
    exit 0
fi

# Close any other open Waybar popup first
for popup in "popup-wlan" "popup-bt"; do
    if [ "$popup" != "$CLASS_NAME" ]; then
        hyprctl clients -j 2>/dev/null | jq -r --arg CLASS "$popup" '.[] | select(.class == $CLASS) | .address' | while read -r win; do
            [ -n "$win" ] && hyprctl dispatch "hl.dsp.window.close({ window = 'address:$win' })" >/dev/null 2>&1 || true
        done
    fi
done

# Launch the TUI in a floating Kitty popup window
nohup kitty --class "$CLASS_NAME" --title "Floating-$APP_ID" --override default_pointer_shape=arrow "${KITTY_EXTRA_ARGS[@]}" sh -c "exec $COMMAND" >/dev/null 2>&1 &

# Wait briefly for the window to appear and focus it
for _ in $(seq 1 25); do
    sleep 0.1
    WIN_ID="$(hyprctl clients -j 2>/dev/null | jq -r --arg CLASS "$CLASS_NAME" '.[] | select(.class == $CLASS) | .address' | head -n 1)"
    if [ -n "$WIN_ID" ]; then
        hyprctl dispatch "hl.dsp.focus({ window = 'address:$WIN_ID' })" >/dev/null 2>&1 || true
        break
    fi
done

# Start autoclose watcher once if not already running
if ! pgrep -f "waybar/scripts/autoclose_popups.sh" >/dev/null 2>&1; then
    nohup "$HOME/.config/waybar/scripts/autoclose_popups.sh" >/dev/null 2>&1 &
fi
