package io.github.oviron.flint.service

import android.content.Intent
import io.github.oviron.flint.common.ServiceDelegate
import kotlinx.coroutines.isActive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test

class RemoteSessionTest {
    private val session = RemoteSession()

    private fun delegate() = ServiceDelegate<IBaseService>(Intent()) { error("never bound here") }

    @Test
    fun `a replaced service is let go`() {
        val first = delegate()
        val second = delegate()
        session.replace(first)
        session.replace(second)
        assertSame(second, session.delegate)
        assertFalse(first.isActive)
        assertTrue(second.isActive)
    }

    // A service that went away clears the run time: getRunTime() is what every
    // consumer takes as the truth.
    @Test
    fun `losing the running service ends the run`() {
        val running = delegate()
        session.replace(running)
        session.runTime = 42

        assertTrue(session.lost(running))
        assertNull(session.delegate)
        assertEquals(0L, session.runTime)
        assertFalse(running.isActive)
    }

    // A late word from a service already replaced must not end the start that
    // replaced it.
    @Test
    fun `the loss of a replaced service changes nothing`() {
        val old = delegate()
        val current = delegate()
        session.replace(old)
        session.replace(current)
        session.runTime = 42

        assertFalse(session.lost(old))
        assertSame(current, session.delegate)
        assertEquals(42L, session.runTime)
    }

    private class FakeService(override var destroyed: Boolean = false) : IBaseService {
        override val gate = RunGate()

        override suspend fun start(): String? = null

        override fun tearDown() = Unit
    }

    @Test
    fun `no tunnel without a run time or a live service`() {
        assertFalse(tunnelUp(0, FakeService(), vpn = false) { true })
        assertFalse(tunnelUp(1, null, vpn = false) { true })
        assertFalse(tunnelUp(1, FakeService(destroyed = true), vpn = false) { true })
    }

    @Test
    fun `the port-only service is up while it lives`() {
        assertTrue(tunnelUp(1, FakeService(), vpn = false) { error("no VPN network to ask about") })
    }

    // A revoke, a crash of the tunnel or an establish that did not hold leaves
    // the service alive without the system's VPN network.
    @Test
    fun `the VPN is up only while the system has our VPN network`() {
        assertTrue(tunnelUp(1, FakeService(), vpn = true) { true })
        assertFalse(tunnelUp(1, FakeService(), vpn = true) { false })
    }
}
