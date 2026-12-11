package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.RunCause
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

// The engine acts when it decides, and again each time a run state settles that
// it, Android or Flint brought about: what the latest decision wants against
// what runs then. Its own actions complete late, after decisions that came
// meanwhile. What it then carries out is the latest decision itself, replayed
// as it was first acted on (its profile staged or switched to, its number),
// never a bare start.
class DecisionReconcilerTest {
    // A decision as the controller acts on it: here, the profile it picks.
    private val reconciler = DecisionReconciler<String>()

    private fun engine(by: Long) = SettledBy.Engine(by)

    private fun pending(by: Long) = reconciler.settled(RunPhase.PENDING, engine(by))
    private fun running(by: Long) = reconciler.settled(RunPhase.RUNNING, engine(by))
    private fun stopped(by: Long) = reconciler.settled(RunPhase.STOPPED, engine(by))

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
    // being up. The old stop lands later: decision 3 is replayed.
    @Test
    fun `a stop that lands after a newer start decision replays that decision`() {
        reconciler.decided(1, wants = true, decision = "A")
        assertNull(running(by = 1))
        reconciler.decided(2, wants = false, decision = "off")
        reconciler.decided(3, wants = true, decision = "B")
        assertEquals(Replay(3, "B"), stopped(by = 2))
    }

    // A start of the latest decision that did not come up is not tried again
    // until the decision or the network changes.
    @Test
    fun `a start that fails is not replayed for the same decision`() {
        reconciler.decided(1, wants = true, decision = "A")
        assertNull(stopped(by = 1))
        assertNull(stopped(by = 1))
        reconciler.decided(2, wants = true, decision = "A")
        assertEquals(Replay(2, "A"), stopped(by = 1))
    }

    // :remote did not confirm the stop: State goes back to START under the
    // same decision, its PENDING between maybe never heard (a StateFlow keeps
    // the last state only). Stopping again and again would loop; it waits for
    // the next decision, as a start that did not come up does.
    @Test
    fun `a stop that did not take is not repeated, its PENDING heard or not`() {
        val logged = mutableListOf<String>()
        val reconciler = DecisionReconciler<String>(logged::add)
        reconciler.decided(1, wants = true, decision = "A")
        reconciler.decided(2, wants = false, decision = "off")
        assertNull(reconciler.settled(RunPhase.RUNNING, engine(2)))
        assertNull(reconciler.settled(RunPhase.RUNNING, engine(2)))
        assertEquals(1, logged.size)
        reconciler.decided(3, wants = false, decision = "off")
        assertEquals(Replay(3, "off"), reconciler.settled(RunPhase.RUNNING, engine(2)))
    }

    // A start of decision 1 waits on Android's consent dialog, open as long as
    // the person leaves it; the phone moves meanwhile. Once it returns, the
    // start goes on only if the latest decision still wants it.
    @Test
    fun `a start waiting for consent goes on only while it is still wanted`() {
        reconciler.decided(1, wants = true, decision = "A")
        assertTrue(reconciler.startStands(1))
        // A later rule that leaves the VPN as it is, or keeps it off: dropped.
        reconciler.decided(2, wants = null, decision = "leave")
        assertFalse(reconciler.startStands(1))
        reconciler.decided(3, wants = false, decision = "off")
        assertFalse(reconciler.startStands(1))
        // A later rule that wants it on: it goes on.
        reconciler.decided(4, wants = true, decision = "B")
        assertTrue(reconciler.startStands(1))
        // Its own decision's start, a restart of a leave-as-is one included.
        reconciler.decided(5, wants = null, decision = "leave")
        assertTrue(reconciler.startStands(5))
        // Overridden by hand meanwhile: dropped.
        reconciler.overridden(ManualOverride.VPN_OFF)
        assertFalse(reconciler.startStands(5))
    }

    // A replay chosen on a settle is checked again right before each step it
    // takes: a decision made meanwhile is the one that acts.
    @Test
    fun `a replay is current only while its decision is the latest`() {
        reconciler.decided(1, wants = false, decision = "off")
        reconciler.decided(2, wants = true, decision = "B")
        assertEquals(Replay(2, "B"), stopped(by = 1))
        assertTrue(reconciler.isLatest(2))
        reconciler.decided(3, wants = false, decision = "off")
        assertFalse(reconciler.isLatest(2))
    }

    // At boot "connect at boot" starts the profile that ran before, A, while
    // the rules' latest decision wants profile B (its own start found A's
    // PENDING and was refused). Once A's start settles, B is replayed: the
    // tunnel is switched to it.
    @Test
    fun `a start of Android's or Flint's on another profile replays the decision`() {
        reconciler.decided(1, wants = true, decision = "B", profile = 2)
        assertNull(reconciler.settled(RunPhase.PENDING, SettledBy.System))
        assertEquals(Replay(1, "B", ReplayMode.PROFILE), reconciler.settled(RunPhase.RUNNING, SettledBy.System, runningProfile = 1))
    }

