package io.github.oviron.flint.common

import kotlinx.coroutines.delay
import java.net.DatagramSocket
import java.net.Inet6Address
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket

/**
 * Whether «Только порт» may listen on its local port, for a start that runs
 * without the app's own check (the tile with the app closed). The core
 * reports a port it could not take only in its log, and runs on all the same.
 */
object LocalPort {
    private val loopback = InetAddress.getByName("127.0.0.1")
    private val anyV4 = InetAddress.getByName("0.0.0.0")
    private val anyV6 = InetAddress.getByName("::")

    /**
     * Where the core binds its mixed port: 127.0.0.1 alone, or with the LAN ([lan]) the
     * wildcard of both stacks (mihomo's ":port", dual-stack where the system has IPv6).
     * TCP and UDP (SOCKS UDP) on each.
     */
    fun coreBindAddresses(lan: Boolean): List<InetAddress> =
        if (lan) listOf(anyV4, anyV6) else listOf(loopback)

    /** Free where the core binds it ([coreBindAddresses]), for TCP and UDP both. */
    fun free(port: Int, lan: Boolean): Boolean = coreBindAddresses(lan).all { address ->
        val bound = runCatching {
            ServerSocket().use {
                // As the core binds: a port left in TIME_WAIT is free, one listened on is not.
                it.reuseAddress = true
                it.bind(InetSocketAddress(address, port))
            }
            DatagramSocket(null).use {
                // Not shared: a port another program holds for UDP is taken.
                it.reuseAddress = false
                it.bind(InetSocketAddress(address, port))
            }
        }
        // A system without IPv6: the core binds IPv4 alone.
        bound.isSuccess || (address is Inet6Address && noIPv6(bound.exceptionOrNull()))
    }

    // The system has no IPv6 (EAFNOSUPPORT, EADDRNOTAVAIL); anything else on it is a port taken.
    private fun noIPv6(error: Throwable?): Boolean {
        val text = error?.message.orEmpty()
        return listOf("EAFNOSUPPORT", "EADDRNOTAVAIL", "not supported", "Cannot assign requested address")
            .any { text.contains(it, ignoreCase = true) }
    }

    /**
     * Free now, or within a few tries ([tries], [waitMillis]) for a program that
     * lets go of it a moment later. Our own core's port is told apart by the claim
     * (CorePortClaim), not here.
     */
    suspend fun usable(
        port: Int,
        lan: Boolean,
        tries: Int = 4,
        waitMillis: Long = 400,
        free: (Int, Boolean) -> Boolean = ::free,
    ): Boolean {
        repeat(tries) { i ->
            if (i > 0) delay(waitMillis)
            if (free(port, lan)) return true
        }
        return false
    }
}
