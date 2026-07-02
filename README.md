# Mac Mini Anycast Gateway

Use a Mac mini as a manual LAN gateway so selected home devices can share the Mac's Anycast VPN connection.

This project was built for a macOS home network where:

- The Mac mini is wired to the LAN.
- Selected clients set their router/gateway to the Mac mini LAN IP.
- The Mac routes IPv4 traffic through the active Anycast `utun` VPN interface.
- `pf` performs NAT and TCP MSS clamping for video stability over the VPN tunnel.

## What It Does

- Enables IPv4 forwarding on macOS.
- Detects the active VPN interface by checking the route to `TEST_IP`.
- Requires that the VPN route uses a `utun*` interface.
- Loads a scoped `pf` anchor with:
  - TCP MSS clamping, default `1340`.
  - NAT from the home LAN CIDR to the active VPN interface.
- Provides start, stop, status, launchd install, and launchd uninstall scripts.

## Default Topology

```text
Apple TV / phone / laptop
  gateway: 192.168.2.66
        |
Home LAN 192.168.2.0/24
        |
Mac mini en0 192.168.2.66
        |
Anycast VPN utun*
        |
Internet
```

## Install

Clone or copy this project to:

```bash
/Volumes/长城/codex练习/mac-mini-anycast-gateway
```

Create the local config:

```bash
cp config.env.example config.env
```

Edit `config.env` if your LAN interface, gateway IP, or LAN CIDR differs.

Start once:

```bash
sudo /bin/sh "/Volumes/长城/codex练习/mac-mini-anycast-gateway/bin/start.sh"
```

Install automatic startup:

```bash
sudo /bin/sh "/Volumes/长城/codex练习/mac-mini-anycast-gateway/bin/install-launchd.sh"
```

Check status:

```bash
sudo /bin/sh "/Volumes/长城/codex练习/mac-mini-anycast-gateway/bin/status.sh"
```

## Client Settings

On Apple TV, phone, or laptop, configure the network manually:

| Field | Value |
| --- | --- |
| IP address | Keep the existing `192.168.2.x` client IP |
| Subnet mask | `255.255.255.0` |
| Router / gateway | `192.168.2.66` |
| DNS | `8.8.8.8` or `1.1.1.1` |

For best stability, disable IPv6 on the home router if clients can otherwise bypass the Mac's IPv4 gateway.

## Stop and Uninstall

Stop the gateway for the current boot:

```bash
sudo /bin/sh "/Volumes/长城/codex练习/mac-mini-anycast-gateway/bin/stop.sh"
```

Remove the launchd service and stop the gateway:

```bash
sudo /bin/sh "/Volumes/长城/codex练习/mac-mini-anycast-gateway/bin/uninstall-launchd.sh"
```

## Notes

- This is intended only for trusted home devices.
- The Mac's Anycast VPN must be connected before clients use the Mac as gateway.
- Keep the Mac mini on wired Ethernet for gateway use.
- Avoid running wired and Wi-Fi interfaces on the same LAN as active gateway paths if routing behavior becomes unstable.
- Runtime files under `logs/`, generated `pf/*.rules`, and local `config.env` are intentionally ignored.
