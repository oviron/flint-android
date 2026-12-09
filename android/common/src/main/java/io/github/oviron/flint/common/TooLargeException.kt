package io.github.oviron.flint.common

import java.io.ByteArrayOutputStream
import java.io.IOException
import java.io.InputStream

/** A file larger than the app may hold in memory, [limit] bytes. */
class TooLargeException(val limit: Long) : IOException("larger than $limit bytes")

/**
 * The most a picked file may hold in memory: what the app asked for, but no
 * more than a quarter of [heap], the most this process may use. The bytes
 * are held twice on their way to the app, so a small heap (48 MB on some
 * Android 10 phones) would otherwise run out with a file under the limit.
 */
fun inMemoryLimit(asked: Long, heap: Long): Long = minOf(asked, heap / 4)

/**
 * All of [input], unless it holds more than [limit] bytes: then no more than
 * one byte past the limit is read. [expected] is the size the file's provider
 * reports, if any: a larger one is refused before anything is read, and it
 * sizes the buffer, so reading neither doubles it nor copies it at the end.
 */
fun readAtMost(input: InputStream, limit: Long, expected: Long?): ByteArray {
    if (expected != null && expected > limit) throw TooLargeException(limit)
    val capacity = expected?.takeIf { it in 1..Int.MAX_VALUE.toLong() }?.toInt() ?: DEFAULT_BUFFER_SIZE
    val out = SizedBuffer(capacity)
    val buffer = ByteArray(DEFAULT_BUFFER_SIZE)
    var read = 0L
    while (true) {
        val n = input.read(buffer)
        if (n < 0) break
        read += n
        if (read > limit) throw TooLargeException(limit)
        out.write(buffer, 0, n)
    }
    return out.bytes()
}

private class SizedBuffer(capacity: Int) : ByteArrayOutputStream(capacity) {
    // The buffer itself when the bytes fill it exactly, as when the provider
    // told the size right.
    fun bytes(): ByteArray = if (count == buf.size) buf else toByteArray()
}
