package io.github.oviron.flint.common

/**
 * The local ports our core holds, and the process it runs in (:remote). The core
 * opens its port with every config it takes and keeps it while that process lives,
 * the service on or off; a port change while its listeners are down is taken for
 * the next start, the old port held meanwhile, so there can be two. The claim lasts
 * until the process dies or a call moves the core to another port. Written only
 * around the calls that open the port (the app's, or the tile's without it), read
 * by both.
 */
data class CorePortClaim(val pid: Int, val ports: Set<Int>)

/** The ports the core of process [remotePid] holds by [claim]; none for another process. */
fun ownedPorts(claim: CorePortClaim?, remotePid: Int?): Set<Int> =
    claim?.takeIf { remotePid != null && it.pid == remotePid }?.ports.orEmpty()

/** What the claim says once a call that moves the core to [port] went through ([taken]: not ours). */
fun portsAfter(port: Int, taken: Boolean): Set<Int> =
    if (port > 0 && !taken) setOf(port) else emptySet()

/**
 * Whether the core may open [port]: ours already ([owned]), or free now. Only a port
 * found free becomes ours once the core has it.
 */
suspend fun mayListen(
    port: Int,
    lan: Boolean,
    owned: Set<Int>,
    free: suspend (Int, Boolean) -> Boolean = { p, l -> LocalPort.usable(p, l) },
): Boolean = port in owned || free(port, lan)
