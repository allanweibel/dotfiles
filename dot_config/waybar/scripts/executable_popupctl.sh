#!/usr/bin/env bash
set -u

case "${1:-}" in
  wlan)
    if command -v impala >/dev/null 2>&1 && systemctl is-active --quiet iwd.service; then
        "$HOME/.config/waybar/scripts/launch_floating.sh" wlan impala
    elif command -v nmtui >/dev/null 2>&1; then
        "$HOME/.config/waybar/scripts/launch_floating.sh" wlan "env NEWT_COLORS_FILE=$HOME/.config/waybar/nmtui-tokyonight.palette nmtui" --override color0=#24273A --override window_padding_width=0
    else
        notify-send "Network" "Neither impala (iwd) nor nmtui is available."
    fi
    ;;
  bt | bluetooth)
    if systemctl is-active --quiet bluetooth.service && command -v bluetui >/dev/null 2>&1; then
        "$HOME/.config/waybar/scripts/launch_floating.sh" bt bluetui
    else
        notify-send "Bluetooth" "Bluetooth service is inactive (expected inside a VM without a Bluetooth adapter)."
    fi
    ;;
  *)
    echo "Usage: popupctl.sh {wlan|bt|bluetooth}" >&2
    exit 1
    ;;
esac
