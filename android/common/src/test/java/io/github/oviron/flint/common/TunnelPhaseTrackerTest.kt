package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Test

class TunnelPhaseTrackerTest {
    private val seen = mutableListOf<TunnelPhase>()
    private val tracker = TunnelPhaseTracker { seen += it }

    @Test
    fun consentLastsUntilAndroidAnswers() {
        tracker.consentAsked()
        assertEquals(TunnelPhase.CONSENT, tracker.phase)
        tracker.consentAnswered()
        assertEquals(TunnelPhase.NONE, tracker.phase)
        assertEquals(listOf(TunnelPhase.CONSENT, TunnelPhase.NONE), seen)
    }

    @Test
    fun aRestoreEndsWhenTheTunnelIsUp() {
        tracker.restoreStarted()
        tracker.runStateChanged(started = false, pending = true)
        assertEquals(TunnelPhase.RESTORING, tracker.phase)
        tracker.runStateChanged(started = true, pending = false)
        assertEquals(TunnelPhase.NONE, tracker.phase)
    }

    @Test
    fun aRestoreEndsWhenItsStartFails() {
        tracker.restoreStarted()
        // The stop it started from is not the end of the restore.
        tracker.runStateChanged(started = false, pending = false)
        assertEquals(TunnelPhase.RESTORING, tracker.phase)
        tracker.runStateChanged(started = false, pending = true)
        tracker.runStateChanged(started = false, pending = false)
        assertEquals(TunnelPhase.NONE, tracker.phase)
    }

    @Test
    fun aTimeoutEndsOnlyItsOwnRestore() {
        val first = tracker.restoreStarted()
        tracker.runStateChanged(started = true, pending = false)
        val second = tracker.restoreStarted()
        tracker.restoreTimedOut(first)
        assertEquals(TunnelPhase.RESTORING, tracker.phase)
        tracker.restoreTimedOut(second)
        assertEquals(TunnelPhase.NONE, tracker.phase)
    }

    @Test
    fun aStopByThePersonEndsARestore() {
        tracker.restoreStarted()
        tracker.cancelRestore()
        assertEquals(TunnelPhase.NONE, tracker.phase)
    }

    @Test
    fun consentDuringARestoreIsShownAndTheRestoreGoesOn() {
        tracker.restoreStarted()
        tracker.runStateChanged(started = false, pending = true)
        tracker.consentAsked()
        assertEquals(TunnelPhase.CONSENT, tracker.phase)
        tracker.consentAnswered()
        assertEquals(TunnelPhase.RESTORING, tracker.phase)
    }
}
