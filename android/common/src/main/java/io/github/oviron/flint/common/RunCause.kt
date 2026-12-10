package io.github.oviron.flint.common

// Who asked for a start or a stop; the run state it ends in carries it. Only
// the person's own requests (the app, the tile) are a change by hand.
sealed interface RunCause {
    // A network rule, acting on the engine's decision number [decision].
    data class Engine(val decision: Long) : RunCause

    // The app: its screen, shortcuts and notification.
    data object User : RunCause

    data object Tile : RunCause

    // Android or Flint itself: a boot, Always-on VPN, a revoke, a crash and its
    // recovery, or the state read back from :remote.
    data object System : RunCause
}

// Requests handed to Dart come back as Dart's own starts and stops. Each one
// handed over has a number Dart echoes with its call, so the call carries that
// request's cause and no other; a call without one is the person's in the app.
// Until Dart echoes numbers, a call without one takes the oldest request in its
// direction (Dart runs them in order), dropping the older ones it skipped, and a
// request is dropped once the tunnel settles the way it asked, run or not.
class HandedOver {
    // [ways]: the calls the request still expects, true for a start.
    private class Request(val cause: RunCause, val ways: MutableList<Boolean>, val numberedOnly: Boolean)

    private val requests = linkedMapOf<Long, Request>()
    private var next = 0L
    private var echoes = false

    @Synchronized
    fun handOver(start: Boolean, cause: RunCause): Long = add(Request(cause, mutableListOf(start), false))

    // A profile switch Dart may carry out with a stop and a start of its own.
    @Synchronized
    fun handOverRebuild(cause: RunCause): Long = add(Request(cause, mutableListOf(false, true), true))

    @Synchronized
    fun claim(request: Long?, start: Boolean): RunCause = when {
        request != null -> {
            echoes = true
            claimNumbered(request, start)
        }
        echoes -> RunCause.User
        else -> claimInOrder(start)
    }

    private fun claimNumbered(request: Long, start: Boolean): RunCause {
        val handed = requests[request]?.takeIf { it.ways.remove(start) } ?: return RunCause.User
        if (handed.ways.isEmpty()) requests.remove(request)
        return handed.cause
    }

    private fun claimInOrder(start: Boolean): RunCause {
        val match = requests.entries.firstOrNull { !it.value.numberedOnly && start in it.value.ways }
            ?: return RunCause.User
        val skipped = requests.keys.takeWhile { it != match.key }
        skipped.forEach { if (!requests.getValue(it).numberedOnly) requests.remove(it) }
        requests.remove(match.key)
        return match.value.cause
    }

    // The tunnel settled started ([start]) or stopped: a plain request that way is done with.
    @Synchronized
    fun settled(start: Boolean) {
        requests.values.removeAll { !it.numberedOnly && it.ways == listOf(start) }
    }

    @Synchronized
    fun clear() {
        requests.clear()
    }

    private fun add(request: Request): Long = (++next).also { requests[it] = request }
}
