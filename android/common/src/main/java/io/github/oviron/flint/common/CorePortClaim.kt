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
 * What the claim says once the core was handed a config whose port is [port]
 * ([taken]: not ours): the core opens it with the config, the service on or off.
 * [took] is the core's answer: refused, it runs its default config, which opens
 * none; no answer leaves the claim as it is (null).
 */
fun portsAfterConfig(port: Int, taken: Boolean, took: Boolean?): Set<Int>? = when (took) {
    null -> null
    true -> portsAfter(port, taken)
    false -> emptySet()
}

private val topLevelPort = Regex("^mixed-port:\\s*(\\d+)\\s*$", RegexOption.MULTILINE)
private val topLevelLan = Regex("^allow-lan:\\s*true\\s*$", RegexOption.MULTILINE)
private val topLevelBind = Regex("^bind-address:\\s*['\"]?([^'\"\\s#]+)['\"]?\\s*(#.*)?$", RegexOption.MULTILINE)

/** The port a config the core loads opens ([yaml] as the app writes it); 0 for none. */
fun mixedPortOf(yaml: String): Int =
    topLevelPort.find(yaml)?.groupValues?.get(1)?.toIntOrNull() ?: 0

/** Whether a config the core loads lets the LAN use its port. */
fun allowLanOf(yaml: String): Boolean = topLevelLan.containsMatchIn(yaml)

/** The address a config the core loads binds its port on with the LAN; `*` unless set. */
fun bindAddressOf(yaml: String): String =
    topLevelBind.find(yaml)?.groupValues?.get(1)?.takeIf { it.isNotBlank() } ?: "*"

/**
 * Whether the core may open [port]: ours already ([owned]), or free now ([free], by
 * default a probe on [bindAddress]). Only a port found free becomes ours once the core
 * has it. The probe is no default lambda: Kotlin 2.3's compiler fails on a suspend
 * default that reads another parameter.
 */
suspend fun mayListen(
    port: Int,
    lan: Boolean,
    owned: Set<Int>,
    bindAddress: String = "*",
    free: (suspend (Int, Boolean) -> Boolean)? = null,
): Boolean = port in owned || (free?.invoke(port, lan) ?: LocalPort.usable(port, lan, bindAddress = bindAddress))

/**
 * Whether a start goes on once the core took its config: with the VPN always
 * ([verify] false, the port a side door), in «Port only» only if the core answers on
 * its port ([answers]).
 */
fun portStarts(verify: Boolean, answers: Boolean): Boolean = !verify || answers

/** Where the core opens its port by a config: the port, whether the LAN may use it, and its bind address. */
data class CorePortAt(val port: Int, val lan: Boolean, val bindAddress: String)

/**
 * Where the config the core loads ([yaml]) opens its port, so a start tries and checks
 * the port it will run, not a setting the file may not have yet. A file without a port
 * falls back to [fallbackPort].
 */
fun corePortAt(yaml: String, fallbackPort: Int): CorePortAt = CorePortAt(
    port = mixedPortOf(yaml).takeIf { it > 0 } ?: fallbackPort,
    lan = allowLanOf(yaml),
    bindAddress = bindAddressOf(yaml),
)

/**
 * The port a start without the app opens: [ours] when it was free or ours already,
 * [verify] for «Port only», whose start is the core answering on it.
 */
data class PortStart(val port: Int, val ours: Boolean, val at: CorePortAt, val verify: Boolean) {
    companion object {
        /** No port settings to go by: nothing to try or check. */
        val NONE = PortStart(0, false, CorePortAt(0, false, "*"), verify = false)
    }
}

/**
 * Whether a start goes on with the port at [at] ([free]: free or ours). «Port only»
 * is its port: one another program holds is no start (null). With the VPN ([vpn]) the
 * port is a side door: the start goes on, and the port is not taken as ours.
 */
fun portStartOf(at: CorePortAt, free: Boolean, vpn: Boolean): PortStart? =
    if (free || vpn) PortStart(at.port, free, at, verify = !vpn) else null
