package io.github.oviron.flint.common.networkrules

// Where the tunnel is, as a run state the engine hears of.
enum class RunPhase { PENDING, RUNNING, STOPPED }

// How a decision is replayed: as it was first acted on (FULL); only its
// profile, on and off as they are (PROFILE); or as a start with its profile,
// for a tunnel an older decision stopped to restart and never brought back
// (RESTART: a decision that leaves the VPN as it is keeps it on as it was).
enum class ReplayMode {
    FULL, PROFILE, RESTART;

    // The decision as it is acted on in this mode: a restart is a start with
    // its profile, which with the app open the switch to it carries.
    fun applyTo(resolution: NetworkResolution): NetworkResolution =
        if (this == RESTART) resolution.copy(decision = NetworkDecision.START) else resolution
}

// The decision numbered [number] to act on again, as it was first: [decision]
// carries what that needs (its profile, staged or switched to).
data class Replay<D>(val number: Long, val decision: D, val mode: ReplayMode = ReplayMode.FULL)

// A decision as it is acted on, and replayed: what it resolved to, and the
// profile the mirror showed when it was made ([active]).
data class Decided(val resolution: NetworkResolution, val active: Long?)

// What a settle leads to (afterSettle).
sealed interface AfterSettle {
    data object None : AfterSettle

    // The person picked a profile since the decision: it overrides the rules here.
    data object PickedByHand : AfterSettle

    // Replay decision [number] with [active] the profile the mirror shows now.
    data class Act(
        val number: Long,
        val decided: Decided,
        val active: Long?,
        val mode: ReplayMode = ReplayMode.FULL,
    ) : AfterSettle
}

// What [replay], chosen on a settle, comes to: nothing while the rules are
// [overridden] on this network (a replay of the profile alone yields to a
// profile picked by hand only, PROFILE); a pick by hand when the person chose
// another profile since the decision (the app wrote it to the mirror,
// [active]) that the engine did not hand over ([engine]), which a replay would
// switch back; else the replay.
fun afterSettle(replay: Replay<Decided>?, overridden: ManualOverride?, active: Long?, engine: EngineProfile?): AfterSettle =
    when {
        replay == null || !replayMay(replay.mode, overridden) -> AfterSettle.None
        pickedSince(replay.decision.active, active, engine) -> AfterSettle.PickedByHand
        else -> AfterSettle.Act(replay.number, replay.decision, active, replay.mode)
    }

// Whether a replay in [mode] may act with [override] set: on and off yield to
// any change by hand, the profile alone only to a profile picked by hand.
fun replayMay(mode: ReplayMode, override: ManualOverride?): Boolean =
    if (mode == ReplayMode.PROFILE) override != ManualOverride.PROFILE else override == null

// Who brought a run state about (RunCause): the engine's decision, Android or
// Flint (a boot or update start, a recovery, a crash, a sync with :remote), or
// the person, whose own start or stop goes to the manual override alone.
sealed interface SettledBy {
    data class Engine(val decision: Long) : SettledBy

    data object System : SettledBy

    data object Person : SettledBy
}

// The engine acts on a decision when it makes it, from the run state it sees
// then; its starts and stops complete later, after decisions made meanwhile (a
// stop queued in the app while the tunnel still runs, a start refused while an
// older one winds down), and Android or Flint start and stop the tunnel too (a
// boot start on the profile that ran before). So each time a run state settles
// that the person did not bring about, the latest decision is held against what
// runs, the profile too where it picks one, and when they differ the decision
// is replayed through the same path as the first time, never a bare start that
// would come up on another profile: level, not edge. The person's own start
// keeps its on, but takes the rule's profile unless one was picked by hand
// (ReplayMode.PROFILE); an older decision's restart that a newer one cut short
// is restarted (ReplayMode.RESTART). Bounded: a run state the
// latest decision brought about itself is its own outcome (a start that did
// not come up, a stop :remote did not confirm, the app's rebuild for its
// switch) and is not acted on again; one of Android's or Flint's leads to one
// replay per decision.
class DecisionReconciler<D>(private val log: (String) -> Unit = {}) {
    private var latest: Replay<D>? = null

    // What the latest decision wants: on, off, or nothing (leave as is, or the
    // person overrides the rules).
    private var wants: Boolean? = null

    // Whether the engine starts it itself: not a start held back for a profile
    // the app could not build, nor one a profile switch carries in the app.
    private var startsItself = false

    // The profile the latest decision picks; null for whichever runs.
    private var profile: Long? = null

    // The decision last replayed for a run state of Android's or Flint's.
    private var replayedForSystem: Long? = null

    // The decision whose own outcome was last left as it is, said in the log.
    private var gaveUp: Long? = null

