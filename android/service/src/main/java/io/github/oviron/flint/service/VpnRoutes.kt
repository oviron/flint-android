package io.github.oviron.flint.service

import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.service.models.CIDR
import io.github.oviron.flint.service.models.toCIDR
import java.net.Inet6Address

// The routes the person listed, each that does not parse logged and left out.
// A family (IPv4, IPv6) listed of which none parses is no start: its routes
// would fall back to all of it, sending all of that traffic through a
// tunnel meant for a few networks. A route counts in the family it parses
// to (::ffff:192.0.2.1 is IPv4); one that does not parse, by its text.
// IPv6 counts only with IPv6 on, as its routes are not used otherwise.
internal fun userRoutes(
    listed: List<String>,
    ipv6: Boolean,
    log: (String) -> Unit = GlobalState::log,
): List<CIDR> {
    val parsed = listed.map { route ->
        route to runCatching { route.toCIDR() }
            .onFailure { log("VPN route $route skipped: ${it.message}") }
            .getOrNull()
    }
    val routes = parsed.mapNotNull { it.second }
    fun isV6(entry: Pair<String, CIDR?>) =
        entry.second?.let { it.address is Inet6Address } ?: (':' in entry.first)
    val families = parsed.groupBy { isV6(it) }
    for ((v6, entries) in families) {
        if (v6 && !ipv6) continue
        check(entries.any { it.second != null }) {
            "None of the ${if (v6) "IPv6" else "IPv4"} VPN routes is valid"
        }
    }
    return routes
}

// The routes of one family, or all of it ([addAll]) when none was listed for
// it. One the system refuses is left out; a family of which it refuses all is
// no start, for the same reason as above.
internal fun addFamilyRoutes(
    routes: List<CIDR>,
    addAll: () -> Unit,
    add: (CIDR) -> Unit,
    log: (String) -> Unit = GlobalState::log,
) {
    if (routes.isEmpty()) {
        addAll()
        return
    }
    val added = routes.count { route ->
        runCatching { add(route) }
            .onFailure { log("VPN route ${route.address.hostAddress}/${route.prefixLength} skipped: $it") }
            .isSuccess
    }
    check(added > 0) { "None of the VPN routes is valid" }
}

// Configures IPv6 on VpnService.Builder only when [ipv6Enabled] is true and
// the system accepts the tunnel IPv6 address; otherwise IPv6 stays unconfigured
// so Android blocks AF_INET6 for TUN apps at the OS level.
internal fun configureIpv6Tun(
    ipv6Enabled: Boolean,
    routes: List<CIDR>,
    addAddress: () -> Unit,
    addRoutes: (List<CIDR>) -> Unit,
    onUnsupported: (Exception) -> Unit = {},
): Boolean {
    if (!ipv6Enabled) return false
    try {
        addAddress()
    } catch (e: Exception) {
        onUnsupported(e)
        return false
    }
    addRoutes(routes.filter { it.address is Inet6Address })
    return true
}