    // A rule that leaves the VPN on or off as it is but picks profile B: the
    // boot start brought up A. On and off stay; the profile is switched.
    @Test
    fun `a start on another profile than a leave-as-is decision picks replays it`() {
        reconciler.decided(1, wants = null, decision = "B", profile = 2)
        assertEquals(Replay(1, "B", ReplayMode.PROFILE), reconciler.settled(RunPhase.RUNNING, SettledBy.System, runningProfile = 1))
        assertNull(reconciler.settled(RunPhase.STOPPED, SettledBy.System))
    }

    // Without the app: decision 1's start of A is PENDING; decision 2 picks B,
    // and its start is refused for that PENDING, its staged B dropped. A then
    // comes up under decision 1's number: B is replayed over it.
    @Test
    fun `an older decision's start on another profile replays the latest`() {
        reconciler.decided(1, wants = true, decision = "A", profile = 1)
        reconciler.decided(2, wants = true, decision = "B", profile = 2)
        assertEquals(Replay(2, "B", ReplayMode.PROFILE), reconciler.settled(RunPhase.RUNNING, engine(1), runningProfile = 1))
        assertNull(reconciler.settled(RunPhase.RUNNING, engine(1), runningProfile = 2))
        // The latest decision's own outcome is its own: not acted on again.
        assertNull(reconciler.settled(RunPhase.RUNNING, engine(2), runningProfile = 1))
    }

    // A rule leaves the VPN as it is with profile B, decided while it was off;
    // the person connects from the tile on profile A. On stays the person's;
    // the profile is the rule's, as no profile was picked by hand.
    @Test
    fun `the person's start on another profile switches only the profile`() {
        reconciler.decided(1, wants = null, decision = "B", profile = 2)
        assertEquals(
            Replay(1, "B", ReplayMode.PROFILE),
            reconciler.settled(RunPhase.RUNNING, SettledBy.Person, runningProfile = 1),
        )
        assertNull(reconciler.settled(RunPhase.RUNNING, SettledBy.Person, runningProfile = 2))
        assertNull(reconciler.settled(RunPhase.STOPPED, SettledBy.Person))
    }

    // An older decision stopped the tunnel to rebuild it for its apps; a rule
    // leaving the VPN as it is with profile B came meanwhile, and its profile
    // cancelled the old restart. The tunnel was on: it comes back on, with B.
    @Test
    fun `an interrupted restart of an older decision is restarted with the latest profile`() {
        reconciler.decided(1, wants = null, decision = "A", profile = 1)
        assertNull(running(by = 1))
        reconciler.decided(2, wants = null, decision = "B", profile = 2)
        assertEquals(Replay(2, "B", ReplayMode.RESTART), stopped(by = 1))
    }

    // A rule that turns the VPN off names profile B too; the person turns it
    // on by hand (VPN_ON). Their tunnel stays as they set it, on and profile,
    // until the network changes: nothing is replayed, an edit of the rule's
    // profile included.
    @Test
    fun `under a change by hand nothing is replayed`() {
        for (override in ManualOverride.entries) {
            val reconciler = DecisionReconciler<String>()
            reconciler.decided(1, wants = false, decision = "B", profile = 2)
            reconciler.overridden(override)
            assertNull("$override", reconciler.settled(RunPhase.RUNNING, SettledBy.Person, runningProfile = 1))
            assertNull("$override", reconciler.settled(RunPhase.RUNNING, SettledBy.System, runningProfile = 1))
            // The rule's profile edited to C.
            reconciler.decided(2, wants = false, decision = "C", profile = 3)
            assertNull("$override", reconciler.settled(RunPhase.RUNNING, SettledBy.Engine(1), runningProfile = 1))
            assertNull("$override", reconciler.settled(RunPhase.STOPPED, SettledBy.Engine(1)))
        }
    }

    // Replayed as a restart, a decision that leaves the VPN as it is acts as a
    // start with its profile: with the app open, the switch to it carries the
    // start under the decision's number, which the app's guard lets through.
    @Test
    fun `a restart acts as a start with the decision's profile`() {
        val leave = NetworkResolution(NetworkDecision.LEAVE_AS_IS, 3, emptyMap(), null, bundle = bundle)
        val acted = ReplayMode.RESTART.applyTo(leave)
        assertEquals(NetworkDecision.START, acted.decision)
        assertEquals(3L, acted.profileId)
        assertEquals(NetworkDecision.START, actuationOf(acted, up = false))
        assertTrue(startGoesWithSwitch(switchHandedToApp = true, act = actuationOf(acted, up = false)))
        // Other modes act on the decision as it is.
        assertEquals(leave, ReplayMode.FULL.applyTo(leave))
        assertEquals(leave, ReplayMode.PROFILE.applyTo(leave))
    }

    private val bundle = ProfileBundle(dir = "3-1", accessControl = "{}", revision = 1, name = "B", selectedMap = emptyMap())

    // An older decision that turned the VPN off is no restart: leaving it as it
    // is, the latest keeps it off.
    @Test
    fun `an older decision's stop is not taken for a restart`() {
        reconciler.decided(1, wants = true, decision = "A")
        assertNull(running(by = 1))
        reconciler.decided(2, wants = false, decision = "off")
        reconciler.decided(3, wants = null, decision = "B", profile = 2)
        assertNull(stopped(by = 2))
        // Nor is a stop of a tunnel that was not running.
        reconciler.decided(4, wants = null, decision = "C", profile = 3)
        assertNull(stopped(by = 3))
    }

