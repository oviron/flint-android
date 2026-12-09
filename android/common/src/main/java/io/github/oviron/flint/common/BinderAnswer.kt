package io.github.oviron.flint.common

import android.os.IBinder
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException

// Waits for the one answer [send] asks of the process behind this binder. Its
// death fails the wait at once: an answer it did not send by then never comes,
// and a caller waiting out its timeout holds up whatever queues behind it.
suspend fun <T> IBinder.awaitAnswer(send: (answer: (T) -> Unit) -> Unit): T =
    suspendCancellableCoroutine { continuation ->
        val death = IBinder.DeathRecipient {
            if (continuation.isActive) {
                continuation.resumeWithException(IllegalStateException("the process died before it answered"))
            }
        }
        val linked = runCatching { linkToDeath(death, 0) }
        if (linked.isFailure) {
            continuation.resumeWithException(IllegalStateException("the process is gone"))
            return@suspendCancellableCoroutine
        }
        continuation.invokeOnCancellation { runCatching { unlinkToDeath(death, 0) } }
        try {
            send { value ->
                runCatching { unlinkToDeath(death, 0) }
                if (continuation.isActive) continuation.resume(value)
            }
        } catch (e: Exception) {
            runCatching { unlinkToDeath(death, 0) }
            if (continuation.isActive) continuation.resumeWithException(e)
        }
    }
