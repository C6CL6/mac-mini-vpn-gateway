#!/bin/sh
set -eu

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "$BASE_DIR/config.env"

log() {
  printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

if [ "$(id -u)" -ne 0 ]; then
  echo "Please run as root: sudo $0" >&2
  exit 1
fi

mkdir -p "$(dirname "$LOG_FILE")"

{
  log "Stopping Anycast VPN gateway"
  pfctl -a "$PF_ANCHOR" -F all >/dev/null 2>&1 || true

  if [ -f "$STATE_FILE" ]; then
    PREVIOUS_FORWARDING=$(awk -F= '/^previous_forwarding=/{print $2; exit}' "$STATE_FILE")
    if [ "$PREVIOUS_FORWARDING" = "0" ]; then
      sysctl -w net.inet.ip.forwarding=0 >/dev/null || true
      log "IPv4 forwarding restored to 0"
    else
      log "IPv4 forwarding left enabled because it was enabled before gateway start"
    fi
    rm -f "$STATE_FILE"
  else
    log "State file not found; pf anchor flushed, forwarding unchanged"
  fi

  log "Gateway stopped"
} >> "$LOG_FILE" 2>&1
