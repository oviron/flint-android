package io.github.oviron.flint.service.modules

import org.junit.Assert.assertEquals
import org.junit.Test
import java.net.Inet6Address
import java.net.InetAddress

// The DNS servers the core gets (Clash.updateDNS): host:port, IPv6 in brackets.
class SocketAddressTextTest {
    @Test
    fun `an IPv4 server`() {
        assertEquals("192.0.2.1:53", InetAddress.getByName("192.0.2.1").asSocketAddressText(53))
    }

    @Test
    fun `an IPv6 server is bracketed and written in full`() {
        assertEquals(
            "[2001:db8:0:0:0:0:0:1]:53",
            InetAddress.getByName("2001:db8::1").asSocketAddressText(53),
        )
    }

    // A link-local server is reachable only through its interface: the scope stays.
    @Test
    fun `a link-local server keeps its scope`() {
        val address = Inet6Address.getByAddress(null, InetAddress.getByName("fe80::1").address, 3)
        assertEquals("[fe80:0:0:0:0:0:0:1%3]:53", address.asSocketAddressText(53))
    }
}
