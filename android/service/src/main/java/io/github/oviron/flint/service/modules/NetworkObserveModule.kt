package io.github.oviron.flint.service.modules

import android.app.Service
import io.github.oviron.flint.common.modules.Module
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkCapabilities.TRANSPORT_SATELLITE
import android.net.NetworkCapabilities.TRANSPORT_USB
import android.net.NetworkRequest
import android.os.Build
import androidx.core.content.getSystemService
import io.github.oviron.flint.service.CoreRegistry
import java.net.Inet4Address
import java.net.Inet6Address
import java.net.InetAddress
import java.util.concurrent.ConcurrentHashMap

// What a network callback told of one network. Replaced whole on each change
// (ConcurrentHashMap.computeIfPresent), so a reader never sees half of one.
internal data class NetworkInfo(
    val losingUntilMs: Long = 0,
    val dnsList: List<InetAddress> = emptyList(),
) {
    // A network that is losing its link ranks below the others until then.
    fun isAvailable(now: Long = System.currentTimeMillis()): Boolean = losingUntilMs < now
}

// Hands the core the DNS servers of the best network, only when they change.
// The core's DNS is one per process (Clash.updateDNS), so there is one
// publisher per process ([process]) and only the observer that began last
// speaks: one of a tunnel that ended, whose callback or uninstall comes late,
// is not heard. The callbacks come on the connectivity thread, the module's
// install and uninstall on the loader's: one lock keeps it all in step.
internal class DnsPublisher(private val update: (String) -> Unit) {
    private var current = 0L
    private var last = emptyList<String>()

    // A new observer; those before it fall silent.
    @Synchronized
    fun begin(): Long = ++current

    @Synchronized
    fun publish(observer: Long, dns: List<String>) {
        if (observer != current || dns == last) return
        last = dns
        update(dns.toSet().joinToString(","))
    }

    companion object {
        val process = DnsPublisher { CoreRegistry.current.updateDns(it) }
    }
}

class NetworkObserveModule(private val service: Service) : Module() {

    private val networkInfos = ConcurrentHashMap<Network, NetworkInfo>()
    private val connectivity by lazy {
        service.getSystemService<ConnectivityManager>()
    }
    private val dns = DnsPublisher.process

    @Volatile
    private var observer = 0L

    private val request = NetworkRequest.Builder().apply {
        addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
        addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
        addCapability(NetworkCapabilities.NET_CAPABILITY_FOREGROUND)
        addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_RESTRICTED)
    }.build()

    private val callback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) {
            networkInfos[network] = NetworkInfo()
            onUpdateNetwork()
            super.onAvailable(network)
        }

        override fun onLosing(network: Network, maxMsToLive: Int) {
            val until = System.currentTimeMillis() + maxMsToLive
            networkInfos.computeIfPresent(network) { _, info -> info.copy(losingUntilMs = until) }
            onUpdateNetwork()
            super.onLosing(network, maxMsToLive)
        }

        override fun onLost(network: Network) {
            networkInfos.remove(network)
            onUpdateNetwork()
            super.onLost(network)
        }

        override fun onLinkPropertiesChanged(network: Network, linkProperties: LinkProperties) {
            networkInfos.computeIfPresent(network) { _, info -> info.copy(dnsList = linkProperties.dnsServers) }
            onUpdateNetwork()
            super.onLinkPropertiesChanged(network, linkProperties)
        }
    }


    override fun onInstall() {
        observer = dns.begin()
        onUpdateNetwork()
        connectivity?.registerNetworkCallback(request, callback)
    }

    private fun networkToInt(entry: Map.Entry<Network, NetworkInfo>): Int {
        val capabilities = connectivity?.getNetworkCapabilities(entry.key)
        return when {
            capabilities == null -> 100
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_VPN) -> 90
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> 0
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> 1
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && capabilities.hasTransport(
                TRANSPORT_USB
            ) -> 2

            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_BLUETOOTH) -> 3
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> 4
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.VANILLA_ICE_CREAM && capabilities.hasTransport(
                TRANSPORT_SATELLITE
            ) -> 5

            else -> 20
        } + (if (entry.value.isAvailable()) 0 else 10)
    }

    private fun onUpdateNetwork() {
        val best = networkInfos.asSequence().minByOrNull { networkToInt(it) }?.value
        dns.publish(observer, best?.dnsList.orEmpty().map { it.asSocketAddressText(DNS_PORT) })
    }

    override fun onUninstall() {
        connectivity?.unregisterNetworkCallback(callback)
        networkInfos.clear()
        onUpdateNetwork()
    }
}

private const val DNS_PORT = 53

internal fun InetAddress.asSocketAddressText(port: Int): String {
    return when (this) {
        is Inet6Address -> "[${numericToTextFormat(this)}]:$port"

        is Inet4Address -> "${this.hostAddress}:$port"

        else -> throw IllegalArgumentException("Unsupported Inet type ${this.javaClass}")
    }
}

private fun numericToTextFormat(address: Inet6Address): String {
    val src = address.address
    val sb = StringBuilder(39)
    for (i in 0 until 8) {
        sb.append(
            Integer.toHexString(
                src[i shl 1].toInt() shl 8 and 0xff00 or (src[(i shl 1) + 1].toInt() and 0xff)
            )
        )
        if (i < 7) {
            sb.append(":")
        }
    }
    if (address.scopeId > 0) {
        sb.append("%")
        sb.append(address.scopeId)
    }
    return sb.toString()
}
