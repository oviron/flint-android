package io.github.oviron.flint.common.networkrules

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

// The engine acts when it decides, and again each time a run state it brought
// about settles: what the latest decision wants against what runs then. Its own
// actions complete late, after decisions that came meanwhile. What it then
// carries out is the latest decision itself, replayed as it was first acted on
// (its profile staged or switched to, its number), never a bare start.
class DecisionReconcilerTest {
    // A decision as the controller acts on it: here, the profile it picks.
    private val reconciler = DecisionReconciler<String>()

    private fun pending(by: Long?) = reconciler.settled(RunPhase.PENDING, by)
    private fun running(by: Long?) = reconciler.settled(RunPhase.RUNNING, by)
    private fun stopped(by: Long?) = reconciler.settled(RunPhase.STOPPED, by)

    // Without the app: decision 1 starts profile A and is still setting up
    // (PENDING); decision 2 stops, which cancels it but leaves PENDING until it
    // ends; decision 3's start with profile B is refused for that PENDING, its
    // staged profile cleared. When the cancelled start reaches STOP, decision 3
    // is replayed: profile B staged again, and started.
    @Test
    fun `a start refused while an older one wound down is replayed with its profile`() {
        reconciler.decided(1, wants = true, decision = "A")
        assertNull(pending(by = 1))
        reconciler.decided(2, wants = false, decision = "off")
        reconciler.decided(3, wants = true, decision = "B")
        assertEquals(Replay(3, "B"), stopped(by = 2))
    }

    // With the app: decision 2's stop waits in the app's queue while the tunnel
    // runs; the phone is back on a network whose decision 3 wants it on with
    // profile B, which went to the app as a switch without a start, the tunnel
    // being up. The old stop lands later: decision 3 is replayed, now as a
    // switch to B that carries the start, under its own number.
    @Test
    fun `a stop that lands after a newer start decision replays that decision`() {
        reconciler.decided(1, wants = true, decision = "A")
        assertNull(pending(by = 1))
        assertNull(running(by = 1))
        reconciler.decided(2, wants = false, decision = "off")
        reconciler.decided(3, wants = true, decision = "B")
        assertNull(pending(by = 2))
        assertEquals(Replay(3, "B"), stopped(by = 2))
    }

    // A start of the latest decision that began and did not come up is not
    // tried again until the decision or the network changes.
    @Test
    fun `a start that fails is not replayed for the same decision`() {
        reconciler.decided(1, wants = true, decision = "A")
        assertNull(pending(by = 1))
        assertNull(stopped(by = 1))
        assertNull(stopped(by = 1))
        reconciler.decided(2, wants = true, decision = "A")
        assertEquals(Replay(2, "A"), stopped(by = 1))
    }

    @Test
    fun `a tunnel an older decision brought up goes when the latest wants it off`() {
        reconciler.decided(1, wants = true, decision = "A")
        reconciler.decided(2, wants = false, decision = "off")
        assertEquals(Replay(2, "off"), running(by = 1))
    }

    @Test
    fun `a decision told late does not count over a newer one`() {
        reconciler.decided(2, wants = false, decision = "off")
        reconciler.decided(1, wants = true, decision = "A")
        assertNull(stopped(by = 1))
        assertEquals(Replay(2, "off"), running(by = 1))
    }

    @Test
    fun `a stop with nothing running asks for nothing more`() {
        reconciler.decided(1, wants = false, decision = "off")
        assertNull(stopped(by = 1))
    }

    // The person's start or stop, Android's or Flint's (a crash, a recovery)
    // is not the engine's: the manual override answers those.
    @Test
    fun `a run state the engine did not bring about is left alone`() {
        reconciler.decided(1, wants = true, decision = "A")
        assertNull(stopped(by = null))
        reconciler.decided(2, wants = false, decision = "off")
        assertNull(running(by = null))
    }

    // A start held back for a profile the app could not build, one a profile
    // switch carries in the app, or none while the person overrides the rules.
    @Test
    fun `a start the engine does not run itself is not replayed on a settle`() {
        reconciler.decided(1, wants = false, decision = "off")
        reconciler.decided(2, wants = true, startsItself = false, decision = "B")
        assertNull(stopped(by = 1))
        reconciler.decided(3, wants = null, decision = "overridden")
        assertNull(stopped(by = 1))
        assertNull(running(by = 1))
    }
}
