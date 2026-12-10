package io.github.oviron.flint.service

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class RevokeTest {
    private class FakeService : IBaseService {
        override var destroyed = false
        val calls = mutableListOf<String>()

        override fun handleDestroy(requested: Boolean) {
            calls += if (requested) "destroy (asked)" else "destroy (announced)"
        }

        override suspend fun start(): String? = null

        override fun tearDown() {
            calls += "tear down"
        }
    }

    private val service = FakeService()

    // Another VPN took over, or the person tapped Disconnect: the tunnel goes at
    // once, and the app hears of it, as it did not ask.
    @Test
    fun `a revoke tears the tunnel down and tells the app`() {
        service.revoke()
        assertEquals(listOf("destroy (announced)", "tear down"), service.calls)
    }

    @Test
    fun `a stop tears the tunnel down without news for the app`() {
        service.stop()
        assertEquals(listOf("destroy (asked)", "tear down"), service.calls)
    }

    // The system revokes through the binder it bound with this action; only the
    // platform's own binder turns that call into onRevoke.
    @Test
    fun `only the system's bind gets the platform binder`() {
        assertTrue(isSystemVpnBind(android.net.VpnService.SERVICE_INTERFACE))
        assertFalse(isSystemVpnBind(null))
        assertFalse(isSystemVpnBind("io.github.oviron.flint.action.START"))
    }
}
