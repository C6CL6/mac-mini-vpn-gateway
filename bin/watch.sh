#!/bin/sh
set -u

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "$BASE_DIR/config.env"

mkdir -p "$(dirname "$LOG_FILE")"
printf '%s Watcher started\n' "$(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"

ROUTED_CLIENTS_CACHE=${ROUTED_CLIENTS_CACHE:-"$BASE_DIR/routed_clients.state"}

write_routed_clients_cache() {
  tmp="$ROUTED_CLIENTS_CACHE.tmp.$$"
  if pfctl -a "$PF_ANCHOR" -s state > "$tmp" 2>/dev/null; then
    chmod 644 "$tmp" 2>/dev/null || true
    mv "$tmp" "$ROUTED_CLIENTS_CACHE"
  else
    rm -f "$tmp"
  fi
}

while :; do
  /bin/sh "$BASE_DIR/bin/start.sh" >/dev/null 2>&1 || true
  i=0
  while [ "$i" -lt 30 ]; do
    write_routed_clients_cache
    sleep 3
    i=$((i + 3))
  done
done
