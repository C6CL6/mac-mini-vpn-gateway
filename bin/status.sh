#!/bin/sh
set -u

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "$BASE_DIR/config.env"

echo "== Config =="
echo "LAN interface: $LAN_IF"
echo "LAN IP:        $LAN_IP"
echo "LAN CIDR:      $LAN_CIDR"
echo "PF anchor:     $PF_ANCHOR"
echo

echo "== LAN interface =="
ifconfig "$LAN_IF" | awk '/flags=|inet /{print}'
echo

echo "== VPN route for $TEST_IP =="
route -n get "$TEST_IP" 2>/dev/null | awk '/destination:|gateway:|interface:|mtu:/{print}' || true
echo

echo "== IPv4 forwarding =="
sysctl net.inet.ip.forwarding 2>/dev/null || echo "Need sudo/root to read forwarding state"
echo

echo "== pf NAT anchor =="
pfctl -a "$PF_ANCHOR" -s all 2>/dev/null || echo "Need sudo/root to inspect pf rules"
echo

echo "== Recent log =="
tail -n 20 "$LOG_FILE" 2>/dev/null || echo "No log yet"
