package io.github.oviron.flint.plugins

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import androidx.core.content.getSystemService
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.UnderlyingNetworks

// Tells [onChange] the identity of the networks under the VPN whenever it
// changes: by their handles, which connectivity_plus's transport list does
// not tell apart.
class UnderlyingNetworkWatcher(context: Context, private val onChange: (String) -> Unit) {
    private val connectivity = context.getSystemService<ConnectivityManager>()
    private val networks = UnderlyingNetworks()

    private val request = NetworkRequest.Builder()
        .addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
        .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
        .build()

    private val callback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) {
            networks.available(network.networkHandle)?.let(onChange)
        }

        override fun onLost(network: Network) {
            networks.lost(network.networkHandle)?.let(onChange)
        }
    }

    // The identity now: what was told before anyone listened.
    fun current(): String = networks.current()

    fun start() {
        runCatching { connectivity?.registerNetworkCallback(request, callback) }
            .onFailure { GlobalState.log("Underlying network watch failed: $it") }
    }

    fun stop() {
        runCatching { connectivity?.unregisterNetworkCallback(callback) }
    }
}
