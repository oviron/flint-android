package io.github.oviron.flint.common.networkrules

// Where the tunnel is, as a run state the engine hears of.
enum class RunPhase { PENDING, RUNNING, STOPPED }

// The decision numbered [number] to act on again, as it was first: [decision]
// carries what that needs (its profile, staged or switched to).
data class Replay<D>(val number: Long, val decision: D)

// The engine acts on a decision when it makes it, from the run state it sees
// then; its starts and stops complete later, after decisions made meanwhile (a
// stop queued in the app while the tunnel still runs, a start refused while an
// older one winds down). So each time a run state the engine brought about
// settles, the latest decision is held against what runs, and when they differ
// the decision is replayed through the same path as the first time, never a
// bare start that would come up on another profile: level, not edge. A start
// of the latest decision that did not come up is not tried again until the
// decision, or the network, changes.
class DecisionReconciler<D> {
    private var latest: Replay<D>? = null

    // What the latest decision wants: on, off, or nothing (leave as is, or the
    // person overrides the rules).
    private var wants: Boolean? = null

    // Whether the engine starts it itself: not a start held back for a profile
    // the app could not build, nor one a profile switch carries in the app.
    private var startsItself = false

    // The last decision whose start or stop began (a run state with its cause).
    private var began: Long? = null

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
        if (by == null) return null
        if (phase == RunPhase.PENDING) {
            began = by
            return null
        }
        val latest = latest ?: return null
        val running = phase == RunPhase.RUNNING
        val differs = when (wants) {
            true -> !running && startsItself && began != latest.number
            false -> running
            null -> false
        }
        return latest.takeIf { differs }
    }
}
