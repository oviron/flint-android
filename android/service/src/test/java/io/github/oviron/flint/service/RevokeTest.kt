package io.github.oviron.flint.service

import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import kotlin.concurrent.thread

// The VPN service as the system and the app drive it: a start, a revoke from the
// system's binder thread, the app's stop after it heard of the revoke. The
// service is a stand-in running the real lifecycle (IBaseService, RunGate);
// the platform binder that calls onRevoke does not run on the JVM.
class RevokeTest {
    private class TunnelService(
        private val betweenSteps: () -> Unit = {},
    ) : IBaseService {
        override var destroyed = false
        override val gate = RunGate()
        val announced = AtomicInteger()
        val tearDowns = AtomicInteger()
        val modulesLoaded = AtomicInteger()
        val revokes = AtomicInteger()

        @Volatile
        var tunUp = false

        override fun handleDestroy(requested: Boolean, revoked: Boolean) {
            if (destroyed) return
            destroyed = true
            if (!requested) announced.incrementAndGet()
            if (revoked) revokes.incrementAndGet()
        }

        // The VPN start: modules, then establish() (outside the gate: it waits),
        // then the tunnel on the core.
        override suspend fun start(): String? = startOrStop {
            val run = beginRun()
            gate.whileOpen(run) { modulesLoaded.incrementAndGet() } ?: throw revokedDuringStart()
            betweenSteps()
            gate.whileOpen(run) { tunUp = true } ?: throw revokedDuringStart()
        }

        override fun tearDown() {
            tearDowns.incrementAndGet()
            modulesLoaded.set(0)
            tunUp = false
        }
    }

    @Test
    fun `a revoke tears the tunnel down once and tells the app once`() = runBlocking {
        val service = TunnelService()
        assertNull(service.start())
        assertTrue(service.tunUp)

        service.revoke()
        // The app heard of it and stops the service it still has bound.
        service.stop()

        assertFalse(service.tunUp)
        assertEquals(1, service.tearDowns.get())
        assertEquals(1, service.announced.get())
        // As a revoke: the app takes it for the person's off (RunCause.Revoke).
        assertEquals(1, service.revokes.get())
    }

    @Test
    fun `a stop the app asked for is not announced`() = runBlocking {
        val service = TunnelService()
        service.start()
        service.stop()
        assertEquals(1, service.tearDowns.get())
        assertEquals(0, service.announced.get())
    }

    // Revoked after establish() and before the core took the tunnel: the start
    // must not bring the tunnel up after its teardown.
    @Test
    fun `a revoke in the middle of a start aborts it`() = runBlocking {
        lateinit var service: TunnelService
        service = TunnelService(betweenSteps = {
            val revoked = CountDownLatch(1)
            thread { service.revoke(); revoked.countDown() }
            assertTrue(revoked.await(5, TimeUnit.SECONDS))
        })

        assertNotNull(service.start())

        assertFalse(service.tunUp)
        assertEquals(0, service.modulesLoaded.get())
        assertEquals(1, service.tearDowns.get())
        assertEquals(1, service.announced.get())
    }

    // A new start on the same service runs again: the gate closes runs, not the service.
    @Test
    fun `a start after a stop runs`() = runBlocking {
        val service = TunnelService()
        service.start()
        service.stop()
        assertNull(service.start())
        assertTrue(service.tunUp)
    }

    // Many revokes and stops at once still tear down once per run.
    @Test
    fun `teardown runs once however many ask`() = runBlocking {
        val service = TunnelService()
        service.start()
        val threads = (1..16).map { i -> thread { if (i % 2 == 0) service.revoke() else service.stop() } }
        threads.forEach { it.join() }
        assertEquals(1, service.tearDowns.get())
    }

    @Test
    fun `only the system's bind gets the platform binder`() {
        assertTrue(isSystemVpnBind(android.net.VpnService.SERVICE_INTERFACE))
        assertFalse(isSystemVpnBind(null))
        assertFalse(isSystemVpnBind("io.github.oviron.flint.action.START"))
    }
}
