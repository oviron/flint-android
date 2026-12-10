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
    fun `a request handed to Dart comes back with its cause`() {
        val handedOver = HandedOver()
        handedOver.handOver(start = true, cause = engine)
        assertEquals(engine, handedOver.claim(start = true))
        // Taken once: Dart's next start is its own, the person in the app.
        assertEquals(RunCause.User, handedOver.claim(start = true))
    }

    @Test
    fun `a tap in the app right after the engine's request is the person's`() {
        val handedOver = HandedOver()
        handedOver.handOver(start = true, cause = engine)
        // Dart ran nothing for the engine (the tunnel was starting already), and the
        // person stops it: the stop is theirs, and drops the engine's request.
        assertEquals(RunCause.User, handedOver.claim(start = false))
        assertEquals(RunCause.User, handedOver.claim(start = true))
    }

    @Test
    fun `a newer request handed over replaces the older`() {
        val handedOver = HandedOver()
        handedOver.handOver(start = true, cause = engine)
        handedOver.handOver(start = false, cause = RunCause.Tile)
        assertEquals(RunCause.Tile, handedOver.claim(start = false))
        handedOver.handOver(start = true, cause = engine)
        handedOver.clear()
        assertEquals(RunCause.User, handedOver.claim(start = true))
    }
}
