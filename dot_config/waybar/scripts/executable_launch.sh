#!/usr/bin/env bash
set -euo pipefail

pkill -x waybar 2>/dev/null || true
sleep 0.2
nohup uwsm app -- waybar >/dev/null 2>&1 &
