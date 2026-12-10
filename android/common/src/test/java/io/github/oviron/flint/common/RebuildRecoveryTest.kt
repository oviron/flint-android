package io.github.oviron.flint.common

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

// Recovery stays armed across the stop of a rebuild until its start settles:
// a UI process that dies in between leaves the tunnel to recovery, not off.
class RebuildRecoveryTest {
    @Test
    fun `a stop by hand disarms recovery`() {
        assertTrue(RebuildRecovery().stopDisarms(rebuild = false))
    }

    @Test
    fun `a rebuild's stop keeps it armed, and a start that comes up keeps it so`() {
        val recovery = RebuildRecovery()
        assertFalse(recovery.stopDisarms(rebuild = true))
        assertFalse(recovery.startDisarms(started = true))
    }

    @Test
    fun `a rebuild's start that does not come up disarms it`() {
        val recovery = RebuildRecovery()
        recovery.stopDisarms(rebuild = true)
        assertTrue(recovery.startDisarms(started = false))
        // Once: the next start that fails was no rebuild's.
        assertFalse(recovery.startDisarms(started = false))
    }

    @Test
    fun `a stop by hand after a rebuild's stop disarms it`() {
        val recovery = RebuildRecovery()
        recovery.stopDisarms(rebuild = true)
        assertTrue(recovery.stopDisarms(rebuild = false))
        assertFalse(recovery.startDisarms(started = false))
    }

    @Test
    fun `a start that fails with no rebuild under way leaves recovery as it is`() {
        assertFalse(RebuildRecovery().startDisarms(started = false))
    }
}
