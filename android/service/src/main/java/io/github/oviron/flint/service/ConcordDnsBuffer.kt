package io.github.oviron.flint.service

import com.google.gson.JsonArray
import com.google.gson.JsonObject

/**
 * Thread-safe bounded ring buffer holding recent DNS queries converted from
 * Concord `dns.watch` events into Flint's Dart `DnsQuery` shape.
 */
internal class ConcordDnsBuffer(private val capacity: Int = DEFAULT_CAPACITY) {
    private val entries = ArrayDeque<JsonObject>(capacity)

    fun appendIf(items: List<JsonObject>, accept: () -> Boolean) {
        if (items.isEmpty()) return
        synchronized(entries) {
            if (!accept()) return
            for (item in items) {
                if (entries.size >= capacity) {
                    entries.removeFirst()
                }
                entries.addLast(item)
            }
        }
    }

    fun toJsonArrayString(): String = synchronized(entries) {
        JsonArray().apply { entries.forEach(::add) }.toString()
    }

    fun clear() {
        synchronized(entries) { entries.clear() }
    }

    companion object {
        const val DEFAULT_CAPACITY = 500
    }
}
