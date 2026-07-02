#!/bin/sh
set -eu

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
PLIST_SRC="$BASE_DIR/com.a-tube.anycast-gateway.plist"
PLIST_DST="/Library/LaunchDaemons/com.a-tube.anycast-gateway.plist"
LABEL="com.a-tube.anycast-gateway"

if [ "$(id -u)" -ne 0 ]; then
  echo "Please run as root: sudo $0" >&2
  exit 1
fi

cp "$PLIST_SRC" "$PLIST_DST"
chown root:wheel "$PLIST_DST"
chmod 644 "$PLIST_DST"
launchctl bootout system "$PLIST_DST" >/dev/null 2>&1 || true
launchctl bootstrap system "$PLIST_DST"
launchctl enable "system/$LABEL"
launchctl kickstart -k "system/$LABEL"
echo "Installed and started $LABEL"
