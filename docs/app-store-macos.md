# App Store macOS Branch

This branch starts from the stable command-line gateway runtime and is reserved
for a future macOS app version.

## Goal

Build a native macOS control app for Mac Mini VPN Gateway while keeping the
stable shell runtime as the baseline implementation.

## Initial Product Direction

- SwiftUI desktop app for status, start, stop, diagnostics, and client controls.
- Keep privileged networking changes in a small helper or installer path rather
  than inside ordinary UI code.
- Preserve the existing `pf`, launchd, and runtime script behavior until the app
  has equivalent tested controls.
- Make current state visible: VPN interface, LAN IP, IPv4 forwarding, pf anchor,
  routed clients cache, and recent logs.

## App Store Notes

- App Store distribution may be constrained by privileged operations such as
  installing LaunchDaemons, changing `pf`, and enabling IP forwarding.
- A direct App Store build may need a helper workflow, reduced feature scope, or
  a separately distributed privileged installer.
- Before committing to App Store submission, validate sandboxing, entitlements,
  helper installation, and review-policy feasibility.

## Branch Rule

`main` remains the stable script/runtime version. This branch may add macOS app
scaffolding, packaging notes, and UI code without destabilizing the CLI gateway.
