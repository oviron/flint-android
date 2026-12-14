package io.github.oviron.flint.service

import android.content.Intent
import io.github.oviron.flint.common.AccessControlMode
import io.github.oviron.flint.common.ServiceDelegate
import io.github.oviron.flint.service.models.AccessControlProps
import io.github.oviron.flint.service.models.VpnOptions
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
        assertTrue(session.started(running, 42))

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
        session.started(old, 10)
        session.replace(current)
        session.started(current, 42)

        assertFalse(session.lost(old))
        assertSame(current, session.delegate)
        assertEquals(42L, session.runTime)
    }

    // The service and the run time change as one: a start that replaced the
    // service cannot be ended by the old one's loss, whatever the timing.
    @Test
    fun `an old loss racing a new start never ends the new run`() {
        repeat(200) {
            val session = RemoteSession()
            val old = delegate()
            session.replace(old)
            session.started(old, 10)
            val fresh = delegate()
            val loss = Thread { session.lost(old) }
            val start = Thread {
                session.replace(fresh)
                session.started(fresh, 20)
            }
            loss.start()
            start.start()
            loss.join()
            start.join()
            assertSame(fresh, session.delegate)
            assertEquals(20L, session.runTime)
        }
    }

    @Test
    fun `a start for a service no longer current is not recorded`() {
        val old = delegate()
        session.replace(old)
        session.replace(delegate())
        assertFalse(session.started(old, 10))
        assertEquals(0L, session.runTime)
    }

    @Test
    fun `an end clears the service and the run time together`() {
        val running = delegate()
        session.replace(running)
        session.started(running, 42)
        session.end()
        assertNull(session.delegate)
        assertEquals(0L, session.runTime)
        assertFalse(running.isActive)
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

    private fun vpnOptions(enable: Boolean) = VpnOptions(
        enable = enable,
        port = 7890,
        ipv6 = false,
        dnsHijacking = true,
        accessControlProps = AccessControlProps(
            enable = false,
            mode = AccessControlMode.ACCEPT_SELECTED,
            acceptList = emptyList(),
            rejectList = emptyList(),
        ),
        allowBypass = false,
        systemProxy = false,
        bypassDomain = emptyList(),
        stack = "mixed",
        routeAddress = emptyList(),
    )

    @Test
    fun `reusableVpnDelegate reuses only a live VPN service on VPN-to-VPN rebuild`() {
        val running = delegate()
        val liveVpn = FakeService(destroyed = false)
        session.options = vpnOptions(enable = true)
        session.replace(running)

        assertSame(running, session.reusableVpnDelegate(nextEnable = true, currentService = { liveVpn }) { true })
        assertNull(session.reusableVpnDelegate(nextEnable = false, currentService = { liveVpn }) { true })
        assertNull(session.reusableVpnDelegate(nextEnable = true, currentService = { FakeService(destroyed = true) }) { true })
        assertNull(session.reusableVpnDelegate(nextEnable = true, currentService = { liveVpn }) { false })

        session.options = vpnOptions(enable = false)
        assertNull(session.reusableVpnDelegate(nextEnable = true, currentService = { liveVpn }) { true })
    }
}
