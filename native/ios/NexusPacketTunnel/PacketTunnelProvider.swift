import NetworkExtension

/// iOS Packet Tunnel extension scaffold.
/// Production implementation should integrate the maintained WireGuard Apple
/// implementation and receive a short-lived, device-specific tunnel configuration.
final class PacketTunnelProvider: NEPacketTunnelProvider {
    override func startTunnel(options: [String : NSObject]?,
                              completionHandler: @escaping (Error?) -> Void) {
        // Fail closed until the signed configuration and WireGuard adapter exist.
        let error = NSError(
            domain: "com.nexusvpn.tunnel",
            code: 1001,
            userInfo: [NSLocalizedDescriptionKey:
                "VPN gateway integration is not configured."]
        )
        completionHandler(error)
    }

    override func stopTunnel(with reason: NEProviderStopReason,
                             completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}