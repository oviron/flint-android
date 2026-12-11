package io.github.oviron.flint.common

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.TimeoutCancellationException

// runCatching for coroutines: catches what [block] throws, as runCatching does,
// except the cancellation of the coroutine that runs it, which goes on up so
// the coroutine stops instead of carrying on with its own cancellation as a
// failure. A timeout inside [block] (withTimeout) is the block's failure.
inline fun <R> runCatchingCancellable(block: () -> R): Result<R> = try {
    Result.success(block())
} catch (e: TimeoutCancellationException) {
    Result.failure(e)
} catch (e: CancellationException) {
    throw e
} catch (e: Throwable) {
    Result.failure(e)
}
