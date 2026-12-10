package io.github.oviron.flint.common

import android.os.IBinder
import kotlinx.coroutines.suspendCancellableCoroutine
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException

// Waits for the one answer [send] asks of the process behind this binder. Its
// death fails the wait at once: an answer it did not send by then never comes,
// and a caller waiting out its timeout holds up whatever queues behind it.
// The answer, the death and a failed send can race; only the first one counts.
suspend fun <T> IBinder.awaitAnswer(send: (answer: (T) -> Unit) -> Unit): T =
    suspendCancellableCoroutine { continuation ->
        val done = AtomicBoolean(false)
        lateinit var death: IBinder.DeathRecipient
        fun finish(result: Result<T>) {
            if (!done.compareAndSet(false, true)) return
            runCatching { unlinkToDeath(death, 0) }
            if (continuation.isActive) {
                result.fold({ continuation.resume(it) }, { continuation.resumeWithException(it) })
            }
        }
        death = IBinder.DeathRecipient {
            finish(Result.failure(ProcessDiedException("the process died before it answered")))
        }
        if (runCatching { linkToDeath(death, 0) }.isFailure) {
            done.set(true)
            continuation.resumeWithException(ProcessDiedException("the process is gone"))
            return@suspendCancellableCoroutine
        }
        continuation.invokeOnCancellation {
            if (done.compareAndSet(false, true)) runCatching { unlinkToDeath(death, 0) }
        }
        try {
            send { value -> finish(Result.success(value)) }
        } catch (e: Exception) {
            finish(Result.failure(e))
        }
    }

// The process behind the binder died, or was gone, before it answered: whatever it
// ran is over, unlike a wait that only ran out of time.
class ProcessDiedException(message: String) : IllegalStateException(message)
