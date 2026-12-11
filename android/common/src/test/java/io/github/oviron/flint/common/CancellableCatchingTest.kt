package io.github.oviron.flint.common

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

// A coroutine that is cancelled stops; it does not carry on with its own
// cancellation taken for the failure of what it was doing.
class CancellableCatchingTest {
    @Test
    fun `answers and failures are caught as runCatching does`() {
        assertEquals(1, runCatchingCancellable { 1 }.getOrThrow())
        assertTrue(runCatchingCancellable { error("boom") }.isFailure)
        assertTrue(runCatchingCancellable<Unit> { throw NotImplementedError() }.exceptionOrNull() is NotImplementedError)
    }

    @Test
    fun `a timeout of the block is a failure`() = runBlocking {
        val outcome = runCatchingCancellable { withTimeout(10) { delay(1_000) } }
        assertTrue(outcome.isFailure)
    }

    @Test
    fun `a cancelled caller stops`() = runBlocking {
        var carriedOn = false
        val started = CompletableDeferred<Unit>()
        val job = launch(start = CoroutineStart.UNDISPATCHED) {
            runCatchingCancellable {
                started.complete(Unit)
                awaitCancellation()
            }
            carriedOn = true
        }
        started.await()
        job.cancel()
        job.join()
        assertFalse(carriedOn)
    }

    // useBound waits for a service; a caller cancelled while it waits stops there.
    @Test
    fun `a caller cancelled while it waits for a service stops`() = runBlocking {
        var carriedOn = false
        val state = MutableStateFlow<Pair<String?, String>?>(null)
        val job = launch(start = CoroutineStart.UNDISPATCHED) {
            useBound(state, 10_000) { it }
            carriedOn = true
        }
        job.cancel()
        job.join()
        assertFalse(carriedOn)
    }
}
