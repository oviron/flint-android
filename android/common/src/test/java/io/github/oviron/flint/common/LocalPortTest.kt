package io.github.oviron.flint.common

import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.net.DatagramSocket
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket

class LocalPortTest {
    @Test
    fun `a port another program holds is not free`() {
        ServerSocket().use { held ->
            held.bind(InetSocketAddress(InetAddress.getByName("127.0.0.1"), 0))
            assertFalse(LocalPort.free(held.localPort, lan = false))
        }
    }

    @Test
    fun `held for the LAN only, it is not free for a port the LAN uses`() {
        ServerSocket().use { held ->
            held.bind(InetSocketAddress(InetAddress.getByName("0.0.0.0"), 0))
            assertFalse(LocalPort.free(held.localPort, lan = true))
        }
    }

    @Test
    fun `a port another program holds for UDP is not free`() {
        DatagramSocket(InetSocketAddress(InetAddress.getByName("127.0.0.1"), 0)).use { held ->
            assertFalse(LocalPort.free(held.localPort, lan = false))
        }
    }

    @Test
    fun `the probe binds where the core does`() {
        assertEquals(listOf(InetAddress.getByName("127.0.0.1")), LocalPort.coreBindAddresses(lan = false))
        assertEquals(
            listOf(InetAddress.getByName("0.0.0.0"), InetAddress.getByName("::")),
            LocalPort.coreBindAddresses(lan = true),
        )
    }

    @Test
    fun `the probe binds where the config says`() {
        val any = listOf(InetAddress.getByName("0.0.0.0"), InetAddress.getByName("::"))
        assertEquals(listOf(InetAddress.getByName("127.0.0.1")), LocalPort.coreBindAddresses(false, "0.0.0.0"))
        assertEquals(any, LocalPort.coreBindAddresses(true, "*"))
        // Go listens on a wildcard for both stacks.
        assertEquals(any, LocalPort.coreBindAddresses(true, "0.0.0.0"))
        assertEquals(any, LocalPort.coreBindAddresses(true, "::"))
        assertEquals(listOf(InetAddress.getByName("127.0.0.1")), LocalPort.coreBindAddresses(true, "127.0.0.1"))
        assertEquals(listOf(InetAddress.getByName("192.0.2.10")), LocalPort.coreBindAddresses(true, "192.0.2.10"))
        // A name is not looked up: tried as the wildcard.
        assertEquals(any, LocalPort.coreBindAddresses(true, "lan.example"))
    }

    @Test
    fun `a specific IPv4 bind is free though IPv6 holds the port, a wildcard one is not`() {
        // On ::1, as Java has no IPv6-only wildcard: IPv6 alone either way.
        DatagramSocket(InetSocketAddress(InetAddress.getByName("::1"), 0)).use { held ->
            assertTrue(LocalPort.free(held.localPort, lan = true, bindAddress = "127.0.0.1"))
            assertFalse(LocalPort.free(held.localPort, lan = true, bindAddress = "0.0.0.0"))
            assertFalse(LocalPort.free(held.localPort, lan = true))
        }
        // For TCP the specific bind alone: whether a wildcard meets a listener on a
        // specific address differs between BSD and Linux, and the device is Linux.
        ServerSocket().use { held ->
            held.bind(InetSocketAddress(InetAddress.getByName("::1"), 0))
            assertTrue(LocalPort.free(held.localPort, lan = true, bindAddress = "127.0.0.1"))
        }
    }

    @Test
    fun `held for UDP on the LAN, it is not free for a port the LAN uses`() {
        DatagramSocket(InetSocketAddress(InetAddress.getByName("0.0.0.0"), 0)).use { held ->
            assertFalse(LocalPort.free(held.localPort, lan = true))
        }
    }

    @Test
    fun `held for UDP on IPv6, it is not free for a port the LAN uses`() {
        DatagramSocket(InetSocketAddress(InetAddress.getByName("::"), 0)).use { held ->
            assertFalse(LocalPort.free(held.localPort, lan = true))
        }
    }

    @Test
    fun `held for TCP on IPv6, it is not free for a port the LAN uses`() {
        ServerSocket().use { held ->
            held.bind(InetSocketAddress(InetAddress.getByName("::"), 0))
            assertFalse(LocalPort.free(held.localPort, lan = true))
        }
    }

    @Test
    fun `a port let go of is free`() {
        val port = ServerSocket().use { held ->
            held.bind(InetSocketAddress(InetAddress.getByName("127.0.0.1"), 0))
            held.localPort
        }
        assertTrue(LocalPort.free(port, lan = false))
    }

    @Test
    fun `a port the stopped core lets go of within the tries is usable`() = runTest {
        var asked = 0
        assertTrue(LocalPort.usable(7890, lan = false) { _, _ -> ++asked == 3 })
        assertEquals(3, asked)
    }

    @Test
    fun `a port held through every try is refused`() = runTest {
        var asked = 0
        assertFalse(LocalPort.usable(7890, lan = true, tries = 4) { _, _ -> asked++; false })
        assertEquals(4, asked)
    }
}
