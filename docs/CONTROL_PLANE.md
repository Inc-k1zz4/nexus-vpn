# NEXUS VPN control-plane contract (draft)

## Security model
- The API is a control plane only; user traffic must never transit the API.
- Authenticate users and devices; enforce rate limits and abuse controls.
- Issue short-lived, device-bound WireGuard peer configurations.
- Never return gateway private keys or another device's peer configuration.
- Store device public keys only; protect all signing/provisioning secrets.
- Revoke peers on logout, device removal, subscription expiry, or abuse response.
- Keep operational security logs minimal; do not log browsing, DNS queries, or payloads.
- A connection is "protected" only after the native tunnel reports connected and a
  server-side health check confirms the peer handshake.

## Proposed endpoints
- `GET /v1/servers` — healthy server catalogue, supported regions and capacity.
- `POST /v1/devices` — register device public key and platform.
- `POST /v1/devices/{id}/configuration` — return short-lived client configuration.
- `DELETE /v1/devices/{id}` — revoke device peer.
- `GET /v1/session` — account and entitlement state.

## Gateway requirements
Each gateway needs a unique WireGuard keypair, firewall policy, DNS resolver policy,
IPv4/IPv6 routing, peer limits, health monitoring, patching, abuse response and
capacity alerts. A production public VPN also needs a documented lawful-use policy,
incident response, support contact, privacy notice and independent security review.

## No fake protection
The current web preview and native scaffolds do not establish a VPN tunnel. Do not
show "protected", a green connected state, or claim DNS/kill-switch protection until
the native WireGuard integration and leak tests pass.