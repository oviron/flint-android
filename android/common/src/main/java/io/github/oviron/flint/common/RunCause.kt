package io.github.oviron.flint.common

// Who asked for a start or a stop; the run state it ends in carries it. Only
// the network rules engine's own requests are not a change by hand.
sealed interface RunCause {
    // A network rule, acting on the engine's decision number [decision].
    data class Engine(val decision: Long) : RunCause

    // The app: its screen, shortcuts and notification.
    data object User : RunCause

    data object Tile : RunCause

    // Android or Flint itself: a boot, Always-on VPN, a revoke, a recovery, or
    // the state read back from :remote.
    data object System : RunCause
}

// A request handed to Dart comes back as Dart's own start or stop, which does
// not say who asked. Dart's next call in the same direction carries the cause
// of the request handed over; a call the other way is the person's in the app,
// and drops it. A request Dart runs nothing for (the tunnel was that way
// already) waits for Dart's next call, or a newer request, in its place.
class HandedOver {
    private var pending: Pair<Boolean, RunCause>? = null

    @Synchronized
    fun handOver(start: Boolean, cause: RunCause) {
        pending = start to cause
    }

    @Synchronized
    fun claim(start: Boolean): RunCause {
        val handed = pending
        pending = null
        return handed?.takeIf { it.first == start }?.second ?: RunCause.User
    }

    @Synchronized
    fun clear() {
        pending = null
    }
}
