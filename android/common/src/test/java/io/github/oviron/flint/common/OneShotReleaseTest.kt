package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class OneShotReleaseTest {

    @Test
    fun `releases once however often it is asked`() {
        var calls = 0
        val release = OneShotRelease { calls++ }
        assertTrue(release.run())
        assertFalse(release.run())
        assertEquals(1, calls)
    }

    @Test
    fun `a receiver the system already dropped does not crash the service`() {
        val release = OneShotRelease {
            throw IllegalArgumentException("Receiver not registered")
        }
        assertFalse(release.run())
        assertFalse(release.run())
    }
}
