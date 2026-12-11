package io.github.oviron.flint.common

import java.util.concurrent.atomic.AtomicLong

// :remote's side of the app's sessions. The app numbers each of its
// connections (SessionClock) and ends one when it unbinds; every core call
// carries the number of the session it was asked in. A call of an ended
// session is not run: it left the app before the unbind, the app already
// answered it as unanswered, and since a regular restart keeps :remote and
// its core, it would land in the core the restart set up again. The check
// and the call are one step under the lock, so an end never comes between.
class SessionGate {
    private val lock = Any()

    // Every session up to this one is over.
    private var ended = 0L

    fun end(session: Long) = synchronized(lock) {
        if (session > ended) ended = session
    }

    // [call] if [session] is not over; null, and [call] not run, if it is.
    fun <T> runIfCurrent(session: Long, call: () -> T): T? = synchronized(lock) {
        if (session > ended) call() else null
    }
}

// The app's session numbers. Each is above the one before and above any an
// earlier process of the app used, as they come from a clock that counts from
// boot ([now], SystemClock.elapsedRealtimeNanos); :remote outlives the app's
// process and remembers which sessions ended.
class SessionClock(private val now: () -> Long) {
    private val session = AtomicLong(now())

    val current: Long get() = session.get()

    // Ends the current session's numbering: the next is above it and now.
    fun next(): Long = session.updateAndGet { maxOf(it + 1, now()) }
}
