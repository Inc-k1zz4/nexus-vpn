package com.nexusvpn.client

import android.net.VpnService
import android.content.Intent
import android.os.ParcelFileDescriptor

/**
 * Platform VPN service shell.
 *
 * Production implementation must obtain a short-lived WireGuard profile from the
 * authenticated control plane, validate it, and hand it to a maintained WireGuard
 * userspace implementation. Do not implement cryptography or tunnel framing here.
 */
class NexusVpnService : VpnService() {
    private var tunnel: ParcelFileDescriptor? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Intentionally fail closed: this scaffold does not claim to establish a VPN.
        stopSelf(startId)
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        tunnel?.close()
        tunnel = null
        super.onDestroy()
    }
}