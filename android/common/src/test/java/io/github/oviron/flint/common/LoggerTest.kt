package io.github.oviron.flint.common

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Test

class LoggerTest {
    @After
    fun tearDown() = Logger.clearRemoteForward()

    // :remote forwards to its core while it lives; once it is destroyed a
    // line must not reach a core that is going away.
    @Test
    fun `lines are forwarded until the forward is cleared`() {
        val forwarded = mutableListOf<String>()
        Logger.installRemoteForward { _, _, payload -> forwarded += payload }
        Logger.d("t", "before")
        Logger.clearRemoteForward()
        Logger.d("t", "after")
        assertEquals(listOf("before"), forwarded)
    }
}
