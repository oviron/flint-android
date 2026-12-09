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
    fun `it is reached on the loopback unless bound to an address alone`() {
        val loopback = InetAddress.getByName("127.0.0.1")
        assertEquals(loopback, LocalPort.coreLoopback(false, "192.0.2.10"))
        assertEquals(loopback, LocalPort.coreLoopback(true, "*"))
        assertEquals(loopback, LocalPort.coreLoopback(true, "0.0.0.0"))
        assertEquals(loopback, LocalPort.coreLoopback(true, "::"))
        assertEquals(InetAddress.getByName("192.0.2.10"), LocalPort.coreLoopback(true, "192.0.2.10"))
    }

    // Before a start only TCP on the loopback the core serves refuses: a false refusal
    // would keep «Только порт» from starting at all. The rest shows in [LocalPort.answers].
    @Test
    fun `a port held for UDP or on IPv6 alone is not refused before a start`() {
        DatagramSocket(InetSocketAddress(InetAddress.getByName("127.0.0.1"), 0)).use { held ->
            assertTrue(LocalPort.free(held.localPort, lan = false))
            assertTrue(LocalPort.free(held.localPort, lan = true))
        }
        ServerSocket().use { held ->
            held.bind(InetSocketAddress(InetAddress.getByName("::1"), 0))
            assertTrue(LocalPort.free(held.localPort, lan = true))
        }
    }

    @Test
    fun `the core answers only where it listens`() {
        ServerSocket().use { core ->
            core.bind(InetSocketAddress(InetAddress.getByName("127.0.0.1"), 0))
            assertTrue(LocalPort.answers(core.localPort, lan = false))
            assertTrue(LocalPort.answers(core.localPort, lan = true))
        }
        val gone = ServerSocket().use { core ->
            core.bind(InetSocketAddress(InetAddress.getByName("127.0.0.1"), 0))
            core.localPort
        }
        assertFalse(LocalPort.answers(gone, lan = false, timeoutMs = 200))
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
