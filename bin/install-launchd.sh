#!/bin/sh
set -eu

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
RUNTIME_DIR="/Library/Application Support/Mac Mini VPN Gateway/runtime"
PLIST_SRC="$RUNTIME_DIR/com.a-tube.vpn-gateway.plist"
PLIST_DST="/Library/LaunchDaemons/com.a-tube.vpn-gateway.plist"
LABEL="com.a-tube.vpn-gateway"

if [ "$(id -u)" -ne 0 ]; then
  echo "Please run as root: sudo $0" >&2
  exit 1
fi

mkdir -p "$RUNTIME_DIR/bin" "$RUNTIME_DIR/pf" "$RUNTIME_DIR/logs"

for script in start.sh stop.sh status.sh watch.sh install-launchd.sh uninstall-launchd.sh; do
  cp "$BASE_DIR/bin/$script" "$RUNTIME_DIR/bin/$script"
  chmod 755 "$RUNTIME_DIR/bin/$script"
done

cp "$BASE_DIR/com.a-tube.vpn-gateway.plist" "$RUNTIME_DIR/com.a-tube.vpn-gateway.plist"
cp "$BASE_DIR/config.env.example" "$RUNTIME_DIR/config.env.example"
[ -f "$RUNTIME_DIR/config.env" ] || cp "$BASE_DIR/config.env.example" "$RUNTIME_DIR/config.env"
[ -f "$RUNTIME_DIR/blocked_clients.txt" ] || : > "$RUNTIME_DIR/blocked_clients.txt"
[ -f "$BASE_DIR/README.md" ] && cp "$BASE_DIR/README.md" "$RUNTIME_DIR/README.md"

chown -R root:wheel "$RUNTIME_DIR"
chmod 755 "$RUNTIME_DIR" "$RUNTIME_DIR/bin" "$RUNTIME_DIR/pf" "$RUNTIME_DIR/logs"
chmod 644 "$RUNTIME_DIR/config.env.example" "$RUNTIME_DIR/config.env" "$RUNTIME_DIR/blocked_clients.txt" "$RUNTIME_DIR/com.a-tube.vpn-gateway.plist"

cp "$PLIST_SRC" "$PLIST_DST"
chown root:wheel "$PLIST_DST"
chmod 644 "$PLIST_DST"
launchctl bootout system "$PLIST_DST" >/dev/null 2>&1 || true
launchctl bootstrap system "$PLIST_DST"
launchctl enable "system/$LABEL"
launchctl kickstart -k "system/$LABEL"
echo "Installed and started $LABEL"
