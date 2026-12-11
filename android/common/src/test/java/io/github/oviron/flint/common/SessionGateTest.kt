package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.Collections
import java.util.concurrent.CountDownLatch
import java.util.concurrent.atomic.AtomicBoolean

// :remote runs a core call only for a session the app has not ended: a call
// that left the app before its restart's unbind, and arrives after it, must
// not reach the core the restart brought back (a late stopListener would
// close the listeners just restarted).
class SessionGateTest {
    private val gate = SessionGate()
    private val core = Collections.synchronizedList(mutableListOf<String>())

    private fun call(session: Long, what: String) = gate.runIfCurrent(session) { core += what }

    @Test
    fun `calls of the current session reach the core`() {
        call(10, "setupConfig")
        call(10, "getProxies")
        assertEquals(listOf("setupConfig", "getProxies"), core)
    }

    @Test
    fun `a late call of an ended session never reaches the core`() {
        gate.end(10)
        assertNull(call(10, "stopListener"))
        call(11, "startListener")
        assertNull(call(10, "stopListener"))
        assertEquals(listOf("startListener"), core)
    }

    // endSession is one-way: the new session's first (synchronous) call can
    // arrive before the old session's end. That call ends the old session
    // itself, so a late call of it is refused whatever the order.
    @Test
    fun `a call of a newer session ends every older one`() {
        call(11, "initClash")
        assertNull(call(10, "stopListener"))
        gate.end(10) // the old end, arriving last
        call(11, "startListener")
        assertEquals(listOf("initClash", "startListener"), core)
    }

    // An app process started afresh numbers above the old one: its calls run.
    @Test
    fun `a restarted app process's calls pass`() {
        call(10, "a")
        gate.end(10)
        call(5_000, "b")
        call(5_000, "c")
        assertEquals(listOf("a", "b", "c"), core)
    }

    // The end of an old session arriving late does not end a newer one.
    @Test
    fun `ending an older session ends nothing newer`() {
        gate.end(20)
        gate.end(10)
        call(21, "a")
        assertNull(call(20, "b"))
        assertEquals(listOf("a"), core)
    }

    // The check and the call are one step: an end never lands between them.
    @Test
    fun `an end waits for a call under way, and a call after it does not run`() {
        val inside = CountDownLatch(1)
        val release = CountDownLatch(1)
        val ran = AtomicBoolean()
        val caller = Thread { gate.runIfCurrent(5) { inside.countDown(); release.await(); ran.set(true) } }
        caller.start()
        inside.await()
        val ender = Thread { gate.end(5) }
        ender.start()
        ender.join(200)
        assertTrue("the end ran inside the call", ender.isAlive)
        release.countDown()
        caller.join()
        ender.join()
        assertTrue(ran.get())
        assertNull(call(5, "late"))
    }

    // Sessions outlive the app's process: a new process numbers above the old
    // one, so :remote, which keeps running, does not take its calls for stale.
    @Test
    fun `each new session numbers above the last, whatever the clock`() {
        var now = 100L
        val sessions = SessionClock { now }
        val first = sessions.current
        now = 50 // the clock gives less
        val second = sessions.next()
        now = 1_000
        val third = sessions.next()
        assertTrue(first < second)
        assertTrue(second < third)
        assertEquals(1_000L, third)
        assertEquals(third, sessions.current)
    }
}
