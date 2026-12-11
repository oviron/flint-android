package io.github.oviron.flint.service

import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test

class EstablishTest {
    private var calls = 0

    private fun <T> counted(answer: () -> T): () -> T = {
        calls++
        answer()
    }

    @Test
    fun `a tunnel the system gives is the start's`() {
        val tunnel = Any()
        assertSame(tunnel, establishTunnel(counted { tunnel }))
        assertEquals(1, calls)
    }

    // Android answers null when the app is not prepared: the person never
    // allowed the VPN, or took the permission back. Asking again changes nothing.
    @Test
    fun `no tunnel from the system fails the start at once with why`() {
        val error = assertThrows(IllegalStateException::class.java) {
            establishTunnel(counted<Any?> { null })
        }
        assertEquals(1, calls)
        assertTrue(error.message.orEmpty().contains("VPN permission"))
    }

    @Test
    fun `a setting the system refuses fails the start with its own message`() {
        val error = assertThrows(IllegalArgumentException::class.java) {
            establishTunnel(counted<Any?> { throw IllegalArgumentException("Bad address") })
        }
        assertEquals(1, calls)
        assertEquals("Bad address", error.message)
    }
}
