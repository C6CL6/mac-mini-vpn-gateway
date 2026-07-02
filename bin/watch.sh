#!/bin/sh
set -u

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "$BASE_DIR/config.env"

mkdir -p "$(dirname "$LOG_FILE")"
printf '%s Watcher started\n' "$(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"

while :; do
  /bin/sh "$BASE_DIR/bin/start.sh" >/dev/null 2>&1 || true
  sleep 30
done
