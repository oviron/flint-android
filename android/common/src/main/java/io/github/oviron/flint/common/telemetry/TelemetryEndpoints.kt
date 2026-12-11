package io.github.oviron.flint.common.telemetry

import android.content.Context
import com.google.gson.JsonObject
import com.google.gson.JsonParser
import io.github.oviron.flint.common.GlobalState
import java.io.File
import java.io.IOException
import java.net.URI

// Where reports and statistics go, if anywhere: Flint's own Bugsink (Sentry
// protocol) and Aptabase. Null parts are off. DSNs and Aptabase app keys are
// public by design: they only let a client submit events.
data class Endpoints(val dsn: String?, val statsUrl: String?, val statsKey: String?) {
    val crashesEnabled: Boolean get() = !dsn.isNullOrEmpty()
    val statsEnabled: Boolean get() = !statsUrl.isNullOrEmpty() && !statsKey.isNullOrEmpty()

    val sentryKey: String get() = URI(dsn).userInfo

    // https://host/api/<project>/envelope/, the endpoint behind the DSN.
    val envelopeUrl: String get() = URI(dsn).let { "${it.scheme}://${it.host}/api${it.path}/envelope/" }

    val statsEventsUrl: String get() = "${statsUrl!!.trimEnd('/')}/api/v0/events"

    companion object {
        val NONE = Endpoints(null, null, null)
    }
}

// The endpoints built into the APK (BuildConfig, from gradle.properties) and the day it was built.
data class BuiltInEndpoints(val endpoints: Endpoints, val buildDay: Long)

// telemetry/endpoints.json of the repository as last fetched: it can move the
// endpoints, or turn everything off (enabled: false), without a release.
data class RemoteEndpoints(val enabled: Boolean, val endpoints: Endpoints, val fetchedAt: Long)

object TelemetryEndpoints {
    // sentry_client of direct posts and sdkVersion of statistics.
    const val CLIENT = "flint-android/1"

    const val DAY_MS = 24L * 60 * 60 * 1000

    // A fetched config is trusted this long; past it the app falls back to what it was built with.
    const val REMOTE_MAX_AGE_MS = 30 * DAY_MS

    // Built-in endpoints are used this long after the build; an older APK
    // whose servers may have moved sends nothing instead.
    const val BUILT_IN_MAX_AGE_MS = 180 * DAY_MS

    // How often the main process looks for a newer config.
    const val FETCH_EVERY_MS = DAY_MS

    const val REMOTE_URL =
        "https://api.github.com/repos/oviron/flint-android/contents/telemetry/endpoints.json?ref=main"

    private const val MAX_DSN = 300
    private const val MAX_URL = 200
    private const val MAX_KEY = 100
    private val appKey = Regex("[A-Za-z0-9-]+")

    // Set by the app in every process before anything is sent.
    @Volatile
    var builtIn = BuiltInEndpoints(Endpoints.NONE, 0)

    private data class Stamp(val path: String, val modified: Long, val size: Long)

    @Volatile
    private var cache: Pair<Stamp, RemoteEndpoints?>? = null

    // A fresh remote config wins, kill switch included; then the built-in
    // endpoints while the build is young enough; then nothing.
    fun resolve(remote: RemoteEndpoints?, builtIn: BuiltInEndpoints, now: Long): Endpoints = when {
        remote != null && now - remote.fetchedAt <= REMOTE_MAX_AGE_MS ->
            if (remote.enabled) remote.endpoints else Endpoints.NONE
        now - builtIn.buildDay <= BUILT_IN_MAX_AGE_MS -> builtIn.endpoints
        else -> Endpoints.NONE
    }

    fun current(context: Context): Endpoints = resolve(readRemote(context), builtIn, System.currentTimeMillis())

    // The config as served by the repository, checked; null when it is not one.
    fun parseRemote(text: String, fetchedAt: Long): RemoteEndpoints? = try {
        val json = JsonParser.parseString(text).asJsonObject
        if (json["version"]?.asInt != 1) {
            null
        } else {
            val crashes = json.section("crashes")
            val stats = json.section("stats")
            val endpoints = Endpoints(
                dsn = crashes?.string("dsn")?.takeIf(::isDsn),
                statsUrl = stats?.string("url")?.takeIf { isHttps(it, MAX_URL) },
                statsKey = stats?.string("appKey")?.takeIf { it.length <= MAX_KEY && appKey.matches(it) },
            )
            RemoteEndpoints(json["enabled"]?.asBoolean == true, endpoints, fetchedAt)
        }
    } catch (e: RuntimeException) {
        // Gson's parse and its typed getters fail with runtime exceptions of their own.
        unreadable("fetched", e)
    }

    // By type only: what came is not ours to copy into the log.
    private fun unreadable(what: String, e: Exception): RemoteEndpoints? {
        GlobalState.log("Telemetry endpoints ($what) do not read: ${e.javaClass.simpleName}")
        return null
    }

    private fun JsonObject.section(name: String): JsonObject? = get(name)?.takeIf { it.isJsonObject }?.asJsonObject

    private fun JsonObject.string(name: String): String? =
        get(name)?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isString }?.asString

    private fun isHttps(url: String, max: Int): Boolean = url.length <= max && runCatching {
        val uri = URI(url)
        uri.scheme == "https" && !uri.host.isNullOrEmpty()
    }.getOrDefault(false)

    private fun isDsn(dsn: String): Boolean = isHttps(dsn, MAX_DSN) && runCatching {
        val uri = URI(dsn)
        !uri.userInfo.isNullOrEmpty() && uri.path.trim('/').isNotEmpty()
    }.getOrDefault(false)

    private fun file(context: Context) = File(TelemetryFiles.dir(context), "endpoints.json")

    fun readRemote(context: Context): RemoteEndpoints? = readRemote(file(context))

    fun readRemote(file: File): RemoteEndpoints? {
        val stamp = Stamp(file.path, file.lastModified(), file.length())
        cache?.let { (cached, remote) -> if (cached == stamp) return remote }
        val remote = try {
            if (file.isFile) {
                val stored = JsonParser.parseString(file.readText()).asJsonObject
                parseRemote(stored["config"].toString(), stored["fetchedAt"].asLong)
            } else {
                null
            }
        } catch (e: IOException) {
            unreadable("stored", e)
        } catch (e: RuntimeException) {
            unreadable("stored", e)
        }
        cache = stamp to remote
        return remote
    }

    // Keeps a fetched config that passed parseRemote, with when it came.
    fun store(context: Context, text: String, fetchedAt: Long): Boolean {
        val remote = parseRemote(text, fetchedAt) ?: return false
        val file = file(context)
        file.parentFile?.mkdirs()
        val stored = JsonObject().apply {
            addProperty("fetchedAt", fetchedAt)
            add("config", JsonParser.parseString(text))
        }
        val tmp = File(file.parentFile, "${file.name}.tmp")
        tmp.writeText(stored.toString())
        if (!tmp.renameTo(file)) {
            tmp.delete()
            return false
        }
        cache = Stamp(file.path, file.lastModified(), file.length()) to remote
        return true
    }
}
