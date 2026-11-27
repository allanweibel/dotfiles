#!/usr/bin/env bash
wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 75%
"$HOME/.config/hypr/scripts/send-volume-osd.sh"
