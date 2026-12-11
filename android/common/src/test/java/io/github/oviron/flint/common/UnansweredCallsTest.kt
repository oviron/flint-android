package io.github.oviron.flint.common

import android.content.Intent
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

// A Dart call to the core waits for :remote's reply. Whatever ends the link
// first, the call is answered at once, not after Dart's three-minute wait.
class UnansweredCallsTest {
    // The app's regular shutdown unbinds; that runs no disconnect handler.
    @Test
    fun `an unbind fails the calls still waiting`() {
        val calls = PendingCalls<String>()
        val answers = mutableListOf<String?>()
        val delegate = ServiceDelegate<String>(Intent(), onUnbound = calls::failAll) { "service" }
        calls.register { answers += it }

        delegate.unbind()

        assertEquals(listOf<String?>(null), answers)
    }

    @Test
    fun `chunks all sent complete nothing as failed`() = runBlocking {
        val sent = mutableListOf<Boolean>()
        val failures = mutableListOf<String>()
        sendChunks(listOf(ByteArray(1), ByteArray(1)), { _, last -> sent += last }) { failures += it }
        assertEquals(listOf(false, true), sent)
        assertTrue(failures.isEmpty())
    }

    // :remote's scope ends (the service destroyed in a core restart) halfway
    // through a reply: the call at the other end is told, not left waiting.
    @Test
    fun `a send cancelled halfway fails its call`() = runBlocking {
        val failures = mutableListOf<String>()
        val firstSent = CompletableDeferred<Unit>()
        val job = launch(start = CoroutineStart.UNDISPATCHED) {
            sendChunks(listOf(ByteArray(1), ByteArray(1)), { _, last ->
                if (last) CompletableDeferred<Unit>().await() else firstSent.complete(Unit)
            }) { failures += it }
        }
        firstSent.await()
        job.cancel()
        job.join()
        assertEquals(1, failures.size)
    }

    @Test
    fun `a send that throws fails its call`() = runBlocking {
        val failures = mutableListOf<String>()
        sendChunks(listOf(ByteArray(1)), { _, _ -> error("binder gone") }) { failures += it }
        assertTrue(failures.single().contains("binder gone"))
    }
}
