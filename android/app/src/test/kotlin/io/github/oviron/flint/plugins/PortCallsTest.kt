package io.github.oviron.flint.plugins

import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket

// The app's port checks go to the LocalPort a start without the app uses.
class PortCallsTest {
    private val loopback = InetAddress.getByName("127.0.0.1")

    private fun ask(method: String, args: Map<String, Any?>): Boolean? = runBlocking { checkPort(method, args) }

    private fun ask(method: String, port: Int) =
        ask(method, mapOf("port" to port, "lan" to false, "bindAddress" to "*"))

    @Test
    fun `a port another program holds is not usable, and answers`() {
        ServerSocket().use { held ->
            held.bind(InetSocketAddress(loopback, 0))
            assertEquals(false, ask(PortMethod.PORT_USABLE, held.localPort))
            assertEquals(true, ask(PortMethod.PORT_ANSWERS, held.localPort))
            // A call that goes on with the port taken asks once.
            val once = mapOf("port" to held.localPort, "lan" to false, "bindAddress" to "*", "tries" to 1)
            assertEquals(false, ask(PortMethod.PORT_USABLE, once))
        }
    }

    @Test
    fun `a port nothing holds is usable, and does not answer`() {
        val port = ServerSocket().use {
            it.bind(InetSocketAddress(loopback, 0))
            it.localPort
        }
        assertEquals(true, ask(PortMethod.PORT_USABLE, port))
        assertEquals(false, ask(PortMethod.PORT_ANSWERS, port))
    }

    // Where the config binds alone: the loopback there is not where it listens.
    @Test
    fun `the check goes where the config binds`() {
        ServerSocket().use { held ->
            held.bind(InetSocketAddress(loopback, 0))
            val args = mapOf("port" to held.localPort, "lan" to true, "bindAddress" to "127.0.0.2")
            assertEquals(false, ask(PortMethod.PORT_ANSWERS, args))
        }
    }

    @Test
    fun `a call without a port, or another call, answers nothing`() {
        assertNull(ask(PortMethod.PORT_USABLE, mapOf("lan" to false)))
        assertNull(ask("getCorePorts", 7890))
    }
}
