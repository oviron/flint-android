package io.github.oviron.flint.common

// Who asked for a start or a stop; the run state it ends in carries it. Only
// the person's own requests (the app, the tile) and a revoke are a change by hand.
sealed interface RunCause {
    // A network rule, acting on the engine's decision number [decision].
    data class Engine(val decision: Long) : RunCause

    // The app: its screen, shortcuts and notification.
    data object User : RunCause

    data object Tile : RunCause

    // Disconnect in Android's VPN dialog, or another VPN app taking over: an
    // explicit off, the person's (or that app's), not one to undo.
    data object Revoke : RunCause

    // A sync with :remote found the tunnel gone, without knowing why: a revoke
    // whose report is still on its way, or a death, which has its own recovery.
    // Not a stop to undo, nor a change by hand.
    data object FoundGone : RunCause

    // Android or Flint itself: a boot, Always-on VPN, a service the system took
    // down, a crash and its recovery, or the state read back from :remote.
    data object System : RunCause
}

// Whether a revoke :remote reports for the run that started at [session] ends
// the person's tunnel: the run up now ([runTime]), or the one a sync with
// :remote just found gone ([ended]), as the sync can come first.
fun revokeEnds(session: Long, runTime: Long, ended: Long): Boolean =
    session != 0L && (session == runTime || session == ended)

// Requests handed to Dart come back as Dart's own starts and stops. Each one
// handed over has a number Dart echoes with its call, so the call carries that
// request's cause and no other. A call without a number, or with one never
// handed over (Dart numbers its own calls below zero), is the person's in the app.
class HandedOver {
    // [ways]: the calls the request still expects, true for a start. A rebuild's
    // calls come after a debounce of Dart's, out of turn with the plain requests.
    private class Request(val cause: RunCause, val ways: MutableList<Boolean>, val inTurn: Boolean)

    private val requests = linkedMapOf<Long, Request>()
    private var next = 0L

    @Synchronized
    fun handOver(start: Boolean, cause: RunCause): Long = add(Request(cause, mutableListOf(start), inTurn = true))

    // A profile switch Dart may carry out with a stop and a start of its own.
    @Synchronized
    fun handOverRebuild(cause: RunCause): Long = add(Request(cause, mutableListOf(false, true), inTurn = false))

    // Dart runs the plain requests in the order they were handed over, so when it
    // carries one out, a plain one before it still here is one Dart ran nothing
    // for; one after it is still to come. A rebuild's call says nothing of them.
    @Synchronized
    fun claim(request: Long?, start: Boolean): RunCause {
        if (request == null) return RunCause.User
        val handed = requests[request]?.takeIf { it.ways.remove(start) } ?: return RunCause.User
        if (handed.ways.isEmpty()) requests.remove(request)
        if (handed.inTurn) requests.entries.removeAll { it.key < request && it.value.inTurn }
        return handed.cause
    }

    @Synchronized
    fun clear() {
        requests.clear()
    }

    // A request Dart never answers, a rebuild it had no need of, say, is let go
    // of once [KEPT] newer ones are waiting.
    private fun add(request: Request): Long = (++next).also {
        requests[it] = request
        if (requests.size > KEPT) requests.remove(requests.keys.first())
    }

    companion object {
        const val KEPT = 32
    }
}