    // What recent decisions wanted, to tell an older one's stop for a restart
    // (it did not want the VPN off) from one that turned it off.
    private val wanted = object : LinkedHashMap<Long, Boolean?>() {
        override fun removeEldestEntry(eldest: MutableMap.MutableEntry<Long, Boolean?>?) = size > KEPT
    }

    // Whether the tunnel ran when the last run state settled.
    private var wasRunning = false

    // Decisions are numbered in the order made; one told late changes nothing.
    @Synchronized
    fun decided(number: Long, wants: Boolean?, decision: D, startsItself: Boolean = true, profile: Long? = null) {
        if ((latest?.number ?: Long.MIN_VALUE) > number) return
        latest = Replay(number, decision)
        wanted[number] = wants
        this.wants = wants
        this.startsItself = startsItself
        this.profile = profile
    }

    // The run state is [phase] now, brought about [by] whom, with
    // [runningProfile] the profile the core runs. Returns the latest decision
    // when what runs is not what it wants, or null; the person's own start
    // is held against its profile alone.
    @Synchronized
    fun settled(phase: RunPhase, by: SettledBy, runningProfile: Long? = null): Replay<D>? {
        if (phase == RunPhase.PENDING) return null
        val before = wasRunning
        wasRunning = phase == RunPhase.RUNNING
        val latest = latest ?: return null
        return when (by) {
            // Its own outcome, PENDING between heard or not: once is enough.
            is SettledBy.Engine -> if (by.decision == latest.number) {
                ownOutcome(latest.number, phase)
            } else if (interruptedRestart(phase, wasOn = before, by = by.decision)) {
                latest.copy(mode = ReplayMode.RESTART)
            } else {
                // An older decision's start or stop: on, off and the profile.
                replayOf(latest, phase, runningProfile)
            }
            SettledBy.System -> replayOf(latest, phase, runningProfile)
                ?.takeIf { replayedForSystem != it.number }
                ?.also { replayedForSystem = it.number }
            // On and off are the person's; the profile the rule's, unless picked by hand.
            SettledBy.Person -> latest.takeIf { otherProfile(phase, runningProfile) }
                ?.copy(mode = ReplayMode.PROFILE)
        }
    }

    // Whether an older decision ([by]) stopped a tunnel that was on ([wasOn])
    // to restart it, and never brought it back: it did not want the VPN off.
    // The latest, leaving the VPN as it is, keeps it on as it was.
    private fun interruptedRestart(phase: RunPhase, wasOn: Boolean, by: Long): Boolean =
        phase == RunPhase.STOPPED && wasOn && wanted[by] != false && wants == null

    // The latest decision as what runs needs it replayed: in full when on or
    // off differs, its profile alone when only that does.
    private fun replayOf(latest: Replay<D>, phase: RunPhase, runningProfile: Long?): Replay<D>? = when {
        differs(phase) -> latest
        otherProfile(phase, runningProfile) -> latest.copy(mode = ReplayMode.PROFILE)
        else -> null
    }

    // A run state the latest decision ([number]) brought about itself is left
    // as it is, and said once when it is not what the decision wants.
    private fun ownOutcome(number: Long, phase: RunPhase): Replay<D>? {
        if (differs(phase) && gaveUp != number) {
            gaveUp = number
            log("network-rules: decision $number did not take; left until the next decision")
        }
        return null
    }

    // Whether what runs in [phase] is not what the latest decision wants.
    // Overridden by hand, on and off are the person's: nothing differs there.
    private fun differs(phase: RunPhase): Boolean = when (wants.takeIf { override == null }) {
        true -> phase == RunPhase.STOPPED && startsItself
        false -> phase == RunPhase.RUNNING
        null -> false
    }

    // Whether the tunnel runs on another profile than the one the latest
    // decision picks, whether it wants the VPN on or leaves it as it is, or the
    // person turned it on or off by hand: on and off stay as they are, the
    // profile is switched. A profile picked by hand stays.
    private fun otherProfile(phase: RunPhase, running: Long?): Boolean {
        val wanted = profile
        return (wants != false || override != null) && override != ManualOverride.PROFILE &&
            phase == RunPhase.RUNNING && wanted != null && running != null && running != wanted
    }

    // The change by hand that holds on this network now, if any.
    private var override: ManualOverride? = null

    @Synchronized
    fun overridden(override: ManualOverride?) {
        this.override = override
    }

    // Whether decision [number] is still the latest: a replay checks it again
    // right before each step it takes.
    @Synchronized
    fun isLatest(number: Long): Boolean = latest?.number == number

    private companion object {
        const val KEPT = 16
    }
}
