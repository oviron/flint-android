package io.github.oviron.flint.common

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import java.util.concurrent.atomic.AtomicLong

// Start and stop requests run one at a time, in the order they were made, and a stop
// cancels every start requested before it that has not committed yet.
class LifecycleSequencer(private val scope: CoroutineScope) {
    val lock = Mutex()
    private val stops = AtomicLong()

    @Volatile
    private var cancelledBy: RunCause = RunCause.System

    fun startTicket(): Long = stops.get()

    fun isCancelled(ticket: Long): Boolean = ticket != stops.get()

    // [by]: who asked for the stop, which then owns the state a cancelled start
    // ends in; :remote's stops carry none.
    fun cancelStarts(by: RunCause = RunCause.System) {
        cancelledBy = by
        stops.incrementAndGet()
    }

    // Who brought about the state a start with [ticket], asked for by [cause],
    // ends in: the stop that cancelled it, else the start's own cause.
    fun endedBy(ticket: Long, cause: RunCause): RunCause = if (isCancelled(ticket)) cancelledBy else cause

    // Runs up to the first suspension on the caller's thread, so a block that begins with
    // lock.withLock queues on the fair mutex before this returns.
    fun launch(block: suspend CoroutineScope.() -> Unit): Job =
        scope.launch(start = CoroutineStart.UNDISPATCHED, block = block)
}
