package io.github.oviron.flint.common

import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicLong

// Callbacks handed to a remote process never fire if it dies; failAll() completes them.
class PendingCalls<T> {
    private val nextId = AtomicLong()
    private val pending = ConcurrentHashMap<Long, PendingCall<T>>()

    fun register(complete: (T?) -> Unit): PendingCall<T> {
        val id = nextId.incrementAndGet()
        return PendingCall<T>(complete) { pending.remove(id) }.also { pending[id] = it }
    }

    fun failAll() {
        pending.values.toList().forEach { it(null) }
    }
}

// One call: answered once, by its reply or by its failure. A call that waited
// for the binder while it was failed (a shutdown, an unbind) is not sent at
// all once one is bound again: Dart has its answer, and the command would
// reach a core that never was asked. Sending and answering take one lock, so
// a failure never lands between the check and the send.
class PendingCall<T> internal constructor(
    private val complete: (T?) -> Unit,
    private val forget: () -> Unit,
) : (T?) -> Unit {
    private val lock = Any()
    private var done = false

    override fun invoke(value: T?) {
        synchronized(lock) {
            if (done) return
            done = true
        }
        forget()
        complete(value)
    }

    // Runs [send] while the call is not answered yet; false when it was.
    fun sendIfOpen(send: () -> Unit): Boolean = synchronized(lock) {
        if (done) return false
        send()
        true
    }
}
