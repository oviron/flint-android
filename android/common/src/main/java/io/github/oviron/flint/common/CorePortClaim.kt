package io.github.oviron.flint.common

/**
 * The local port our core holds, and the process it runs in (:remote). The core
 * opens its port when it takes a config and keeps it while that process lives,
 * the service on or off, so the claim lasts until the process dies or the core
 * takes a config with another port. Written by whoever started it after the port
 * was found free (the app, or the tile without it), read by both.
 */
data class CorePortClaim(val pid: Int, val port: Int)

/** The port the core of process [remotePid] holds by [claim]; null for another process or none. */
fun ownedPort(claim: CorePortClaim?, remotePid: Int?): Int? =
    claim?.takeIf { remotePid != null && it.pid == remotePid }?.port

/**
 * Whether the core may open [port]: ours already ([owned]), or free now. Only a port
 * found free becomes ours once the core has it.
 */
suspend fun mayListen(
    port: Int,
    lan: Boolean,
    owned: Int?,
    free: suspend (Int, Boolean) -> Boolean = { p, l -> LocalPort.usable(p, l) },
): Boolean = owned == port || free(port, lan)
