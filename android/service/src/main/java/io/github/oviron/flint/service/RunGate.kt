package io.github.oviron.flint.service

// Orders a service's start with its teardown. A start opens a run and does each
// step that brings something up (modules, the tunnel on the core) through
// [whileOpen]; a stop or a revoke, from any thread, closes the run and tears
// down under the same lock. So a teardown never lands in the middle of a step,
// a step after the teardown does not run (the start aborts), and the teardown
// runs once per run however many ask for it.
class RunGate {
    private val lock = Any()
    private var run = 0L
    private var open = false

    // Fresh, nothing was torn down yet: the first close does it.
    private var closed = false

    fun open(): Long = synchronized(lock) {
        run++
        open = true
        closed = false
        run
    }

    // [step] if [run] is still the open one; null when it was closed, and [step] did not run.
    fun <T> whileOpen(run: Long, step: () -> T): T? = synchronized(lock) {
        if (open && run == this.run) step() else null
    }

    // Tears down the run, once. False when it was torn down already.
    fun close(tearDown: () -> Unit): Boolean = synchronized(lock) {
        if (closed) return false
        closed = true
        open = false
        tearDown()
        true
    }
}

// A start that a stop or revoke closed before it was done.
internal fun revokedDuringStart() = IllegalStateException("stopped while starting")
