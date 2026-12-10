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
    fun `an engine start Dart ran nothing for is not passed to the person's next start`() {
        val handedOver = HandedOver()
        // Dart found the port taken and ran nothing for the engine; the tunnel
        // stays down, so nothing settles.
        handedOver.handOver(start = true, cause = engine)
        // The port frees up and the person starts the tunnel in the app.
        assertEquals(RunCause.User, handedOver.claim(null, start = true))
    }

    @Test
    fun `a number never handed over is the person's`() {
        val handedOver = HandedOver()
        handedOver.handOver(start = false, cause = engine)
        // Dart numbers its own calls apart from the service's.
        assertEquals(RunCause.User, handedOver.claim(-1, start = false))
    }

    @Test
    fun `a request Dart carries out keeps the requests handed over after it`() {
        val handedOver = HandedOver()
        val first = handedOver.handOver(start = true, cause = engine)
        val stop = handedOver.handOver(start = false, cause = RunCause.Tile)
        val again = handedOver.handOver(start = true, cause = engine)

        assertEquals(engine, handedOver.claim(first, start = true))
        assertEquals(RunCause.Tile, handedOver.claim(stop, start = false))
        assertEquals(engine, handedOver.claim(again, start = true))
    }

    @Test
    fun `a request Dart carries out lets go of the ones it skipped before it`() {
        val handedOver = HandedOver()
        // Dart ran nothing for it: the tunnel was up already.
        val skipped = handedOver.handOver(start = true, cause = engine)
        val stop = handedOver.handOver(start = false, cause = RunCause.Tile)

        assertEquals(RunCause.Tile, handedOver.claim(stop, start = false))
        assertEquals(RunCause.User, handedOver.claim(skipped, start = true))
    }

    @Test
    fun `a rebuild handed to Dart covers its stop and its start, by request only`() {
        val handedOver = HandedOver()
        val rebuild = handedOver.handOverRebuild(engine)
        val later = handedOver.handOver(start = false, cause = RunCause.Tile)
        // A call that does not name it is not part of it.
        assertEquals(RunCause.User, handedOver.claim(null, start = false))
        assertEquals(engine, handedOver.claim(rebuild, start = false))
        // A later request runs meanwhile: the start that follows, after its
        // debounce, is still the rebuild's.
        assertEquals(RunCause.Tile, handedOver.claim(later, start = false))
        assertEquals(engine, handedOver.claim(rebuild, start = true))
        assertEquals(RunCause.User, handedOver.claim(rebuild, start = true))
    }

    @Test
    fun `a rebuild Dart carries out lets go of no plain request still to come`() {
        val handedOver = HandedOver()
        // Queued in Dart behind what runs now, when the rebuild's stop comes.
        val waiting = handedOver.handOver(start = false, cause = RunCause.Tile)
        val rebuild = handedOver.handOverRebuild(engine)

        assertEquals(engine, handedOver.claim(rebuild, start = false))
        assertEquals(RunCause.Tile, handedOver.claim(waiting, start = false))
    }

    @Test
    fun `requests Dart never answers are let go of past a bound`() {
        val handedOver = HandedOver()
        val first = handedOver.handOverRebuild(engine)
        repeat(HandedOver.KEPT) { handedOver.handOverRebuild(engine) }
        assertEquals(RunCause.User, handedOver.claim(first, start = false))
    }
}
