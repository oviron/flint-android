package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Test

class LiveUpdateTest {

    private val postedAt = 1_700_000_000_000L
    private val runTime = 1_700_000_000_250L

    @Test
    fun `a running tunnel on a supported system is promoted with a timer from its start`() {
        assertEquals(
            LiveUpdateLook(promoted = true, chronometerSince = runTime),
            liveUpdateLook(enabled = true, supported = true, runTime = runTime, postedAt = postedAt),
        )
    }

    @Test
    fun `before the run time is known the timer counts from when the notification went up`() {
        assertEquals(
            LiveUpdateLook(promoted = true, chronometerSince = postedAt),
            liveUpdateLook(enabled = true, supported = true, runTime = 0L, postedAt = postedAt),
        )
    }

    @Test
    fun `turned off or unsupported it stays the plain notification`() {
        val plain = LiveUpdateLook(promoted = false, chronometerSince = null)
        for (time in listOf(0L, runTime)) {
            assertEquals(plain, liveUpdateLook(enabled = false, supported = true, runTime = time, postedAt = postedAt))
            assertEquals(plain, liveUpdateLook(enabled = true, supported = false, runTime = time, postedAt = postedAt))
            assertEquals(plain, liveUpdateLook(enabled = false, supported = false, runTime = time, postedAt = postedAt))
        }
    }
}
