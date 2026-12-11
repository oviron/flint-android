package io.github.oviron.flint.common

import java.util.concurrent.ConcurrentHashMap

// Puts messages sent in chunks (chunkedForAidl) back together by id. :remote
// sends each event from a coroutine of its own, so the chunks of several
// events arrive at once on different binder threads; those of one event come
// one at a time, each after the app acked the one before.
class ChunkAssembler {
    private val parts = ConcurrentHashMap<String, MutableList<ByteArray>>()

    // The message's chunks once [last] arrived, else null.
    fun add(id: String, chunk: ByteArray, last: Boolean): List<ByteArray>? {
        parts.compute(id) { _, list -> (list ?: mutableListOf()).apply { add(chunk) } }
        return if (last) parts.remove(id) else null
    }
}
