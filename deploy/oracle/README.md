# NEXUS VPN — Oracle Cloud private gateway

This is a private WireGuard gateway for two personal users, not a public VPN service.

## Cost guardrails
- Use Oracle Cloud resources explicitly marked **Always Free Eligible** only.
- Do not upgrade to Pay As You Go or create paid resources.
- Oracle requires a payment card for identity verification and may place a temporary authorisation hold.
- Oracle may reclaim idle Always Free compute instances; free capacity is not guaranteed.

Official details: https://www.oracle.com/uk/cloud/free/

## 1. Create the VM
In Oracle Cloud Console:
1. Choose London (UK South) as the home region if offered during signup. The home region cannot later be changed.
2. Create an Ubuntu 24.04 ARM64 instance marked **Always Free Eligible**.
3. Choose VM.Standard.A1.Flex and allocate 1 OCPU and 6 GB RAM.
4. Use a 50 GB boot volume, within the Always Free storage allowance.
5. Use a public subnet and assign a public IPv4 address.
6. Add your SSH public key. Keep the matching private key private.
7. Do not enable paid options or choose a non-free shape.

## 2. Network rules
Add an inbound rule for UDP port 51820 from 0.0.0.0/0.
For SSH, allow TCP port 22 only from your current public IP address with a /32 suffix. Do not expose other inbound ports.

## 3. Install
SSH into Ubuntu and run:

```bash
curl -fsSL https://raw.githubusercontent.com/Inc-k1zz4/nexus-vpn/main/deploy/oracle/install-wireguard.sh -o install-wireguard.sh
sudo bash install-wireguard.sh
```

Record the server public key printed at the end. Never share the server private key.

## 4. Add each phone
Install the official WireGuard app on each phone. Create a tunnel on the phone so its key pair is generated locally. Copy only the phone's public key to the server, then run:

```bash
sudo bash add-peer.sh YOUR_NAME PHONE_PUBLIC_KEY
```

The helper assigns a unique tunnel address. Never send anyone the phone's private key.

## 5. Phone profile
Create a tunnel in the WireGuard app using these values:

```ini
[Interface]
PrivateKey = <private key generated on this phone>
Address = <assigned address>/32
DNS = 1.1.1.1
MTU = 1380

[Peer]
PublicKey = <server public key>
Endpoint = <VM public IPv4 address>:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
```

Use the assigned address printed by the helper, such as 10.77.0.2. The initial gateway is IPv4-only; IPv6 is directed into the tunnel to avoid a normal IPv6 bypass, but IPv6 connectivity may therefore be unavailable while connected.

## Verification and limitations
Test the public IPv4 address, DNS, IPv6 behaviour, Wi-Fi/mobile handover and reconnect after restart before relying on it. Keep SSH restricted and patch Ubuntu.

The NEXUS website Connect button is still a preview and is not connected to this server. Native iOS/Android code is scaffolding, not a released VPN client. Oracle free capacity and uptime are not guaranteed, and idle free instances may be reclaimed.
