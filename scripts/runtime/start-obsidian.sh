#!/usr/bin/env bash
set -euo pipefail

for _ in $(seq 1 100); do
  xdpyinfo -display "${DISPLAY}" >/dev/null 2>&1 && break
  sleep 0.1
done

exec /usr/bin/obsidian --no-sandbox --disable-gpu
