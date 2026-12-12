package io.github.oviron.flint.service

import io.github.oviron.flint.service.models.CIDR
import io.github.oviron.flint.service.models.toCIDR
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import java.net.Inet4Address

class VpnRoutesTest {
    private val logged = mutableListOf<String>()

    private fun routes(vararg listed: String, ipv6: Boolean = true) =
        userRoutes(listed.toList(), ipv6) { logged += it }

    @Test
    fun `no listed routes means none of the person's own`() {
        assertEquals(emptyList<CIDR>(), routes())
    }

    @Test
    fun `a route that does not parse is logged and left out`() {
        assertEquals(listOf("10.0.0.0/8".toCIDR()), routes("10.0.0.0/8", "10.0.0.0/99"))
        assertEquals(1, logged.size)
    }

    // All of a family would go through a tunnel meant for a few of its networks.
    @Test
    fun `a family listed of which none parses is no start`() {
        assertThrows(IllegalStateException::class.java) { routes("10.0.0.0/99", "fd00::/64") }
        assertThrows(IllegalStateException::class.java) { routes("10.0.0.0/8", "fd00::/200") }
    }

    @Test
    fun `IPv6 routes count only with IPv6 on`() {
        assertEquals(listOf("10.0.0.0/8".toCIDR()), routes("10.0.0.0/8", "fd00::/200", ipv6 = false))
    }

    // It is the one valid IPv4 route here, so the family starts.
    @Test
    fun `a mapped IPv4 address counts as IPv4`() {
        val route = routes("::ffff:192.0.2.1/32", "10.0.0.0/99").single()
        assertTrue(route.address is Inet4Address)
    }

    @Test
    fun `a family with no routes takes all of it`() {
        val added = mutableListOf<String>()
        addFamilyRoutes(emptyList(), addAll = { added += "all" }, add = { added += it.toString() }) { logged += it }
        assertEquals(listOf("all"), added)
    }

    @Test
    fun `a route the system refuses is left out`() {
        val wanted = listOf("10.0.0.0/8".toCIDR(), "192.168.0.0/16".toCIDR())
        val added = mutableListOf<CIDR>()
        addFamilyRoutes(
            wanted,
            addAll = { error("not all of it") },
            add = { if (it == wanted[0]) throw IllegalArgumentException("refused") else added += it },
        ) { logged += it }
        assertEquals(listOf(wanted[1]), added)
        assertTrue(logged.single().contains("10.0.0.0/8"))
    }

    @Test
    fun `a family of which the system refuses all is no start`() {
        assertThrows(IllegalStateException::class.java) {
            addFamilyRoutes(
                listOf("10.0.0.0/8".toCIDR()),
                addAll = {},
                add = { throw IllegalArgumentException("refused") },
            ) { logged += it }
        }
    }

    @Test
    fun `IPv6 stays unconfigured when ipv6 is disabled so Android blocks AF_INET6`() {
        val events = mutableListOf<String>()
        val added = configureIpv6Tun(
            ipv6Enabled = false,
            routes = listOf("fd00::/64".toCIDR()),
            addAddress = { events += "addr" },
            addRoutes = { events += "routes:${it.size}" },
        )
        assertFalse(added)
        assertEquals(emptyList<String>(), events)
    }

    @Test
    fun `IPv6 routes are used when ipv6 is enabled`() {
        val events = mutableListOf<String>()
        val added = configureIpv6Tun(
            ipv6Enabled = true,
            routes = listOf("fd00::/64".toCIDR(), "10.0.0.0/8".toCIDR()),
            addAddress = { events += "addr" },
            addRoutes = { events += "routes:${it.size}" },
        )
        assertTrue(added)
        assertEquals(listOf("addr", "routes:1"), events)
    }

    @Test
    fun `IPv6 capture skips routes when addAddress fails`() {
        val events = mutableListOf<String>()
        val added = configureIpv6Tun(
            ipv6Enabled = true,
            routes = emptyList(),
            addAddress = { throw UnsupportedOperationException("no ipv6") },
            addRoutes = { events += "routes:${it.size}" },
            onUnsupported = { events += "unsupported" },
        )
        assertFalse(added)
        assertEquals(listOf("unsupported"), events)
    }
}
