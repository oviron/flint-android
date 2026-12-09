package io.github.oviron.flint.common

import kotlinx.coroutines.delay
import java.net.Inet6Address
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.StandardProtocolFamily
import java.net.StandardSocketOptions
import java.nio.channels.DatagramChannel

/**
 * Whether «Только порт» may listen on its local port, for a start that runs
 * without the app's own check (the tile with the app closed). The core
 * reports a port it could not take only in its log, and runs on all the same.
 */
object LocalPort {
    private val loopback = InetAddress.getByName("127.0.0.1")
    private val anyV4 = InetAddress.getByName("0.0.0.0")
    private val anyV6 = InetAddress.getByName("::")

    private val ipLiteral = Regex("^[0-9.]+$|:")

    /**
     * Where the core binds its mixed port, as mihomo's genAddr has it: without the LAN
     * ([lan]) 127.0.0.1 alone; with it, a [bindAddress] of `*` is the wildcard of both
     * stacks (":port", dual-stack where the system has IPv6), and any other address is
     * that address alone. A name, not an address, is tried as the wildcard (no lookup).
     * TCP and UDP (SOCKS UDP) on each.
     */
    fun coreBindAddresses(lan: Boolean, bindAddress: String = "*"): List<InetAddress> {
        if (!lan) return listOf(loopback)
        val explicit = bindAddress.takeIf { it != "*" && ipLiteral.containsMatchIn(it) }
            ?.let { runCatching { InetAddress.getByName(it) }.getOrNull() }
        return explicit?.let(::listOf) ?: listOf(anyV4, anyV6)
    }

    /** Free where the core binds it ([coreBindAddresses]), for TCP and UDP both. */
    fun free(port: Int, lan: Boolean, bindAddress: String = "*"): Boolean =
        coreBindAddresses(lan, bindAddress).all { address ->
        val bound = runCatching {
            ServerSocket().use {
                // As the core binds: a port left in TIME_WAIT is free, one listened on is not.
                it.reuseAddress = true
                it.bind(InetSocketAddress(address, port))
            }
            // A socket of the address's own family: a dual-stack one would take an
            // IPv4 wildcard for both stacks. Not shared: a port another program holds
            // for UDP is taken.
            val family = if (address is Inet6Address) StandardProtocolFamily.INET6 else StandardProtocolFamily.INET
            DatagramChannel.open(family).use {
                it.setOption(StandardSocketOptions.SO_REUSEADDR, false)
                it.bind(InetSocketAddress(address, port))
            }
        }
        // A system without IPv6: the core binds IPv4 alone.
        bound.isSuccess || (address is Inet6Address && noIPv6(bound.exceptionOrNull()))
    }

    // The system has no IPv6 (EAFNOSUPPORT, EADDRNOTAVAIL, no IPv6 channel); anything else
    // on it is a port taken.
    private fun noIPv6(error: Throwable?): Boolean {
        val text = error?.message.orEmpty()
        return listOf(
            "EAFNOSUPPORT",
            "EADDRNOTAVAIL",
            "not supported",
            "not available",
            "Cannot assign requested address",
        )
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
        bindAddress: String = "*",
        free: (Int, Boolean) -> Boolean = { p, l -> free(p, l, bindAddress) },
    ): Boolean {
        repeat(tries) { i ->
            if (i > 0) delay(waitMillis)
            if (free(port, lan)) return true
        }
        return false
    }
}
