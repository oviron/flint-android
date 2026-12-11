package io.github.oviron.flint.common

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.cancel
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Test

// The main process's log lines go to :remote's log one at a time, in order,
// at most a bounded backlog of them; none wait for :remote to come up.
@OptIn(ExperimentalCoroutinesApi::class)
class LogForwarderTest {
    private val sent = mutableListOf<String>()
    private var connected = true

    private fun TestScope.forwarder(capacity: Int = 4, send: suspend (String) -> Unit = { sent += it }) =
        LogForwarder(backgroundScope, { connected }, capacity, send)

    @Test
    fun `lines go in order while connected`() = runTest(UnconfinedTestDispatcher()) {
        val logs = forwarder()
        logs.offer("a")
        logs.offer("b")
        runCurrent()
        assertEquals(listOf("a", "b"), sent)
    }

    // Not bound yet: dropped at once, not a coroutine waiting for a bind each.
    @Test
    fun `lines while not connected are dropped`() = runTest(UnconfinedTestDispatcher()) {
        val logs = forwarder()
        connected = false
        logs.offer("lost")
        connected = true
        logs.offer("kept")
        runCurrent()
        assertEquals(listOf("kept"), sent)
    }

    // A slow :remote keeps the newest lines, never an unbounded queue.
    @Test
    fun `a backlog past its bound drops the oldest`() = runTest(UnconfinedTestDispatcher()) {
        val gate = CompletableDeferred<Unit>()
        val logs = forwarder(capacity = 2) { gate.await(); sent += it }
        for (line in listOf("first", "2", "3", "4", "5")) logs.offer(line)
        gate.complete(Unit)
        runCurrent()
        assertEquals(listOf("first", "4", "5"), sent)
    }

    @Test
    fun `a failed send loses that line only`() = runTest(UnconfinedTestDispatcher()) {
        val logs = forwarder { if (it == "bad") error("no") else sent += it }
        logs.offer("bad")
        logs.offer("good")
        runCurrent()
        assertEquals(listOf("good"), sent)
    }

    @Test
    fun `nothing is sent once its scope ends`() = runTest(UnconfinedTestDispatcher()) {
        val scope = TestScope(testScheduler)
        val logs = LogForwarder(scope, { true }, 4) { sent += it }
        scope.cancel()
        logs.offer("late")
        runCurrent()
        assertEquals(emptyList<String>(), sent)
    }
}
