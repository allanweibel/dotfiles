#!/usr/bin/env bash
brightnessctl s 10%+ >/dev/null 2>&1 || exit 0
"$HOME/.config/hypr/scripts/send-brightness-osd.sh"
