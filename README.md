# NEXUS VPN — first UI prototype

A mobile-first, installable PWA shell for the NEXUS VPN product.

## Run locally
Open `index.html` in a browser, or serve this directory with any static web server.

## Current scope
- Responsive mobile-first VPN dashboard
- Server country selector and fastest-server selection (demo latency values)
- Connection UI state and session timer
- Security settings placeholders
- PWA manifest and service worker

## Critical safety limitation
This is **not a functioning VPN**. The Connect button changes preview UI state only. It does not create an encrypted tunnel, change routing, provide DNS leak protection, or protect traffic. The interface deliberately says so.

## Next engineering phases
1. Provision and harden WireGuard gateway infrastructure (requires an always-on server; free tiers are generally unsuitable for a dependable public VPN).
2. Build a secure control-plane API for server discovery and short-lived peer provisioning. Never expose server private keys or long-lived client credentials.
3. Implement native iOS Packet Tunnel Provider using NetworkExtension and Android VpnService.
4. Add DNS routing, IPv6 handling, kill switch / always-on integration, reconnect logic, and leak tests.
5. Add authentication, abuse prevention, capacity monitoring, incident response, privacy policy and security review.
6. Package and test native builds. Store publication requires the relevant Apple/Google developer accounts.

## Deployment
This folder can be deployed as a static site on a free static host or GitHub Pages. A static deployment hosts only the interface; it does not provide VPN gateway infrastructure.

## Native client scaffolds
The `native/` directory contains fail-closed Android VpnService and iOS Packet Tunnel extension scaffolds. They intentionally do not report a successful connection until a real WireGuard adapter and provisioning service are integrated. See `docs/CONTROL_PLANE.md` and `docs/BUILD_STATUS.md`.
