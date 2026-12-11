package io.github.oviron.flint.plugins

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.github.oviron.flint.common.Components
import io.github.oviron.flint.common.runCatchingCancellable
import io.github.oviron.flint.common.telemetry.Consent
import io.github.oviron.flint.common.telemetry.DirectReports
import io.github.oviron.flint.common.telemetry.TelemetryConsent
import io.github.oviron.flint.common.telemetry.TelemetryEndpoints
import io.github.oviron.flint.common.telemetry.TelemetryFiles
import io.github.oviron.flint.telemetry.RemoteEndpointsFetcher
import io.github.oviron.flint.telemetry.StatsUploader
import io.github.oviron.flint.telemetry.Telemetry
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.IOException

// Method names mirrored on the Dart side (the telemetry channel's client).
private object TelemetryMethod {
    const val RELEASE_INFO = "releaseInfo"
    const val APPLY_CONSENT = "applyConsent"
    const val CONSENT = "consent"
    const val TRACK = "track"
    const val PENDING_CRASHES = "pendingCrashes"
    const val SEND_PENDING_CRASHES = "sendPendingCrashes"
    const val DISCARD_PENDING_CRASHES = "discardPendingCrashes"
    const val SEND_REPORT = "sendReport"
    const val QUEUE_STATE = "queueState"
    const val CLEAR_QUEUES = "clearQueues"
}

private const val SEND_FAILED = "sendFailed"

/**
 * Crash reports and usage statistics for Dart: the consent it keeps in its
 * settings, the events it counts, the crashes kept on the device and the
 * reports the person sends by hand. Main process only; see telemetry/Telemetry.kt.
 */
class TelemetryPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    // Calls that change what is kept or sent run one at a time, in the order
    // they came: two quick consent changes never race, two taps never send twice.
    private val serial = Channel<suspend () -> Unit>(Channel.UNLIMITED)
    private val serialMethods = setOf(
        TelemetryMethod.APPLY_CONSENT,
        TelemetryMethod.SEND_PENDING_CRASHES,
        TelemetryMethod.DISCARD_PENDING_CRASHES,
        TelemetryMethod.CLEAR_QUEUES,
    )

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "${Components.PACKAGE_NAME}/telemetry")
        channel.setMethodCallHandler(this)
        scope.launch { for (task in serial) task() }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == TelemetryMethod.RELEASE_INFO) {
            result.success(releaseInfo())
            return
        }
        // A fork under another package, or a build without endpoints, keeps and sends nothing.
        if (!Telemetry.enabled) {
            result.success(disabledAnswer(call.method))
            return
        }
        val task: suspend () -> Unit = { answer(result, runCatchingCancellable { handle(call) }) }
        if (call.method in serialMethods) serial.trySend(task) else scope.launch { task() }
    }

    private suspend fun answer(result: MethodChannel.Result, answer: Result<Any?>) {
        withContext(Dispatchers.Main) {
            answer.fold(
                onSuccess = { result.success(it) },
                onFailure = { error ->
                    when (error) {
                        is IOException -> result.error(SEND_FAILED, error.message, null)
                        is NotImplementedError -> result.notImplemented()
                        else -> result.error(error.javaClass.simpleName, error.message, null)
                    }
                },
            )
        }
    }

    private suspend fun handle(call: MethodCall): Any? = when (call.method) {
        TelemetryMethod.APPLY_CONSENT -> applyConsent(call.argument<Boolean>("crashes"), call.argument<Boolean>("stats"))
        TelemetryMethod.CONSENT -> answerOf(TelemetryConsent.read(context))
        TelemetryMethod.TRACK -> StatsUploader.track(
            call.argument<String>("name").orEmpty(),
            call.argument<Map<String, Any?>>("props").orEmpty(),
        )
        TelemetryMethod.PENDING_CRASHES -> pendingCrashes()
        TelemetryMethod.SEND_PENDING_CRASHES -> sendPendingCrashes(call.argument<List<String>>("ids"))
        TelemetryMethod.DISCARD_PENDING_CRASHES -> TelemetryFiles.pending(context).clear()
        TelemetryMethod.SEND_REPORT -> sendReport(
            call.argument<String>("message").orEmpty(),
            call.argument<String>("log"),
        )
        TelemetryMethod.QUEUE_STATE -> mapOf(
            "crashCached" to Telemetry.cachedReports(context).size,
            "statsQueued" to StatsUploader.queued(context),
        )
        TelemetryMethod.CLEAR_QUEUES -> {
            Telemetry.clearCachedReports(context)
            StatsUploader.clear(context)
        }
        else -> throw NotImplementedError(call.method)
    }.let { if (it is Unit) null else it }

    private fun releaseInfo(): Map<String, Any?> {
        val release = Telemetry.release
        return buildMap {
            put("release", release.release)
            put("environment", release.environment)
            put("dist", release.dist)
            put("enabled", Telemetry.enabled)
            // The DSN Dart's Sentry names in its envelopes; null while reports have nowhere to go.
            if (Telemetry.enabled) put("dsn", TelemetryEndpoints.current(context).dsn)
        }
    }

    private fun disabledAnswer(method: String): Any? = when (method) {
        TelemetryMethod.PENDING_CRASHES -> emptyList<Any>()
        TelemetryMethod.SEND_PENDING_CRASHES -> 0
        TelemetryMethod.QUEUE_STATE -> mapOf("crashCached" to 0, "statsQueued" to 0)
        else -> null
    }

    // Answers with what the file holds once written, for Dart to check; a
    // write that fails throws, and the file keeps the answer before it.
    private suspend fun applyConsent(crashes: Boolean?, stats: Boolean?): Map<String, Boolean?> {
        val consent = TelemetryConsent.write(context, crashes, stats)
        if (consent.crashesOn) {
            // Sentry's lifecycle-bound parts expect to start on the main thread.
            withContext(Dispatchers.Main) { Telemetry.startSentry(context) }
        } else {
            Telemetry.stopSentry(context)
        }
        if (consent.statsOn) StatsUploader.poke() else StatsUploader.clear(context)
        runCatching { RemoteEndpointsFetcher.refresh(context) }
        return answerOf(consent)
    }

    private fun answerOf(consent: Consent): Map<String, Boolean?> =
        mapOf("crashes" to consent.crashes, "stats" to consent.stats)

    private fun pendingCrashes(): List<Map<String, Any>> {
        // A crash of :remote while this process lived is found here, not only at the next start.
        Telemetry.collectCrashes(context)
        return TelemetryFiles.pending(context).list().map { crash ->
            mapOf(
                "id" to crash.id,
                "process" to crash.process,
                "kind" to crash.kind,
                "time" to crash.time,
                "summary" to crash.summary,
            )
        }
    }

    // Sends the chosen records (all without ids) now, whatever the consent:
    // the person asked for it. A record leaves the device once the server took
    // it. Fails only when none could be sent.
    private fun sendPendingCrashes(ids: List<String>?): Int {
        val store = TelemetryFiles.pending(context)
        val endpoints = TelemetryEndpoints.current(context)
        val chosen = store.list().filter { ids == null || it.id in ids }
        var sent = 0
        var failure: IOException? = null
        for (crash in chosen) {
            try {
                val event = DirectReports.crashEvent(crash, Telemetry.release)
                DirectReports.post(DirectReports.envelope(event, endpoints, now()), endpoints)
                store.remove(listOf(crash.id))
                sent++
            } catch (error: IOException) {
                failure = error
                break
            }
        }
        if (sent == 0 && failure != null) throw failure
        return sent
    }

    private fun sendReport(message: String, log: String?): String {
        val endpoints = TelemetryEndpoints.current(context)
        val event = DirectReports.reportEvent(message, log, Telemetry.release, now())
        DirectReports.post(DirectReports.envelope(event, endpoints, now()), endpoints)
        return event["event_id"].asString
    }

    private fun now() = System.currentTimeMillis()
}
