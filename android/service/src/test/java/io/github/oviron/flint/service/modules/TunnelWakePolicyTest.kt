package io.github.oviron.flint.service.modules

import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class TunnelWakePolicyTest {
    private class FakeLock : TunnelWakeLock {
        val calls = mutableListOf<String>()

        override fun hold(timeoutMs: Long) {
            assertTrue("a hold without a timeout outlives a lost release", timeoutMs > 0)
            calls += "hold $timeoutMs"
        }

        override fun release() {
            calls += "release"
        }
    }

    private val lock = FakeLock()
    private var idle = false
    private val policy = TunnelWakePolicy(lock) { idle }

    @Test
    fun `the screen on holds the lock, with a backstop`() {
        policy.onScreen(true)
        assertEquals(listOf("hold ${TunnelWakePolicy.SCREEN_ON_MS}"), lock.calls)
    }

    // What was running when the screen went off gets the grace, then the lock lapses.
    @Test
    fun `the screen off keeps the lock for the grace only`() {
        policy.onScreen(true)
        policy.onScreen(false)
        assertEquals("hold ${TunnelWakePolicy.GRACE_MS}", lock.calls.last())
    }

    @Test
    fun `Doze releases at once`() {
        policy.onScreen(true)
        idle = true
        policy.onScreen(false)
        assertEquals("release", lock.calls.last())
    }

    @Test
    fun `nothing holds the lock after close`() {
        policy.onScreen(true)
        policy.close()
        policy.onScreen(true)
        assertEquals(listOf("hold ${TunnelWakePolicy.SCREEN_ON_MS}", "release"), lock.calls)
    }

    @Test
    fun `it follows the screen as it changes`() = runTest {
        policy.follow(flowOf(true, false, true))
        assertEquals(
            listOf(
                "hold ${TunnelWakePolicy.SCREEN_ON_MS}",
                "hold ${TunnelWakePolicy.GRACE_MS}",
                "hold ${TunnelWakePolicy.SCREEN_ON_MS}",
            ),
            lock.calls,
        )
    }
}
