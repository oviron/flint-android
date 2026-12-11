package io.github.oviron.flint.common

import kotlinx.coroutines.CancellationException

// Sends a reply in [chunks], one at a time with [send] (which waits for the
// app's ack). When they do not all go — the sender's scope cancelled, a send
// that throws — [failed] hears why, so the call at the other end is answered
// as failed instead of waiting out its timeout. A cancellation goes on up.
suspend fun sendChunks(
    chunks: List<ByteArray>,
    send: suspend (chunk: ByteArray, last: Boolean) -> Unit,
    failed: (reason: String) -> Unit,
) {
    try {
        for ((index, chunk) in chunks.withIndex()) send(chunk, index == chunks.lastIndex)
    } catch (e: CancellationException) {
        failed("the reply was cut off: :remote is stopping")
        throw e
    } catch (e: Exception) {
        failed("the reply could not be sent: $e")
    }
}
