package io.github.oviron.flint.telemetry

import android.content.Context
import io.github.oviron.flint.common.Logger
import io.github.oviron.flint.common.telemetry.TelemetryConsent
import io.github.oviron.flint.common.telemetry.TelemetryEndpoints
import io.github.oviron.flint.common.telemetry.TelemetryFiles
import io.github.oviron.flint.plugins.UpdateHttpClient
import java.io.File

// Fetches telemetry/endpoints.json from the repository, the way the updater
// reaches GitHub (physical network, no proxy: the tunnel may not let it out),
// at most once a day and only while the person sends something.
object RemoteEndpointsFetcher {
    private const val TAG = "RemoteEndpoints"
    private const val HTTP_OK = 200

    private val client by lazy { UpdateHttpClient() }

    @Synchronized
    fun refresh(context: Context, now: Long = System.currentTimeMillis()) {
        if (!Telemetry.enabled) return
        val consent = TelemetryConsent.read(context)
        if (!consent.crashesOn && !consent.statsOn) return
        val attempt = File(TelemetryFiles.dir(context), "endpoints.attempt")
        val lastAttempt = runCatching { attempt.readText().trim().toLong() }.getOrDefault(0L)
        val fetchedAt = TelemetryEndpoints.readRemote(context)?.fetchedAt ?: 0L
        if (now - maxOf(lastAttempt, fetchedAt) < TelemetryEndpoints.FETCH_EVERY_MS) return
        attempt.parentFile?.mkdirs()
        attempt.writeText(now.toString())
        val response = runCatching {
            client.getText(
                context,
                TelemetryEndpoints.REMOTE_URL,
                mapOf("Accept" to "application/vnd.github.raw", "User-Agent" to TelemetryEndpoints.CLIENT),
            )
        }.getOrElse {
            Logger.i(TAG, "endpoints not fetched: ${it.javaClass.simpleName}")
            return
        }
        val stored = response.statusCode == HTTP_OK && TelemetryEndpoints.store(context, response.body, now)
        Logger.i(TAG, "endpoints fetched: HTTP ${response.statusCode}, kept $stored")
    }
}
