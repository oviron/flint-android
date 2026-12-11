package io.github.oviron.flint.common

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.channels.BufferOverflow
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.launch

// Sends log lines through [send] one at a time, in order, from one coroutine
// in [scope]. A line offered while not [connected] is dropped at once rather
// than waiting for a bind; a backlog past [capacity] loses its oldest lines.
// A line whose send fails is lost alone. Nothing here logs: a log line about
// forwarding would come back here.
class LogForwarder(
    scope: CoroutineScope,
    private val connected: () -> Boolean,
    capacity: Int,
    private val send: suspend (String) -> Unit,
) {
    private val lines = Channel<String>(capacity, BufferOverflow.DROP_OLDEST)

    init {
        scope.launch {
            for (line in lines) runCatchingCancellable { send(line) }
        }.invokeOnCompletion { lines.close() }
    }

    fun offer(line: String) {
        if (connected()) lines.trySend(line)
    }
}