    @Test
    fun `a start of Android's or Flint's that is what the decision wants stays`() {
        reconciler.decided(1, wants = true, decision = "B", profile = 2)
        assertNull(reconciler.settled(RunPhase.RUNNING, SettledBy.System, runningProfile = 2))
        // A rule that picks no profile takes whichever runs.
        reconciler.decided(2, wants = true, decision = "any")
        assertNull(reconciler.settled(RunPhase.RUNNING, SettledBy.System, runningProfile = 1))
    }

    // Where the rules keep the VPN off, a start of the system's is ended; a
    // tunnel that dies on every start is replayed once per decision, not
    // started over and over.
    @Test
    fun `a run state of Android's or Flint's against the decision is replayed once`() {
        reconciler.decided(1, wants = false, decision = "off")
        assertEquals(Replay(1, "off"), reconciler.settled(RunPhase.RUNNING, SettledBy.System))
        reconciler.decided(2, wants = true, decision = "A")
        assertEquals(Replay(2, "A"), reconciler.settled(RunPhase.STOPPED, SettledBy.System))
        assertNull(reconciler.settled(RunPhase.STOPPED, SettledBy.System))
    }

    // While a stop finished, the person picked profile 9 in the app, which
    // wrote it to the mirror. The decision made with 6 running would switch to
    // 7: replayed, it would switch the pick back. The pick overrides it.
    @Test
    fun `a profile picked by hand since the decision is not switched back`() {
        val toSeven = NetworkResolution(NetworkDecision.START, 7, emptyMap(), null)
        val replay = Replay(3, Decided(toSeven, active = 6))
        assertEquals(AfterSettle.PickedByHand, afterSettle(replay, overridden = null, active = 9, engine = null))
        // The engine's own switch to 7 is no pick; nothing changed is none either.
        val handed = engineProfileApplied(7, 6)
        assertEquals(
            AfterSettle.Act(3, Decided(toSeven, 6), active = 7),
            afterSettle(replay, overridden = null, active = 7, engine = handed),
        )
        assertEquals(
            AfterSettle.Act(3, Decided(toSeven, 6), active = 6),
            afterSettle(replay, overridden = null, active = 6, engine = null),
        )
        // Overridden already, or nothing to replay.
        assertEquals(AfterSettle.None, afterSettle(replay, overridden = ManualOverride.VPN_ON, active = 6, engine = null))
        assertEquals(AfterSettle.None, afterSettle(null, overridden = null, active = 9, engine = null))
    }

    // A replay of the profile alone yields to any change by hand too.
    @Test
    fun `a replay of the profile alone yields to any change by hand`() {
        val toSeven = NetworkResolution(NetworkDecision.LEAVE_AS_IS, 7, emptyMap(), null)
        val replay = Replay(3, Decided(toSeven, active = 6), ReplayMode.PROFILE)
        assertEquals(
            AfterSettle.Act(3, Decided(toSeven, 6), active = 6, mode = ReplayMode.PROFILE),
            afterSettle(replay, overridden = null, active = 6, engine = null),
        )
        for (override in ManualOverride.entries) {
            assertEquals(AfterSettle.None, afterSettle(replay, overridden = override, active = 6, engine = null))
        }
    }

    // Who brought a run state about, as the reconciler takes it. A stop a sync
    // with :remote found (the tunnel gone, by a revoke or a death, unknown
    // which) is replayed over by nothing: Disconnect in Android's dialog may
    // be what it was, and a death has its own recovery.
    @Test
    fun `a stop a sync found is not the system's to replay over`() {
        assertEquals(SettledBy.Person, settledBy(RunCause.FoundGone))
        assertEquals(SettledBy.Person, settledBy(RunCause.Revoke))
        assertEquals(SettledBy.Person, settledBy(RunCause.User))
        assertEquals(SettledBy.Person, settledBy(RunCause.Tile))
        assertEquals(SettledBy.System, settledBy(RunCause.System))
        assertEquals(SettledBy.Engine(4), settledBy(RunCause.Engine(4)))
        // So on a network whose rule wants the VPN on, the sync's STOP starts nothing.
        reconciler.decided(1, wants = true, decision = "A")
        assertNull(reconciler.settled(RunPhase.STOPPED, settledBy(RunCause.FoundGone)))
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
        assertNull(reconciler.settled(RunPhase.STOPPED, SettledBy.System))
    }

    // The person's start or stop is left to the manual override.
    @Test
    fun `a run state the person brought about is left alone`() {
        reconciler.decided(1, wants = true, decision = "A")
        assertNull(reconciler.settled(RunPhase.STOPPED, SettledBy.Person))
        reconciler.decided(2, wants = false, decision = "off")
        assertNull(reconciler.settled(RunPhase.RUNNING, SettledBy.Person))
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
        assertNull(reconciler.settled(RunPhase.RUNNING, SettledBy.System, runningProfile = 1))
    }
}
