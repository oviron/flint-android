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
// reach a core that never was asked. The send claims the call under the lock
// and transacts after it, on the binder its caller already holds: a failure
// before the claim stops the send, one after it does not wait for a binder
// call that may hang, and that send goes only to the connection of its claim
// (a dead one throws), never to a core bound after the failure.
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

    // Runs [send] if the call was not answered when it is claimed; false when
    // it was. [send] runs outside the lock.
    fun sendIfOpen(send: () -> Unit): Boolean {
        synchronized(lock) {
            if (done) return false
        }
        send()
        return true
    }
}
