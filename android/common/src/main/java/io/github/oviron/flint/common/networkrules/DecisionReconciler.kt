package io.github.oviron.flint.common.networkrules

// Where the tunnel is, as a run state the engine hears of.
enum class RunPhase { PENDING, RUNNING, STOPPED }

// The decision numbered [number] to act on again, as it was first: [decision]
// carries what that needs (its profile, staged or switched to).
data class Replay<D>(val number: Long, val decision: D)

// A decision as it is acted on, and replayed: what it resolved to, and the
// profile the mirror showed when it was made ([active]).
data class Decided(val resolution: NetworkResolution, val active: Long?)

// What a settle leads to (afterSettle).
sealed interface AfterSettle {
    data object None : AfterSettle

    // The person picked a profile since the decision: it overrides the rules here.
    data object PickedByHand : AfterSettle

    // Replay decision [number] with [active] the profile the mirror shows now.
    data class Act(val number: Long, val decided: Decided, val active: Long?) : AfterSettle
}

// What [replay], chosen on a settle, comes to: nothing while the rules are
// [overridden] on this network; a pick by hand when the person chose another
// profile since the decision (the app wrote it to the mirror, [active]) that
// the engine did not hand over ([engine]), which a replay would switch back;
// else the replay.
fun afterSettle(replay: Replay<Decided>?, overridden: Boolean, active: Long?, engine: EngineProfile?): AfterSettle =
    when {
        replay == null || overridden -> AfterSettle.None
        pickedSince(replay.decision.active, active, engine) -> AfterSettle.PickedByHand
        else -> AfterSettle.Act(replay.number, replay.decision, active)
    }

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
// would come up on another profile: level, not edge. Bounded: a run state the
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

    // Decisions are numbered in the order made; one told late changes nothing.
    @Synchronized
    fun decided(number: Long, wants: Boolean?, decision: D, startsItself: Boolean = true, profile: Long? = null) {
        if ((latest?.number ?: Long.MIN_VALUE) > number) return
        latest = Replay(number, decision)
        this.wants = wants
        this.startsItself = startsItself
        this.profile = profile
    }

    // The run state is [phase] now, brought about [by] whom, with
    // [runningProfile] the profile the core runs. Returns the latest decision
    // when what runs is not what it wants, or null.
    @Synchronized
    fun settled(phase: RunPhase, by: SettledBy, runningProfile: Long? = null): Replay<D>? {
        val latest = latest?.takeIf { phase != RunPhase.PENDING && by != SettledBy.Person } ?: return null
        return when (by) {
            // Its own outcome, PENDING between heard or not: once is enough.
            is SettledBy.Engine -> if (by.decision == latest.number) {
                ownOutcome(latest.number, phase)
            } else {
                // An older decision's start or stop: on, off and the profile.
                latest.takeIf { differs(phase) || otherProfile(phase, runningProfile) }
            }
            SettledBy.System -> latest.takeIf {
                (differs(phase) || otherProfile(phase, runningProfile)) && replayedForSystem != it.number
            }?.also { replayedForSystem = it.number }
            SettledBy.Person -> null
        }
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
    private fun differs(phase: RunPhase): Boolean = when (wants) {
        true -> phase == RunPhase.STOPPED && startsItself
        false -> phase == RunPhase.RUNNING
        null -> false
    }

    // Whether the tunnel runs on another profile than the one the latest
    // decision picks, whether it wants the VPN on or leaves it as it is: on and
    // off stay as they are, the profile is switched.
    private fun otherProfile(phase: RunPhase, running: Long?): Boolean {
        val wanted = profile
        return wants != false && phase == RunPhase.RUNNING &&
            wanted != null && running != null && running != wanted
    }

    // Whether decision [number] is still the latest: a replay checks it again
    // right before each step it takes.
    @Synchronized
    fun isLatest(number: Long): Boolean = latest?.number == number
}
