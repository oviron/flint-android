package io.github.oviron.flint.common

import android.os.IBinder
import android.os.IInterface
import android.os.Parcel
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.async
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.FileDescriptor

class BinderAnswerTest {
    // A binder whose process can be made to die.
    private class FakeBinder(private val alive: Boolean = true) : IBinder {
        var recipient: IBinder.DeathRecipient? = null

        fun die() = recipient?.binderDied()

        override fun linkToDeath(recipient: IBinder.DeathRecipient, flags: Int) {
            check(alive) { "dead" }
            this.recipient = recipient
        }

        override fun unlinkToDeath(recipient: IBinder.DeathRecipient, flags: Int): Boolean {
            val linked = this.recipient === recipient
            this.recipient = null
            return linked
        }

        override fun getInterfaceDescriptor(): String = "fake"
        override fun pingBinder(): Boolean = alive
        override fun isBinderAlive(): Boolean = alive
        override fun queryLocalInterface(descriptor: String): IInterface? = null
        override fun dump(fd: FileDescriptor, args: Array<out String>?) = Unit
        override fun dumpAsync(fd: FileDescriptor, args: Array<out String>?) = Unit
        override fun transact(code: Int, data: Parcel, reply: Parcel?, flags: Int): Boolean = false
    }

    @Test
    fun answerIsReturnedAndTheDeathWatchIsDropped() = runBlocking {
        val binder = FakeBinder()

        val answer = binder.awaitAnswer<Long> { it(42L) }

        assertEquals(42L, answer)
        assertEquals(null, binder.recipient)
    }

    @Test
    fun deathBeforeTheAnswerFailsAtOnce() = runBlocking {
        val binder = FakeBinder()
        val sent = CompletableDeferred<Unit>()

        val waiting = async { runCatching { binder.awaitAnswer<Long> { sent.complete(Unit) } } }
        sent.await()
        binder.die()

        val outcome = withTimeout(1_000) { waiting.await() }
        assertTrue(outcome.exceptionOrNull() is ProcessDiedException)
    }

    @Test
    fun deadProcessFailsWithoutSending() = runBlocking {
        var sent = false

        val outcome = runCatching { FakeBinder(alive = false).awaitAnswer<Long> { sent = true } }

        assertTrue(outcome.exceptionOrNull() is ProcessDiedException)
        assertEquals(false, sent)
    }

    @Test
    fun failureToSendIsPassedOn() = runBlocking {
        val binder = FakeBinder()

        val outcome = runCatching { binder.awaitAnswer<Long> { error("transact failed") } }

        assertEquals("transact failed", outcome.exceptionOrNull()?.message)
        assertEquals(null, binder.recipient)
    }

    @Test
    fun deathRacingTheAnswerResumesOnce() = runBlocking {
        val binder = FakeBinder()

        // The answer arrives, then the death notification already in flight fires.
        val answer = binder.awaitAnswer<Long> { reply ->
            val death = binder.recipient!!
            reply(7L)
            death.binderDied()
        }

        assertEquals(7L, answer)
    }

    @Test
    fun deathDuringAFailedSendResumesOnce() = runBlocking {
        val binder = FakeBinder()

        // The process dies inside send, which then throws for the same death.
        val outcome = runCatching {
            binder.awaitAnswer<Long> {
                binder.recipient!!.binderDied()
                error("DeadObjectException")
            }
        }

        assertTrue(outcome.isFailure)
    }

    @Test
    fun timeoutDropsTheDeathWatchAndALateAnswerIsIgnored() = runBlocking {
        val binder = FakeBinder()
        var late: ((Long) -> Unit)? = null

        val outcome = runCatching {
            withTimeout(50) { binder.awaitAnswer<Long> { late = it } }
        }
        late!!(1L)

        assertTrue(outcome.isFailure)
        assertEquals(null, binder.recipient)
    }
}

