package io.github.oviron.flint.common

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import org.junit.Assert.assertEquals
import org.junit.Test

// Who asked for a start or a stop travels with it, so the run state it ends in
// says who brought it about, however long that took.
class RunCauseTest {
    private val engine = RunCause.Engine(decision = 7)

    @Test
    fun `a start that settles keeps its own cause, however late`() {
        val sequencer = LifecycleSequencer(CoroutineScope(Dispatchers.Default))
        val ticket = sequencer.startTicket()
        // No clock: a start that took minutes is still the engine's.
        assertEquals(engine, sequencer.endedBy(ticket, engine))
    }

    @Test
    fun `a stop that cancels a start owns the state it ends in`() {
        val sequencer = LifecycleSequencer(CoroutineScope(Dispatchers.Default))
        val ticket = sequencer.startTicket()
        sequencer.cancelStarts(RunCause.Tile)
        // The engine's start, cancelled by a tap: the STOP is the tap's.
        assertEquals(RunCause.Tile, sequencer.endedBy(ticket, engine))
        // A start after the stop is its own again.
        assertEquals(engine, sequencer.endedBy(sequencer.startTicket(), engine))
    }

    @Test
    fun `a start and a stop handed to Dart before its first call back each keep their cause`() {
        val handedOver = HandedOver()
        val start = handedOver.handOver(start = true, cause = engine)
        val stop = handedOver.handOver(start = false, cause = RunCause.Tile)

        assertEquals(engine, handedOver.claim(start, start = true))
        assertEquals(RunCause.Tile, handedOver.claim(stop, start = false))
        // Each is taken once: a repeat is Dart's own.
        assertEquals(RunCause.User, handedOver.claim(start, start = true))
    }

    @Test
    fun `without the request echoed, Dart's calls in order still find their own`() {
        val handedOver = HandedOver()
        handedOver.handOver(start = true, cause = engine)
        handedOver.handOver(start = false, cause = RunCause.Tile)

        assertEquals(engine, handedOver.claim(null, start = true))
        assertEquals(RunCause.Tile, handedOver.claim(null, start = false))
    }

    @Test
    fun `an engine start Dart ran nothing for is not passed to the person's next start`() {
        val handedOver = HandedOver()
        // Dart found the tunnel coming up already and ran nothing for the engine.
        handedOver.handOver(start = true, cause = engine)
        handedOver.settled(start = true)
        // :remote dies, then the person starts the tunnel in the app.
        handedOver.settled(start = false)
        assertEquals(RunCause.User, handedOver.claim(null, start = true))
    }

    @Test
    fun `once Dart echoes requests, a call without one is the person's`() {
        val handedOver = HandedOver()
        val first = handedOver.handOver(start = true, cause = engine)
        assertEquals(engine, handedOver.claim(first, start = true))
        handedOver.handOver(start = false, cause = engine)
        // Dart's own stop, not the engine's still waiting.
        assertEquals(RunCause.User, handedOver.claim(null, start = false))
    }

    @Test
    fun `a rebuild handed to Dart covers its stop and its start, by request only`() {
        val handedOver = HandedOver()
        val rebuild = handedOver.handOverRebuild(engine)
        // A call that does not name it is not part of it.
        assertEquals(RunCause.User, handedOver.claim(null, start = false))
        assertEquals(engine, handedOver.claim(rebuild, start = false))
        // The stop settles; the start that follows is still the rebuild's.
        handedOver.settled(start = false)
        assertEquals(engine, handedOver.claim(rebuild, start = true))
        assertEquals(RunCause.User, handedOver.claim(rebuild, start = true))
    }
}
