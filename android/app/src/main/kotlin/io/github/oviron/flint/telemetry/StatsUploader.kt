package io.github.oviron.flint.telemetry

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import io.github.oviron.flint.BuildConfig
import io.github.oviron.flint.common.Logger
import io.github.oviron.flint.common.telemetry.TelemetryConsent
import io.github.oviron.flint.common.telemetry.TelemetryEndpoints
import io.github.oviron.flint.common.telemetry.TelemetryFiles
import io.github.oviron.flint.common.telemetry.TelemetryStats
import kotlinx.coroutines.CoroutineExceptionHandler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import java.util.Locale

// The main process's statistics queue and the loop that sends it: woken by a
// new event or a network coming up, it waits a little so events leave
// together, sends while there is a network and somewhere to send to, and
// backs off when the server or the network fails. Without an endpoint (kill
// switch, an old build) events stay queued within the queue's limits.
object StatsUploader {
    private const val TAG = "StatsUploader"

    // Events of one moment (app_open, vpn_start) go in one request.
    private const val GATHER_MS = 10_000L

    // Statistics never take the process down: TelemetryStats handles a full
    // disk itself, and anything else ends here.
    private val guard = CoroutineExceptionHandler { _, error ->
        Logger.w(TAG, "statistics failed: ${error.javaClass.simpleName}")
    }

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO.limitedParallelism(1) + guard)
    private val wake = Channel<Unit>(Channel.CONFLATED)

    @Volatile
    private var stats: TelemetryStats? = null

    // The core the person runs; app_open says it, the bundled one until then.
    @Volatile
    private var engineVersion = BuildConfig.BUNDLED_MIHOMO_VERSION

    // Once per process: the uploader, and the network callback that wakes it,
    // live as long as the process does, so the callback is never unregistered.
    @Synchronized
    fun start(context: Context) {
        if (stats != null) return
        val app = context.applicationContext
        stats = TelemetryStats(
            queue = TelemetryFiles.statsQueue(app, TelemetryFiles.MAIN),
            statsOn = { TelemetryConsent.read(app).statsOn },
            systemProps = {
                TelemetryStats.systemProps(Telemetry.release, Locale.getDefault().toLanguageTag(), engineVersion)
            },
            // Resolved at every send: a moved endpoint is used at once.
            send = { body -> TelemetryStats.post(body, TelemetryEndpoints.current(app)) },
        )
        val connectivity = app.getSystemService(ConnectivityManager::class.java)
        runCatching {
            connectivity?.registerDefaultNetworkCallback(object : ConnectivityManager.NetworkCallback() {
                override fun onAvailable(network: Network) {
                    wake.trySend(Unit)
                }
            })
        }
        scope.launch { sendLoop(app, connectivity) }
        wake.trySend(Unit)
    }

    fun track(name: String, props: Map<String, Any?>) {
        (props["core_version"] as? String)?.takeIf { it.isNotEmpty() }?.let { engineVersion = it }
        val target = stats ?: return
        scope.launch {
            target.track(name, props)
            wake.trySend(Unit)
        }
    }

    fun queued(context: Context): Int =
        TelemetryFiles.statsQueues(context).sumOf { file ->
            runCatching { file.readLines().count { it.isNotBlank() } }.getOrDefault(0)
        }

    // At once: the queue's own lock keeps a send under way from writing back what it sent.
    fun clear(context: Context) {
        stats?.clear()
        TelemetryFiles.statsQueues(context).forEach { it.delete() }
    }

    fun poke() {
        wake.trySend(Unit)
    }

    private suspend fun sendLoop(context: Context, connectivity: ConnectivityManager?) {
        var failures = 0
        while (true) {
            wake.receive()
            delay(GATHER_MS)
            // No network: the callback wakes the loop when one comes. No
            // endpoint: the next event or network tries again.
            // The loop outlives any one failure.
            val result = runCatching {
                val ready = connectivity?.activeNetwork != null && TelemetryEndpoints.current(context).statsEnabled
                stats.takeIf { ready }?.flush()
            }.getOrDefault(TelemetryStats.Flush.RETRY)
            if (result == TelemetryStats.Flush.RETRY) {
                delay(TelemetryStats.backoff(failures++))
                wake.trySend(Unit)
            } else {
                failures = 0
            }
        }
    }
}
