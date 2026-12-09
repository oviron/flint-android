package io.github.oviron.flint.common

import kotlinx.coroutines.delay
import java.net.DatagramSocket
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
    private val any = InetAddress.getByName("0.0.0.0")

    /**
     * Free on the loopback and, when the LAN may use it ([lan]), on every address too;
     * for TCP and UDP both, as the core's mixed port takes SOCKS UDP on it too.
     */
    fun free(port: Int, lan: Boolean): Boolean = listOfNotNull(loopback, any.takeIf { lan }).all { address ->
        runCatching {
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
        }.isSuccess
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
