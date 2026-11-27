#!/usr/bin/env bash
wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
"$HOME/.config/hypr/scripts/send-volume-osd.sh"
