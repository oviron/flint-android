package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import java.util.Collections
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

// Core events reach the app in chunks, each event's in order, events at once
// on any binder thread.
class ChunkAssemblerTest {
    private val assembler = ChunkAssembler()

    @Test
    fun `an event is whole at its last chunk`() {
        assertNull(assembler.add("a", "hel".toByteArray(), last = false))
        assertEquals("hello", assembler.add("a", "lo".toByteArray(), last = true)!!.formatString())
        // Its parts are let go: the same id starts afresh.
        assertEquals("x", assembler.add("a", "x".toByteArray(), last = true)!!.formatString())
    }

    @Test
    fun `interleaved events from many threads each come out whole`() {
        val events = 200
        val whole = Collections.synchronizedList(mutableListOf<String>())
        val pool = Executors.newFixedThreadPool(8)
        for (i in 0 until events) {
            pool.execute {
                val id = "event-$i"
                for (part in 0 until 5) {
                    assembler.add(id, "$i.$part;".toByteArray(), last = part == 4)?.let { whole += it.formatString() }
                }
            }
        }
        pool.shutdown()
        pool.awaitTermination(10, TimeUnit.SECONDS)
        assertEquals(
            (0 until events).map { i -> (0 until 5).joinToString("") { "$i.$it;" } }.sorted(),
            whole.sorted(),
        )
    }
}
