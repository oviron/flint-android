package io.github.oviron.flint.common

import org.junit.Assert.assertTrue
import org.junit.Test

class LifecycleTimeoutsTest {
    // :remote answers a slow start before the app stops waiting, so a start
    // that worked is never read as one that did not answer.
    @Test
    fun `remote gives up on a service before the app gives up on remote`() {
        assertTrue(LifecycleTimeouts.SERVICE_START_MS + LifecycleTimeouts.REPLY_MARGIN_MS <= LifecycleTimeouts.RUN_STATE_MS)
    }

    @Test
    fun `a restore outlasts the start it runs`() {
        assertTrue(LifecycleTimeouts.RESTORE_PHASE_MS > LifecycleTimeouts.RUN_STATE_MS)
    }

    @Test
    fun `a tunnel question is quicker than a start`() {
        assertTrue(LifecycleTimeouts.TUNNEL_QUERY_MS < LifecycleTimeouts.SERVICE_START_MS)
    }
}
