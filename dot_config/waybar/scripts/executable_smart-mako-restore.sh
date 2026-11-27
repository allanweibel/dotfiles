#!/usr/bin/env bash
set -u

RESTORE_COUNT=3
for _ in $(seq 1 "$RESTORE_COUNT"); do
  makoctl restore 2>/dev/null || break
done
