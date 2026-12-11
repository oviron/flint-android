package io.github.oviron.flint.service

import kotlinx.coroutines.CancellationException
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Test

class StartOrStopTest {
    private class FakeService : IBaseService {
        override var destroyed = false
        override val gate = RunGate()
        var stops = 0

        override suspend fun start(): String? = null

        override fun tearDown() = Unit

        override fun stop() {
            stops++
        }
    }

    private val service = FakeService()

    @Test
    fun `a start that goes through answers null and keeps the service`() {
        assertNull(service.startOrStop {})
        assertEquals(0, service.stops)
    }

    @Test
    fun `a start that fails answers why and stops the service`() {
        assertEquals("no tunnel", service.startOrStop { throw IllegalStateException("no tunnel") })
        assertEquals(1, service.stops)
    }

    @Test
    fun `a failure without a message answers its type`() {
        assertEquals("IllegalStateException", service.startOrStop { throw IllegalStateException() })
    }

    // A cancelled start leaves nothing running, and the cancellation goes on up.
    @Test
    fun `a cancelled start stops the service and stays cancelled`() {
        assertThrows(CancellationException::class.java) {
            service.startOrStop { throw CancellationException("stop wins") }
        }
        assertEquals(1, service.stops)
    }
}
