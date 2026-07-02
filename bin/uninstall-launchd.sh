#!/bin/sh
set -eu

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
PLIST_DST="/Library/LaunchDaemons/com.a-tube.anycast-gateway.plist"

if [ "$(id -u)" -ne 0 ]; then
  echo "Please run as root: sudo $0" >&2
  exit 1
fi

launchctl bootout system "$PLIST_DST" >/dev/null 2>&1 || true
/bin/sh "$BASE_DIR/bin/stop.sh" || true
rm -f "$PLIST_DST"
echo "Uninstalled Anycast gateway LaunchDaemon"
