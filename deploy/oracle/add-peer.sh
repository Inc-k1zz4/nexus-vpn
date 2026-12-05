#!/usr/bin/env bash
set -euo pipefail
if [[ "$EUID" -ne 0 ]]; then echo "Run with sudo." >&2; exit 1; fi
NAME="${1:-}"
PUBLIC_KEY="${2:-}"
CONFIG="/etc/wireguard/wg0.conf"
if [[ -z "$NAME" || -z "$PUBLIC_KEY" ]]; then
  echo "Usage: sudo bash add-peer.sh <name> <phone-public-key>" >&2
  exit 1
fi
if [[ ! "$NAME" =~ ^[A-Za-z0-9_-]{1,24}$ ]]; then echo "Invalid name." >&2; exit 1; fi
if [[ ! "$PUBLIC_KEY" =~ ^[A-Za-z0-9+/]{43}=$ ]]; then echo "Invalid WireGuard public key format." >&2; exit 1; fi
if [[ ! -f "$CONFIG" ]]; then echo "Install WireGuard first." >&2; exit 1; fi
if grep -Fq "PublicKey = $PUBLIC_KEY" "$CONFIG"; then echo "Peer already exists." >&2; exit 1; fi
USED="$(grep -E 'AllowedIPs = 10\.77\.0\.[0-9]+/32' "$CONFIG" | sed -E 's/.*10\.77\.0\.([0-9]+)\/32/\1/' || true)"
CLIENT_OCTET=""
for candidate in $(seq 2 254); do
  if ! grep -qx "$candidate" <<< "$USED"; then CLIENT_OCTET="$candidate"; break; fi
done
if [[ -z "$CLIENT_OCTET" ]]; then echo "No free peer IP addresses." >&2; exit 1; fi
CLIENT_IP="10.77.0.$CLIENT_OCTET"
cat >> "$CONFIG" <<EOF

# $NAME
[Peer]
PublicKey = $PUBLIC_KEY
AllowedIPs = $CLIENT_IP/32
EOF
chmod 600 "$CONFIG"
wg set wg0 peer "$PUBLIC_KEY" allowed-ips "$CLIENT_IP/32"
echo "Registered $NAME as $CLIENT_IP."
echo "Only the public key was added. The phone private key stays on the phone."
