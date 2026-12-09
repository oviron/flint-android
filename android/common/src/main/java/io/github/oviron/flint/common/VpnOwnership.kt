package io.github.oviron.flint.common

import android.os.Build

// Whether a VPN network is this app's. NetworkCapabilities.ownerUid exists from
// Android 11; read on Android 10 it throws NoSuchMethodError and takes :remote down.
// There one VPN runs at a time and the caller asks only while its own VPN service
// is alive, so a VPN network is ours.
fun isOwnVpnNetwork(sdk: Int, isVpn: Boolean, ownerUid: () -> Int, uid: Int): Boolean =
    isVpn && (sdk < Build.VERSION_CODES.R || ownerUid() == uid)
