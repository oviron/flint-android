package io.github.oviron.flint.common.telemetry

import android.content.Context
import com.google.gson.JsonNull
import com.google.gson.JsonObject
import com.google.gson.JsonParser
import com.google.gson.JsonPrimitive
import io.github.oviron.flint.common.GlobalState
import java.io.File
import java.io.IOException

// What the person agreed to send: crash reports and usage statistics, each
// true, false or null (not asked yet). Nothing leaves the device unless the
// flag is true. [crashesSince] is when crash reports were last turned on: a
// crash from before it happened without consent and is never sent unasked.
data class Consent(val crashes: Boolean?, val stats: Boolean?, val crashesSince: Long? = null) {
    val crashesOn: Boolean get() = crashes == true
    val statsOn: Boolean get() = stats == true

    // Whether a crash at [time] may be reported without asking.
    fun covers(time: Long): Boolean = crashesOn && crashesSince != null && time >= crashesSince
}

// filesDir/telemetry.json, the Kotlin mirror of the two settings Dart keeps.
// Only the main process writes it (TelemetryPlugin.applyConsent), atomically;
// every process reads it, so a revocation applies at once in :remote too.
// Reads are cached by modification time and size: beforeSend asks for every event.
object TelemetryConsent {
    private const val VERSION = 1

    private val none = Consent(crashes = null, stats = null)

    private data class Stamp(val path: String, val modified: Long, val size: Long)

    private fun stamp(file: File) = Stamp(file.path, file.lastModified(), file.length())

    @Volatile
    private var cache: Pair<Stamp, Consent>? = null

    fun file(context: Context) = File(context.filesDir, "telemetry.json")

    fun read(context: Context): Consent = read(file(context))

    fun read(file: File): Consent {
        val stamp = stamp(file)
        cache?.let { (cached, consent) -> if (cached == stamp) return consent }
        val consent = parse(file)
        cache = stamp to consent
        return consent
    }

    private fun parse(file: File): Consent = try {
        if (!file.isFile) {
            none
        } else {
            val json = JsonParser.parseString(file.readText()).asJsonObject
            val since = json["crashesSince"]?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isNumber }?.asLong
            Consent(json.flag("crashes"), json.flag("stats"), since)
        }
    } catch (e: IOException) {
        unreadable(e)
    } catch (e: RuntimeException) {
        // Gson's parse and its typed getters fail with runtime exceptions of
        // their own: a torn or foreign file sends nothing.
        unreadable(e)
    }

    // By type only: the file is the person's choice, not something to log.
    private fun unreadable(e: Exception): Consent {
        GlobalState.log("Telemetry consent does not read: ${e.javaClass.simpleName}")
        return none
    }

    private fun JsonObject.flag(name: String): Boolean? {
        val value = get(name) ?: return null
        return if (value.isJsonPrimitive && value.asJsonPrimitive.isBoolean) value.asBoolean else null
    }

    // [crashes] and [stats] as Dart sends them; crashesSince is kept while
    // crash reports stay on and set anew when they are turned on.
    fun write(context: Context, crashes: Boolean?, stats: Boolean?): Consent =
        write(file(context), crashes, stats, System.currentTimeMillis())

    @Synchronized
    fun write(file: File, crashes: Boolean?, stats: Boolean?, now: Long): Consent {
        val previous = read(file)
        val since = if (crashes == true) previous.crashesSince.takeIf { previous.crashesOn } ?: now else null
        val consent = Consent(crashes, stats, since)
        val json = JsonObject().apply {
            addProperty("version", VERSION)
            add("crashes", consent.crashes?.let { JsonPrimitive(it) } ?: JsonNull.INSTANCE)
            add("stats", consent.stats?.let { JsonPrimitive(it) } ?: JsonNull.INSTANCE)
            add("crashesSince", consent.crashesSince?.let { JsonPrimitive(it) } ?: JsonNull.INSTANCE)
            addProperty("updatedAt", now)
        }
        val tmp = File(file.parentFile, "${file.name}.tmp")
        tmp.writeText(json.toString())
        if (!tmp.renameTo(file)) {
            tmp.delete()
            error("cannot replace ${file.name}")
        }
        // This process sees its own write even when the clock did not move.
        cache = stamp(file) to consent
        return consent
    }
}
