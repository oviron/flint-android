package io.github.oviron.flint.common.telemetry

import com.google.gson.JsonArray
import com.google.gson.JsonObject
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.time.Instant
import java.util.UUID

// Reports the person sends by hand: a pending crash ("Send" on its card) or a
// message from diagnostics. They leave at once over plain HTTPS, whether or not
// Sentry runs (it does not while crash reports are off), as ordinary events:
// Bugsink keeps events only, not feedback, attachments or sessions.
object DirectReports {
    // Bugsink takes an event of up to 1 MiB; the log is the only big part.
    const val MAX_LOG_BYTES = 200 * 1024

    private const val TIMEOUT_MS = 20_000

    // The event id comes from the record's id: a record sent twice (a retry
    // after a lost answer) is one event to Bugsink.
    fun crashEvent(crash: PendingCrash, release: ReleaseInfo): JsonObject =
        baseEvent(release, crash.time, if (crash.kind == "go") "native" else "java", stableEventId(crash.id)).apply {
            addProperty("level", "fatal")
            add("tags", tags(release, mapOf("process" to crash.process, "crash_source" to crash.kind) + crash.tags))
            add("exception", JsonObject().apply {
                add("values", JsonArray().apply { add(exception(crash)) })
            })
            if (crash.detail.isNotEmpty()) add("extra", JsonObject().apply { addProperty("detail", crash.detail) })
        }

    // A message from the person, with the tail of the log if they chose to add it.
    fun reportEvent(message: String, log: String?, release: ReleaseInfo, now: Long): JsonObject =
        baseEvent(release, now, "java", UUID.randomUUID().toString().replace("-", "")).apply {
            addProperty("level", "info")
            add("message", JsonObject().apply { addProperty("formatted", TelemetryScrubber.scrub(message)) })
            add("tags", tags(release, mapOf("report" to "user")))
            if (!log.isNullOrEmpty()) {
                add("extra", JsonObject().apply { addProperty("log", tailBytes(TelemetryScrubber.scrub(log), MAX_LOG_BYTES)) })
            }
        }

    fun envelope(event: JsonObject, endpoints: Endpoints, now: Long): ByteArray {
        val payload = event.toString().toByteArray()
        val header = JsonObject().apply {
            addProperty("event_id", event["event_id"].asString)
            addProperty("sent_at", Instant.ofEpochMilli(now).toString())
            addProperty("dsn", endpoints.dsn)
        }
        val item = JsonObject().apply {
            addProperty("type", "event")
            addProperty("length", payload.size)
            addProperty("content_type", "application/json")
        }
        return "$header\n$item\n".toByteArray() + payload + "\n".toByteArray()
    }

    // Posts one envelope; throws when the server did not take it or there is nowhere to send.
    fun post(envelope: ByteArray, endpoints: Endpoints) {
        if (!endpoints.crashesEnabled) throw IOException("crash reports have no endpoint")
        val connection = URL(endpoints.envelopeUrl).openConnection() as HttpURLConnection
        try {
            connection.requestMethod = "POST"
            connection.connectTimeout = TIMEOUT_MS
            connection.readTimeout = TIMEOUT_MS
            connection.doOutput = true
            connection.setFixedLengthStreamingMode(envelope.size)
            connection.setRequestProperty("Content-Type", "application/x-sentry-envelope")
            connection.setRequestProperty("User-Agent", TelemetryEndpoints.CLIENT)
            connection.setRequestProperty(
                "X-Sentry-Auth",
                "Sentry sentry_version=7, sentry_key=${endpoints.sentryKey}, " +
                    "sentry_client=${TelemetryEndpoints.CLIENT}",
            )
            connection.outputStream.use { it.write(envelope) }
            val code = connection.responseCode
            if (code !in HTTP_OK_RANGE) throw IOException("HTTP $code")
        } finally {
            connection.disconnect()
        }
    }

    // The last [maxBytes] of [text] in UTF-8, cut at a line where it can.
    fun tailBytes(text: String, maxBytes: Int): String {
        val bytes = text.toByteArray()
        if (bytes.size <= maxBytes) return text
        val tail = String(bytes, bytes.size - maxBytes, maxBytes)
        val line = tail.indexOf('\n')
        return if (line in 0 until tail.length - 1) tail.substring(line + 1) else tail
    }

    fun stableEventId(recordId: String): String =
        UUID.nameUUIDFromBytes("flint-pending:$recordId".toByteArray()).toString().replace("-", "")

    // Contexts carry only what tells builds and devices apart; the same
    // allow-list beforeSend applies to Sentry's own events (Telemetry.kt).
    private fun baseEvent(release: ReleaseInfo, time: Long, platform: String, eventId: String) = JsonObject().apply {
        addProperty("event_id", eventId)
        addProperty("timestamp", Instant.ofEpochMilli(time).toString())
        addProperty("platform", platform)
        addProperty("release", release.release)
        addProperty("environment", release.environment)
        addProperty("dist", release.dist)
        add("sdk", JsonObject().apply {
            addProperty("name", TelemetryEndpoints.CLIENT.substringBefore('/'))
            addProperty("version", TelemetryEndpoints.CLIENT.substringAfter('/'))
        })
        add("contexts", JsonObject().apply {
            add("os", JsonObject().apply {
                addProperty("name", "Android")
                addProperty("version", release.osVersion)
            })
            add("device", JsonObject().apply {
                addProperty("manufacturer", release.manufacturer)
                addProperty("model", release.model)
            })
            add("app", JsonObject().apply {
                addProperty("app_name", "Flint")
                addProperty("app_identifier", release.packageName)
                addProperty("app_version", release.versionName)
                addProperty("app_build", release.versionCode.toString())
            })
        })
    }

    private fun tags(release: ReleaseInfo, extra: Map<String, String>) = JsonObject().apply {
        addProperty("device_model", release.deviceModel)
        addProperty("android", release.osVersion)
        extra.forEach { (key, value) -> addProperty(key, value) }
    }

    private fun exception(crash: PendingCrash) = JsonObject().apply {
        addProperty("type", crash.type)
        addProperty("value", crash.summary)
        add("mechanism", JsonObject().apply {
            addProperty("type", "flint_pending_${crash.kind}")
            addProperty("handled", false)
        })
        if (crash.frames.isNotEmpty()) {
            add("stacktrace", JsonObject().apply {
                add("frames", JsonArray().apply { crash.frames.forEach { add(frame(it)) } })
            })
        }
    }

    private fun frame(frame: CrashFrame) = JsonObject().apply {
        addProperty("function", frame.function)
        frame.module?.let { addProperty("module", it) }
        frame.fileName?.let { addProperty("filename", it) }
        frame.absPath?.let { addProperty("abs_path", it) }
        frame.line?.let { addProperty("lineno", it) }
        frame.inApp?.let { addProperty("in_app", it) }
    }

    private val HTTP_OK_RANGE = 200..299
}
