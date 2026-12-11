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

// The engine acts on a decision when it makes it, from the run state it sees
// then; its starts and stops complete later, after decisions made meanwhile (a
// stop queued in the app while the tunnel still runs, a start refused while an
// older one winds down). So each time a run state the engine brought about
// settles, the latest decision is held against what runs, and when they differ
// the decision is replayed through the same path as the first time, never a
// bare start that would come up on another profile: level, not edge. A start
// or stop of the latest decision that began and did not take is not tried
// again until the decision, or the network, changes.
class DecisionReconciler<D>(private val log: (String) -> Unit = {}) {
    private var latest: Replay<D>? = null

    // What the latest decision wants: on, off, or nothing (leave as is, or the
    // person overrides the rules).
    private var wants: Boolean? = null

    // Whether the engine starts it itself: not a start held back for a profile
    // the app could not build, nor one a profile switch carries in the app.
    private var startsItself = false

    // The last decision whose start or stop began (a run state with its cause).
    private var began: Long? = null

    // The decision whose start or stop was last given up on, said in the log.
    private var gaveUp: Long? = null

    // Decisions are numbered in the order made; one told late changes nothing.
    @Synchronized
    fun decided(number: Long, wants: Boolean?, decision: D, startsItself: Boolean = true) {
        if ((latest?.number ?: Long.MIN_VALUE) > number) return
        latest = Replay(number, decision)
        this.wants = wants
        this.startsItself = startsItself
    }

    // The run state is [phase] now, brought about by the engine's decision [by]
    // (RunCause.Engine), or by anyone else (null), which is left to the manual
    // override. Returns the latest decision when what runs is not what it
    // wants, or null.
    @Synchronized
    fun settled(phase: RunPhase, by: Long?): Replay<D>? {
        if (by != null && phase == RunPhase.PENDING) began = by
        val latest = latest?.takeIf { by != null && phase != RunPhase.PENDING && differs(phase) }
            ?: return null
        // Its own start or stop began and left this: :remote did not confirm a
        // stop, or the start did not come up. Once is enough, and said once.
        val tookAlready = began == latest.number
        if (tookAlready && gaveUp != latest.number) {
            gaveUp = latest.number
            log("network-rules: decision ${latest.number} did not take; left until the next decision")
        }
        return latest.takeUnless { tookAlready }
    }

    // Whether what runs in [phase] is not what the latest decision wants.
    private fun differs(phase: RunPhase): Boolean = when (wants) {
        true -> phase == RunPhase.STOPPED && startsItself
        false -> phase == RunPhase.RUNNING
        null -> false
    }

    // Whether decision [number] is still the latest: a replay checks it again
    // right before each step it takes.
    @Synchronized
    fun isLatest(number: Long): Boolean = latest?.number == number
}
