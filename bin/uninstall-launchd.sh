#!/bin/sh
set -eu

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
RUNTIME_DIR="/Library/Application Support/Mac Mini VPN Gateway/runtime"
PLIST_DST="/Library/LaunchDaemons/com.a-tube.vpn-gateway.plist"

if [ "$(id -u)" -ne 0 ]; then
  echo "Please run as root: sudo $0" >&2
  exit 1
fi

launchctl bootout system "$PLIST_DST" >/dev/null 2>&1 || true
if [ -x "$RUNTIME_DIR/bin/stop.sh" ]; then
  /bin/sh "$RUNTIME_DIR/bin/stop.sh" || true
else
  /bin/sh "$BASE_DIR/bin/stop.sh" || true
fi
rm -f "$PLIST_DST"
echo "Uninstalled VPN gateway LaunchDaemon"
