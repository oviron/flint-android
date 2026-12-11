package io.github.oviron.flint.common

import kotlinx.coroutines.delay
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket

/**
 * Whether «Port only» may listen on its local port, for every start: the app
 * asks here (PortCalls), a start without it (the tile with the app closed)
 * directly. The core reports a port it could not take only in its log, and
 * runs on all the same.
 */
object LocalPort {
    private val loopback = InetAddress.getByName("127.0.0.1")
    private val anyV4 = InetAddress.getByName("0.0.0.0")
    private val anyV6 = InetAddress.getByName("::")

    private val ipLiteral = Regex("^[0-9.]+$|:")

    /**
     * Where the core binds its mixed port, as mihomo's genAddr has it: without the LAN
     * ([lan]) 127.0.0.1 alone; with it, a [bindAddress] of `*` or a wildcard (0.0.0.0,
     * ::, which Go listens on for both stacks where the system has IPv6) is the wildcard
     * of both stacks, and any other address is that address alone. A name, not an
     * address, is tried as the wildcard (no lookup). TCP and UDP (SOCKS UDP) on each.
     */
    fun coreBindAddresses(lan: Boolean, bindAddress: String = "*"): List<InetAddress> {
        if (!lan) return listOf(loopback)
        val explicit = bindAddress.takeIf { it != "*" && ipLiteral.containsMatchIn(it) }
            ?.let { runCatching { InetAddress.getByName(it) }.getOrNull() }
            ?.takeUnless { it.isAnyLocalAddress }
        return explicit?.let(::listOf) ?: listOf(anyV4, anyV6)
    }

    /**
     * Where a connection reaches the core's port from this device: 127.0.0.1 without
     * the LAN or on a wildcard (Go's dual-stack listener takes it), else the address it
     * binds alone.
     */
    fun coreLoopback(lan: Boolean, bindAddress: String = "*"): InetAddress =
        coreBindAddresses(lan, bindAddress).first().takeUnless { it.isAnyLocalAddress } ?: loopback

    /**
     * Free where the core serves this device ([coreLoopback]), for TCP: the one refusal
     * sure enough to make before a start, as a false one would keep «Port only» from
     * starting at all. A port taken for UDP, on IPv6 or on the LAN's addresses fails the
     * core's bind, which closes its TCP listener too: the start's check that the core
     * answers ([answers]) sees it.
     */
    fun free(port: Int, lan: Boolean, bindAddress: String = "*"): Boolean = runCatching {
        ServerSocket().use {
            // As the core binds: a port left in TIME_WAIT is free, one listened on is not.
            it.reuseAddress = true
            it.bind(InetSocketAddress(coreLoopback(lan, bindAddress), port))
        }
    }.isSuccess

    /** Whether the core answers on [port]: a TCP connection to [coreLoopback] within [timeoutMs]. */
    fun answers(port: Int, lan: Boolean, bindAddress: String = "*", timeoutMs: Int = 1000): Boolean =
        runCatching {
            Socket().use { it.connect(InetSocketAddress(coreLoopback(lan, bindAddress), port), timeoutMs) }
        }.isSuccess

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
