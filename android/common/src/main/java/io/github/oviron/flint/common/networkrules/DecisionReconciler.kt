package io.github.oviron.flint.common.networkrules

// Where the tunnel is, as a run state the engine hears of.
enum class RunPhase { PENDING, RUNNING, STOPPED }

// The engine acts on a decision when it makes it, from the run state it sees
// then; its starts and stops complete later, after decisions made meanwhile (a
// stop queued in the app while the tunnel still runs, a start refused while an
// older one winds down). So each time a run state the engine brought about
// settles, the latest decision is held against what runs, and the difference
// carried out: level, not edge. A start of the latest decision that did not
// come up is not tried again until the decision, or the network, changes.
class DecisionReconciler {
    // The latest decision's number: what [settled] asks for is carried out
    // under it.
    @get:Synchronized
    var latest: Long? = null
        private set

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
    fun decided(number: Long, wants: Boolean?, startsItself: Boolean = true) {
        if ((latest ?: Long.MIN_VALUE) > number) return
        latest = number
        this.wants = wants
        this.startsItself = startsItself
    }

    // The run state is [phase] now, brought about by the engine's decision [by]
    // (RunCause.Engine), or by anyone else (null), which is left to the manual
    // override. Returns what the latest decision still needs, or null.
    @Synchronized
    fun settled(phase: RunPhase, by: Long?): NetworkDecision? {
        if (by == null) return null
        if (phase == RunPhase.PENDING) {
            began = by
            return null
        }
        val running = phase == RunPhase.RUNNING
        return when (wants) {
            true -> NetworkDecision.START.takeIf { !running && startsItself && began != latest }
            false -> NetworkDecision.STOP.takeIf { running }
            null -> null
        }
    }
}
