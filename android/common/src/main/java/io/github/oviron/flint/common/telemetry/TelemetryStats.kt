package io.github.oviron.flint.common.telemetry

import com.google.gson.JsonObject
import com.google.gson.JsonParser
import java.io.File
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.time.Instant
import kotlin.random.Random

// Usage statistics for Aptabase (its /api/v0/events ingest, no SDK). Events
// wait in a per-process file, filesDir/telemetry/stats-<process>.jsonl, one
// JSON event per line, and leave in batches. Consent is checked when an event
// comes and when the queue is sent; once it is off the queue is deleted.
class TelemetryStats(
    private val queue: File,
    private val statsOn: () -> Boolean,
    // isDebug, osName, osVersion, locale, appVersion, … (see systemProps()).
    private val systemProps: () -> JsonObject,
    // Posts a JSON array of events, returns the HTTP status; throws IOException.
    private val send: (String) -> Int,
    private val clock: () -> Long = System::currentTimeMillis,
    private val random: Random = Random.Default,
) {
    enum class Flush { EMPTY, SENT, RETRY }

    private var sessionId: String? = null
    private var sessionTouched = 0L

    @Synchronized
    fun track(name: String, props: Map<String, Any?>) {
        if (!statsOn()) {
            queue.delete()
            return
        }
        val now = clock()
        val event = JsonObject().apply {
            addProperty("timestamp", Instant.ofEpochMilli(now).toString())
            addProperty("sessionId", session(now))
            addProperty("eventName", name.take(MAX_NAME))
            add("systemProps", systemProps())
            add("props", props(props))
        }
        try {
            queue.parentFile?.mkdirs()
            queue.appendText(event.toString() + "\n")
            trim()
        } catch (_: IOException) {
            // A full disk loses this event, nothing more.
        }
    }

    // One batch at a time until the queue is empty or the server asks to wait.
    // A disk that cannot be read or written (full) is a retry, not a crash.
    fun flush(): Flush = try {
        sendBatches()
    } catch (_: IOException) {
        Flush.RETRY
    }

    // Bounded, so a queue that cannot be rewritten is not sent in a loop.
    private fun sendBatches(): Flush {
        var result = Flush.EMPTY
        repeat(MAX_EVENTS / BATCH + 1) {
            val batch = nextBatch() ?: return result
            // Consent may have gone while the batch was taken: checked again at the send.
            if (!statsOn()) {
                clear()
                return Flush.EMPTY
            }
            val status = send("[" + batch.joinToString(",") + "]")
            // 400, 413 and 422 will never be taken: the batch goes as if sent.
            if (status !in HTTP_OK && status !in PERMANENT) return Flush.RETRY
            removeLines(batch)
            result = Flush.SENT
        }
        return result
    }

    @Synchronized
    fun queued(): Int = lines().size

    @Synchronized
    fun clear() {
        queue.delete()
    }

    // `<epoch seconds><8 random digits>`, as Aptabase's SDKs make it; a new
    // one after an hour without events.
    private fun session(now: Long): String {
        val current = sessionId
        val id = if (current == null || now - sessionTouched > SESSION_IDLE_MS) {
            "${now / 1000}${random.nextInt(SESSION_RANDOM).toString().padStart(8, '0')}"
        } else {
            current
        }
        sessionId = id
        sessionTouched = now
        return id
    }

    @Synchronized
    private fun nextBatch(): List<String>? {
        if (!statsOn()) {
            queue.delete()
            return null
        }
        val all = lines()
        // Aptabase refuses events older than a day; an hour of margin.
        val oldest = clock() - MAX_AGE_MS
        val fresh = all.filter { line -> timestampOf(line)?.let { it >= oldest } == true }
        if (fresh.size != all.size) write(fresh)
        return fresh.take(BATCH).takeIf { it.isNotEmpty() }
    }

    @Synchronized
    private fun removeLines(sent: List<String>) {
        val remaining = lines().toMutableList()
        sent.forEach { remaining.remove(it) }
        write(remaining)
    }

    // At most MAX_EVENTS and MAX_BYTES; the oldest go.
    private fun trim() {
        val all = lines()
        if (all.size <= MAX_EVENTS && queue.length() <= MAX_BYTES) return
        var bytes = 0L
        val kept = all.asReversed().takeWhile { line ->
            bytes += line.toByteArray().size + 1
            bytes <= MAX_BYTES
        }.take(MAX_EVENTS).asReversed()
        write(kept)
    }

    private fun lines(): List<String> =
        if (queue.isFile) queue.readLines().filter { it.isNotBlank() } else emptyList()

    private fun write(lines: List<String>) {
        if (lines.isEmpty()) {
            queue.delete()
            return
        }
        val tmp = File(queue.parentFile, "${queue.name}.tmp")
        tmp.writeText(lines.joinToString("\n", postfix = "\n"))
        tmp.renameTo(queue)
    }

    private fun timestampOf(line: String): Long? = try {
        Instant.parse(JsonParser.parseString(line).asJsonObject["timestamp"].asString).toEpochMilli()
    } catch (_: Exception) {
        // A line torn by a killed process: dropped with the expired ones.
        null
    }

    private fun props(props: Map<String, Any?>) = JsonObject().apply {
        props.forEach { (key, value) ->
            val name = key.take(MAX_KEY)
            when (value) {
                is Boolean -> addProperty(name, value)
                is Number -> addProperty(name, value)
                null -> Unit
                else -> addProperty(name, value.toString().take(MAX_VALUE))
            }
        }
    }

    companion object {
        const val BATCH = 25
        const val MAX_EVENTS = 500
        const val MAX_BYTES = 512L * 1024
        const val MAX_AGE_MS = 23 * 60 * 60 * 1000L
        const val SESSION_IDLE_MS = 60 * 60 * 1000L

        private const val MAX_NAME = 60
        private const val MAX_KEY = 40
        private const val MAX_VALUE = 180
        private const val SESSION_RANDOM = 100_000_000

        private const val MAX_LOCALE = 10
        private const val TIMEOUT_MS = 20_000

        private val HTTP_OK = 200..299
        private val PERMANENT = setOf(400, 413, 422)

        private const val FIRST_RETRY_MS = 30_000L
        private const val MAX_RETRY_MS = 60 * 60 * 1000L
        private const val MAX_SHIFT = 20

        // 30 s, 1 min, 2 min, … up to an hour.
        fun backoff(failures: Int): Long =
            (FIRST_RETRY_MS shl failures.coerceIn(0, MAX_SHIFT)).coerceAtMost(MAX_RETRY_MS)

        // The real sender: one POST to Aptabase.
        fun post(body: String, endpoints: Endpoints): Int {
            if (!endpoints.statsEnabled) throw IOException("statistics have no endpoint")
            val bytes = body.toByteArray()
            val connection = URL(endpoints.statsEventsUrl).openConnection() as HttpURLConnection
            try {
                connection.requestMethod = "POST"
                connection.connectTimeout = TIMEOUT_MS
                connection.readTimeout = TIMEOUT_MS
                connection.doOutput = true
                connection.setFixedLengthStreamingMode(bytes.size)
                connection.setRequestProperty("App-Key", endpoints.statsKey)
                connection.setRequestProperty("Content-Type", "application/json")
                connection.setRequestProperty("User-Agent", TelemetryEndpoints.CLIENT)
                connection.outputStream.use { it.write(bytes) }
                return connection.responseCode
            } finally {
                connection.disconnect()
            }
        }

        fun systemProps(release: ReleaseInfo, locale: String, engineVersion: String) = JsonObject().apply {
            addProperty("isDebug", release.isDebug)
            addProperty("osName", "Android")
            addProperty("osVersion", release.osVersion)
            addProperty("locale", locale.take(MAX_LOCALE))
            addProperty("appVersion", release.versionName)
            addProperty("appBuildNumber", release.versionCode.toString())
            addProperty("engineName", "mihomo")
            addProperty("engineVersion", engineVersion)
            addProperty("sdkVersion", TelemetryEndpoints.CLIENT)
            addProperty("deviceModel", release.deviceModel)
        }
    }
}
