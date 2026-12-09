package io.github.oviron.flint.common

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test
import java.io.ByteArrayInputStream
import java.io.InputStream

class TooLargeExceptionTest {

    private fun bytes(n: Int) = ByteArray(n) { (it % 251).toByte() }

    @Test
    fun `a file within the limit is read whole`() {
        val data = bytes(100_000)
        assertArrayEquals(data, readAtMost(ByteArrayInputStream(data), limit = 100_000, expected = 100_000))
        assertArrayEquals(data, readAtMost(ByteArrayInputStream(data), limit = 100_000, expected = null))
    }

    @Test
    fun `a reported size over the limit is refused before reading`() {
        val untouched = object : InputStream() {
            override fun read(): Int = throw AssertionError("read a file reported too large")
        }
        assertThrows(TooLargeException::class.java) {
            readAtMost(untouched, limit = 1_000, expected = 1_001)
        }
    }

    @Test
    fun `a file larger than its reported size is still stopped at the limit`() {
        val counted = CountingStream(bytes(5_000))
        assertThrows(TooLargeException::class.java) {
            readAtMost(counted, limit = 1_000, expected = 10)
        }
        assertEquals(true, counted.read <= 1_000 + DEFAULT_BUFFER_SIZE)
    }

    @Test
    fun `a file that differs from its reported size is read as it is`() {
        val data = bytes(3_000)
        assertArrayEquals(data, readAtMost(ByteArrayInputStream(data), limit = 10_000, expected = 5_000))
        assertArrayEquals(data, readAtMost(ByteArrayInputStream(data), limit = 10_000, expected = 1_000))
    }

    @Test
    fun `an empty file is empty`() {
        assertEquals(0, readAtMost(ByteArrayInputStream(ByteArray(0)), limit = 10, expected = 0).size)
    }

    @Test
    fun `a small heap lowers the limit, a large one keeps it`() {
        val asked = 32L shl 20
        assertEquals(12L shl 20, inMemoryLimit(asked, heap = 48L shl 20))
        assertEquals(asked, inMemoryLimit(asked, heap = 256L shl 20))
    }

    @Test
    fun `the refusal says the limit`() {
        val e = assertThrows(TooLargeException::class.java) {
            readAtMost(ByteArrayInputStream(bytes(20)), limit = 10, expected = null)
        }
        assertEquals(10L, e.limit)
    }

    private class CountingStream(data: ByteArray) : ByteArrayInputStream(data) {
        var read = 0
        override fun read(b: ByteArray, off: Int, len: Int): Int =
            super.read(b, off, len).also { if (it > 0) read += it }
    }
}
