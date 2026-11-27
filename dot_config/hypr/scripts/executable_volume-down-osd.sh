#!/usr/bin/env bash
wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
"$HOME/.config/hypr/scripts/send-volume-osd.sh"
