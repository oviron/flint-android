package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.networkrules.NetworkDecision.START
import io.github.oviron.flint.common.networkrules.NetworkDecision.STOP
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

// The engine acts when it decides, and again each time a run state it brought
// about settles: what the latest decision wants against what runs then. Its own
// actions complete late, after decisions that came meanwhile.
class DecisionReconcilerTest {
    private val reconciler = DecisionReconciler()

    private fun pending(by: Long?) = reconciler.settled(RunPhase.PENDING, by)
    private fun running(by: Long?) = reconciler.settled(RunPhase.RUNNING, by)
    private fun stopped(by: Long?) = reconciler.settled(RunPhase.STOPPED, by)

    // Without the app: decision 1 starts and is still setting up (PENDING);
    // decision 2 stops, which cancels it but leaves PENDING until it ends;
    // decision 3's start is refused for that PENDING. When the cancelled start
    // reaches STOP, the latest decision is carried out.
    @Test
    fun `a start refused while an older one wound down runs once it has`() {
        reconciler.decided(1, wants = true)
        assertNull(pending(by = 1))
        reconciler.decided(2, wants = false)
        reconciler.decided(3, wants = true)
        assertEquals(START, stopped(by = 2))
    }

    // With the app: decision 2's stop waits in the app's queue while the tunnel
    // runs; the phone is back on a network whose decision 3 wants it on, which
    // the tunnel still running needs nothing for. The old stop lands later.
    @Test
    fun `a stop that lands after a newer start decision is undone`() {
        reconciler.decided(1, wants = true)
        assertNull(pending(by = 1))
        assertNull(running(by = 1))
        reconciler.decided(2, wants = false)
        reconciler.decided(3, wants = true)
        assertNull(pending(by = 2))
        assertEquals(START, stopped(by = 2))
    }

    // A start of the latest decision that does not come up is not tried again
    // until the decision or the network changes.
    @Test
    fun `a start that fails is not retried for the same decision`() {
        reconciler.decided(1, wants = true)
        assertNull(pending(by = 1))
        assertNull(stopped(by = 1))
        assertNull(stopped(by = 1))
        reconciler.decided(2, wants = true)
        assertEquals(START, stopped(by = 1))
    }

    @Test
    fun `a tunnel an older decision brought up goes when the latest wants it off`() {
        reconciler.decided(1, wants = true)
        reconciler.decided(2, wants = false)
        assertEquals(STOP, running(by = 1))
    }

    @Test
    fun `a decision told late does not count over a newer one`() {
        reconciler.decided(2, wants = false)
        reconciler.decided(1, wants = true)
        assertNull(stopped(by = 1))
        assertEquals(STOP, running(by = 1))
    }

    @Test
    fun `a stop with nothing running asks for nothing more`() {
        reconciler.decided(1, wants = false)
        assertNull(stopped(by = 1))
    }

    // The person's start or stop, Android's or Flint's (a crash, a recovery)
    // is not the engine's: the manual override answers those.
    @Test
    fun `a run state the engine did not bring about is left alone`() {
        reconciler.decided(1, wants = true)
        assertNull(stopped(by = null))
        reconciler.decided(2, wants = false)
        assertNull(running(by = null))
    }

    // A start held back for a profile the app could not build, one a profile
    // switch carries in the app, or none while the person overrides the rules.
    @Test
    fun `a start the engine does not run itself is not run on a settle`() {
        reconciler.decided(1, wants = false)
        reconciler.decided(2, wants = true, startsItself = false)
        assertNull(stopped(by = 1))
        reconciler.decided(3, wants = null)
        assertNull(stopped(by = 1))
        assertNull(running(by = 1))
    }
}
