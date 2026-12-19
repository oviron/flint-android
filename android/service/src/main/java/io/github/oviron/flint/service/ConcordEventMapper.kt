package io.github.oviron.flint.service

import com.google.gson.JsonArray
import com.google.gson.JsonElement
import com.google.gson.JsonObject
import com.google.gson.JsonParser
import java.time.Instant

/**
 * Pure JSON wire-format converters between Concord `$/event` payloads and the
 * shapes expected by Flint's Dart layer (`Log`, `TrackerInfo`, `DnsQuery`, `Delay`).
 */
internal object ConcordEventMapper {
    fun isDoneMarker(el: JsonElement): Boolean =
        el.isJsonObject && el.asJsonObject.get("type")?.takeIf { it.isJsonPrimitive }?.asString == "done"

    fun normalizeDelayItem(raw: JsonObject): JsonObject = JsonObject().apply {
        addProperty("name", raw.str("name"))
        addProperty("url", raw.str("url"))
        addProperty("value", raw.intOrNull("value") ?: -1)
    }

    fun toDartDnsQuery(entry: JsonObject): JsonObject {
        val timeRaw = entry.get("time")?.takeIf { it.isJsonPrimitive }?.asJsonPrimitive
        // Concord emits `time` as epoch milliseconds and `delay` as milliseconds.
        val timeIso = when {
            timeRaw != null && timeRaw.isNumber ->
                runCatching { Instant.ofEpochMilli(timeRaw.asLong).toString() }
                    .getOrElse { Instant.now().toString() }
            timeRaw != null && timeRaw.isString -> timeRaw.asString
            else -> Instant.now().toString()
        }
        val answers = entry.get("answers")?.takeIf { it.isJsonArray }?.asJsonArray ?: JsonArray()
        return JsonObject().apply {
            addProperty("domain", entry.str("domain"))
            addProperty("type", entry.str("type"))
            add("answers", answers)
            addProperty("rcode", entry.str("rcode"))
            addProperty("error", entry.str("error"))
            addProperty("delay", entry.intOrNull("delay") ?: 0)
            addProperty("time", timeIso)
        }
    }

    fun toDartLog(entry: JsonObject): JsonObject = JsonObject().apply {
        val rawLevel = entry.get("level")?.takeIf { it.isJsonPrimitive }?.asString
            ?: entry.get("LogLevel")?.takeIf { it.isJsonPrimitive }?.asString
            ?: "info"
        val level = when (rawLevel.lowercase()) {
            "warn", "warning" -> "warning"
            "trace", "debug" -> "debug"
            "error", "fatal", "panic" -> "error"
            else -> "info"
        }
        val payload = entry.get("text")?.takeIf { it.isJsonPrimitive }?.asString
            ?: entry.get("Payload")?.takeIf { it.isJsonPrimitive }?.asString
            ?: entry.get("message")?.takeIf { it.isJsonPrimitive }?.asString
            ?: ""
        addProperty("LogLevel", level)
        addProperty("Payload", payload)
    }

    fun toTrackerInfo(conn: JsonObject): JsonObject {
        val id = conn.get("id")?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()
        val startRaw = conn.get("start")?.takeIf { it.isJsonPrimitive }?.asJsonPrimitive
        val startIso = when {
            startRaw != null && startRaw.isNumber ->
                runCatching { Instant.ofEpochMilli(startRaw.asLong).toString() }
                    .getOrElse { Instant.now().toString() }
            startRaw != null && startRaw.isString -> startRaw.asString
            else -> Instant.now().toString()
        }
        val metadata = JsonObject().apply {
            addProperty("network", conn.str("network"))
            addProperty("type", conn.str("inboundType"))
            addProperty("sourceIP", conn.str("sourceIp"))
            addProperty("destinationIP", conn.str("destinationIp"))
            addProperty("sourcePort", conn.str("sourcePort"))
            addProperty("destinationPort", conn.str("destinationPort"))
            addProperty("host", conn.str("host"))
            addProperty("process", conn.str("process"))
            addProperty("processPath", conn.str("processPath"))
            addProperty("uid", conn.intOrNull("uid") ?: 0)
        }
        return JsonObject().apply {
            addProperty("id", id)
            addProperty("upload", conn.longOrNull("upload") ?: 0L)
            addProperty("download", conn.longOrNull("download") ?: 0L)
            addProperty("start", startIso)
            add("metadata", metadata)
            add("chains", conn.get("chains")?.takeIf { it.isJsonArray }?.asJsonArray ?: JsonArray())
            add(
                "providerChains",
                conn.get("providerChains")?.takeIf { it.isJsonArray }?.asJsonArray ?: JsonArray(),
            )
            addProperty("rule", conn.str("rule"))
            addProperty("rulePayload", conn.str("rulePayload"))
        }
    }

    fun rpcErrorJson(id: String, message: String): String = JsonObject().apply {
        addProperty("jsonrpc", "2.0")
        addProperty("id", id)
        add(
            "error",
            JsonObject().apply {
                addProperty("code", -1)
                addProperty("message", message)
            },
        )
    }.toString()

    fun parseObject(json: String): JsonObject? =
        runCatching { JsonParser.parseString(json) }
            .getOrNull()
            ?.takeIf { it.isJsonObject }
            ?.asJsonObject

    private fun JsonObject.str(key: String): String =
        get(key)?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()

    private fun JsonObject.intOrNull(key: String): Int? =
        get(key)?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isNumber }
            ?.let { runCatching { it.asInt }.getOrNull() }

    private fun JsonObject.longOrNull(key: String): Long? =
        get(key)?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isNumber }
            ?.let { runCatching { it.asLong }.getOrNull() }
}
