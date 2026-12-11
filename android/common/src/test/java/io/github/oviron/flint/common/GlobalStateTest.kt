package io.github.oviron.flint.common

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.Assert.assertTrue
import org.junit.Test

class GlobalStateTest {
    // One failed task of the process-wide scope must not cancel every later one.
    @Test
    fun `a failing task leaves the scope working, and is logged`() = runBlocking {
        val logged = mutableListOf<String>()
        Logger.installRemoteForward { _, _, payload -> synchronized(logged) { logged += payload } }
        try {
            GlobalState.launch { error("boom") }.join()
            val ran = CompletableDeferred<Unit>()
            GlobalState.launch { ran.complete(Unit) }
            withTimeout(5_000) { ran.await() }
            assertTrue(synchronized(logged) { logged.any { "boom" in it } })
        } finally {
            Logger.installRemoteForward { _, _, _ -> }
        }
    }
}
