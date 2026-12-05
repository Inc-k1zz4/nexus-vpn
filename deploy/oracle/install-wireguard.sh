#!/usr/bin/env bash
set -euo pipefail
if [[ "$EUID" -ne 0 ]]; then echo "Run with sudo." >&2; exit 1; fi
if ! grep -qi ubuntu /etc/os-release; then echo "Ubuntu only." >&2; exit 1; fi
WAN_IF="$(ip -4 route show default | awk '{print $5; exit}')"
if [[ -z "$WAN_IF" ]]; then echo "Cannot detect default network interface." >&2; exit 1; fi
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y wireguard iptables
install -d -m 700 /etc/wireguard
if [[ ! -s /etc/wireguard/server_private.key ]]; then
  umask 077
  wg genkey | tee /etc/wireguard/server_private.key | wg pubkey > /etc/wireguard/server_public.key
fi
chmod 600 /etc/wireguard/server_private.key /etc/wireguard/server_public.key
SERVER_PRIVATE_KEY="$(cat /etc/wireguard/server_private.key)"
cat > /etc/sysctl.d/99-nexus-wireguard.conf <<'SYSCTL'
net.ipv4.ip_forward=1
SYSCTL
sysctl --system >/dev/null
if [[ ! -f /etc/wireguard/wg0.conf ]]; then
cat > /etc/wireguard/wg0.conf <<EOF
[Interface]
Address = 10.77.0.1/24
ListenPort = 51820
PrivateKey = $SERVER_PRIVATE_KEY
SaveConfig = false
PostUp = iptables -I FORWARD 1 -i %i -j ACCEPT; iptables -I FORWARD 1 -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT; iptables -t nat -I POSTROUTING 1 -s 10.77.0.0/24 -o $WAN_IF -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT; iptables -t nat -D POSTROUTING -s 10.77.0.0/24 -o $WAN_IF -j MASQUERADE
EOF
chmod 600 /etc/wireguard/wg0.conf
fi
systemctl enable --now wg-quick@wg0
echo "NEXUS WireGuard gateway installed."
echo "Server public key:"
cat /etc/wireguard/server_public.key
echo "Allow inbound UDP 51820 in the Oracle Cloud network rules."
