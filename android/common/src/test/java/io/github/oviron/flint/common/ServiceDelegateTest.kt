package io.github.oviron.flint.common

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ServiceDelegateTest {
    @Test
    fun nullAnswerOfABoundServiceIsASuccess() = runBlocking {
        // A service's start answers null when it started.
        val state = MutableStateFlow<Pair<String?, String>?>("service" to "")

        val outcome = useBound<String, String?>(state, 1_000) { null }

        assertTrue(outcome.isSuccess)
        assertNull(outcome.getOrThrow())
    }

    @Test
    fun answerOfABoundServiceIsPassedOn() = runBlocking {
        val state = MutableStateFlow<Pair<String?, String>?>("service" to "")

        val outcome = useBound(state, 1_000) { service: String -> "$service: TUN error" }

        assertEquals("service: TUN error", outcome.getOrThrow())
    }

    @Test
    fun unboundServiceFailsWithTheReason() = runBlocking {
        val state = MutableStateFlow<Pair<String?, String>?>(null to "Binder empty")

        val outcome = useBound<String, String?>(state, 1_000) { "never" }

        assertEquals("Binder empty", outcome.exceptionOrNull()?.message)
    }

    @Test
    fun serviceNeverBoundTimesOutAsAFailure() = runBlocking {
        // No binding before the timeout: not an answer, never read as a start.
        val state = MutableStateFlow<Pair<String?, String>?>(null)

        val outcome = useBound<String, String?>(state, 50) { null }

        assertTrue(outcome.isFailure)
    }
}

