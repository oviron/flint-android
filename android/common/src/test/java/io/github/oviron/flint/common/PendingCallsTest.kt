package io.github.oviron.flint.common

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class PendingCallsTest {
    @Test
    fun failAllCompletesEveryPendingCallWithNullOnce() {
        val calls = PendingCalls<String>()
        val results = mutableListOf<Pair<String, String?>>()
        calls.register { results += "a" to it }
        calls.register { results += "b" to it }

        calls.failAll()
        calls.failAll()

        assertEquals(setOf("a" to null, "b" to null), results.toSet())
        assertEquals(2, results.size)
    }

    @Test
    fun completedCallIsNotFailedAndLateResultIsDropped() {
        val calls = PendingCalls<String>()
        val results = mutableListOf<Pair<String, String?>>()
        val done = calls.register { results += "done" to it }
        val dead = calls.register { results += "dead" to it }

        done("ok")
        calls.failAll()
        dead("late")
        done("again")

        assertEquals(listOf("done" to "ok", "dead" to null), results)
    }

    @Test
    fun registryKeepsWorkingAfterFailAll() {
        val calls = PendingCalls<String>()
        calls.register {}
        calls.failAll()
        val results = mutableListOf<String?>()

        val next = calls.register { results += it }
        next("fresh")

        assertEquals(listOf<String?>("fresh"), results)
    }

    // A call failed by a shutdown while it waited for :remote's binder: Dart has
    // its answer, so the command must not reach the core bound afterwards.
    @Test
    fun aCallFailedBeforeItIsSentIsNeverSent() = runBlocking {
        val calls = PendingCalls<String>()
        val answers = mutableListOf<String?>()
        val sent = mutableListOf<String>()
        val bound = CompletableDeferred<Unit>()
        val call = calls.register { answers += it }
        val dispatch = launch(start = CoroutineStart.UNDISPATCHED) {
            bound.await() // useService waiting for a binder
            call.sendIfOpen { sent += "setupConfig" }
        }

        calls.failAll() // the app's shutdown unbinds
        bound.complete(Unit) // the next bind, to a new core
        dispatch.join()

        assertEquals(emptyList<String>(), sent)
        assertEquals(listOf<String?>(null), answers)
    }

    @Test
    fun anOpenCallIsSentOnce() {
        val calls = PendingCalls<String>()
        val call = calls.register {}
        val sent = mutableListOf<String>()
        assertTrue(call.sendIfOpen { sent += "a" })
        call("reply")
        assertFalse(call.sendIfOpen { sent += "b" })
        assertEquals(listOf("a"), sent)
    }

    // A send that claimed its call before the fail goes out on the binder it
    // already holds (the connection of that moment, never one bound later);
    // one that comes after the fail does not go at all. Each send is decided
    // by its claim, whatever the race.
    @Test
    fun aFailRacingASendDecidesByTheClaim() {
        repeat(500) {
            val calls = PendingCalls<String>()
            val sent = java.util.concurrent.atomic.AtomicInteger()
            val call = calls.register {}
            val claimed = java.util.concurrent.atomic.AtomicBoolean()
            val sender = Thread { claimed.set(call.sendIfOpen { sent.incrementAndGet() }) }
            sender.start()
            calls.failAll()
            sender.join()
            assertEquals(if (claimed.get()) 1 else 0, sent.get())
            assertFalse(call.sendIfOpen { sent.incrementAndGet() })
        }
    }

    // :remote hanging in a transaction must not hang the shutdown that fails
    // the calls, which runs on the main thread.
    @Test
    fun failAllDoesNotWaitForASendThatHangs() {
        val calls = PendingCalls<String>()
        val answers = java.util.Collections.synchronizedList(mutableListOf<String?>())
        val call = calls.register { answers += it }
        val inside = java.util.concurrent.CountDownLatch(1)
        val release = java.util.concurrent.CountDownLatch(1)
        val sender = Thread { call.sendIfOpen { inside.countDown(); release.await() } }
        sender.start()
        assertTrue(inside.await(5, java.util.concurrent.TimeUnit.SECONDS))

        val failer = Thread { calls.failAll() }
        failer.start()
        failer.join(1_000)
        val returned = !failer.isAlive

        release.countDown()
        sender.join()
        failer.join()
        assertTrue("failAll waited for the binder call", returned)
        assertEquals(listOf<String?>(null), answers)
    }
}
