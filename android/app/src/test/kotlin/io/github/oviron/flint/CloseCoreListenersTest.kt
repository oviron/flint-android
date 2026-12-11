package io.github.oviron.flint

import io.github.oviron.flint.common.CorePorts
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

// A start without the app that no start follows (its quickSetup unanswered, or
// a stop meanwhile) stops the core's listeners. stopListener closes only the
// TUN listener: the core keeps the port its config opened.
class CloseCoreListenersTest {
    private val kept = CorePort.store

    // The claim as the app and the tile read it: our core holds 7890.
    private val claim = object : CorePorts {
        var ports = setOf(7890)
        val recorded = mutableListOf<Set<Int>>()

        override fun owned() = ports

        override fun record(ports: Set<Int>) {
            recorded += ports
            this.ports = ports
        }
    }

    @After
    fun restore() {
        CorePort.store = kept
    }

    @Test
    fun `a start nobody follows stops the listeners and leaves the claim as it was`() = runBlocking {
        CorePort.store = claim
        val sent = mutableListOf<String>()

        closeCoreListeners("quick-setup-unknown-7") { sent += it }

        assertTrue(sent.single().contains("\"method\":\"stopListener\""))
        assertEquals(setOf(7890), CorePort.owned())
        assertTrue(claim.recorded.isEmpty())
    }
}
