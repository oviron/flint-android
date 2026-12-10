package io.github.oviron.flint.telemetry

import android.app.Application
import android.content.Context
import android.os.Build
import io.github.oviron.flint.BuildConfig
import io.github.oviron.flint.common.Logger
import io.github.oviron.flint.common.telemetry.BuiltInEndpoints
import io.github.oviron.flint.common.telemetry.Endpoints
import io.github.oviron.flint.common.telemetry.PendingCrashHandler
import io.github.oviron.flint.common.telemetry.ReleaseInfo
import io.github.oviron.flint.common.telemetry.TelemetryConsent
import io.github.oviron.flint.common.telemetry.TelemetryEndpoints
import io.github.oviron.flint.common.telemetry.TelemetryFiles
import io.sentry.Hint
import io.sentry.IConnectionStatusProvider.ConnectionStatus
import io.sentry.Sentry
import io.sentry.SentryEvent
import io.sentry.android.core.SentryAndroid
import io.sentry.android.core.SentryAndroidOptions
import io.sentry.hints.AbnormalExit
import io.sentry.hints.NativeCrashExit
import io.sentry.util.HintUtils
import java.io.File
import kotlin.concurrent.thread

// Crash reports and usage statistics of every process (see PRIVACY.md).
// Nothing is sent from a package that is not Flint's or from a build without
// endpoints, and nothing at all without consent: Sentry starts only while crash
// reports are on, and the statistics queue takes events only while statistics are on.
object Telemetry {
    private const val TAG = "Telemetry"

    // Bugsink keeps 50 envelopes' worth of reports waiting for a network.
    private const val MAX_CACHED = 50

    // Events Flint builds itself are scrubbed already; beforeSend leaves them be
    // (the Go traceback's module paths would read as hosts).
    const val PRESCRUBBED = "flint.prescrubbed"

    lateinit var release: ReleaseInfo
        private set

    lateinit var process: String
        private set

    // Flint's package, built with somewhere to send to.
    val enabled: Boolean
        get() = release.enabled &&
            TelemetryEndpoints.builtIn.endpoints.let { it.crashesEnabled || it.statsEnabled }

    // Separate from the collector's lock: starting Sentry on the main thread
    // never waits for crash files or exit records being read.
    private val sentryLock = Any()
    private val collectLock = Any()

    @Volatile
    var started = false
        private set

    // Application.onCreate of every process.
    fun init(app: Application) {
        process = TelemetryFiles.processLabel(Application.getProcessName(), app.packageName)
        release = ReleaseInfo.of(app)
        TelemetryEndpoints.builtIn = BuiltInEndpoints(
            Endpoints(
                dsn = BuildConfig.TELEMETRY_DSN.ifEmpty { null },
                statsUrl = BuildConfig.STATS_URL.ifEmpty { null },
                statsKey = BuildConfig.STATS_KEY.ifEmpty { null },
            ),
            buildDay = BuildConfig.BUILD_DAY_MS,
        )
        if (!enabled) return
        // Before Sentry, which wraps whatever handler it finds.
        PendingCrashHandler.install(
            process,
            crashesOn = { TelemetryConsent.read(app).crashesOn },
            store = { TelemetryFiles.pending(app) },
        )
        if (TelemetryConsent.read(app).crashesOn) startSentry(app)
        if (process == TelemetryFiles.MAIN) {
            StatsUploader.start(app)
            thread(name = "telemetry-collect") {
                runCatching { collectCrashes(app) }
                runCatching { RemoteEndpointsFetcher.refresh(app) }
            }
        }
    }

    // Starts Sentry in this process; :remote starts it at its next launch. The
    // DSN is resolved now: a moved endpoint takes effect at the next start.
    fun startSentry(context: Context) {
        if (started || !enabled) return
        synchronized(sentryLock) {
            if (started) return
            val dsn = TelemetryEndpoints.current(context).dsn ?: return
            val main = process == TelemetryFiles.MAIN
            SentryAndroid.init(context) { options -> configure(context, options, dsn, main) }
            started = Sentry.isEnabled()
        }
    }

    // Crash reports were turned off: stop, and forget what waits to be sent.
    fun stopSentry(context: Context) {
        synchronized(sentryLock) {
            if (started) Sentry.close()
            started = false
        }
        clearCachedReports(context)
    }

    private fun configure(context: Context, options: SentryAndroidOptions, dsn: String, main: Boolean) {
        options.dsn = dsn
        options.release = release.release
        options.environment = release.environment
        options.dist = release.dist
        options.setTag("process", process)
        options.cacheDirPath = TelemetryFiles.sentryCache(context, process).absolutePath
        options.maxCacheItems = MAX_CACHED

        // Every send, cached reports and resends of either process included,
        // asks here first: consent as it is now, endpoints as they are now, and
        // a network (what Sentry's own Android gate checks: not DISCONNECTED).
        options.setTransportGate {
            TelemetryConsent.read(context).crashesOn &&
                TelemetryEndpoints.current(context).crashesEnabled &&
                options.connectionStatusProvider.connectionStatus != ConnectionStatus.DISCONNECTED
        }

        // No identity: no default PII, no sessions (Bugsink drops them, and they
        // carry the installation id); user and device id go in beforeSend.
        options.isSendDefaultPii = false
        options.isEnableAutoSessionTracking = false

        // No automatic breadcrumbs: what the person did and where is theirs.
        options.isEnableActivityLifecycleBreadcrumbs = false
        options.isEnableAppLifecycleBreadcrumbs = false
        options.isEnableSystemEventBreadcrumbs = false
        options.isEnableAppComponentBreadcrumbs = false
        options.isEnableNetworkEventBreadcrumbs = false
        options.isEnableUserInteractionBreadcrumbs = false

        // No extra context, performance, screenshots, view trees or replay.
        options.isCollectAdditionalContext = false
        options.isEnableRootCheck = false
        options.isEnableFramesTracking = false
        options.isEnablePerformanceV2 = false
        options.isEnableAutoActivityLifecycleTracing = false
        options.isEnableUserInteractionTracing = false
        options.tracesSampleRate = null
        options.isAttachScreenshot = false
        options.isAttachViewHierarchy = false
        options.sessionReplay.sessionSampleRate = null
        options.sessionReplay.onErrorSampleRate = null

        // The NDK module is excluded from the build (app/build.gradle.kts).
        options.isEnableNdk = false

        // ANRs and native crashes come from ApplicationExitInfo, which lists the
        // exits of every process of the package and keeps its "last reported"
        // mark in this process's cache: only the main process reads them, or
        // each would be reported twice. Only exits from now on. No raw thread
        // dump: it is an attachment, which beforeSend never sees.
        options.isAnrEnabled = main
        options.isTombstoneEnabled = main
        options.isReportHistoricalAnrs = false
        options.isReportHistoricalTombstones = false
        options.isAttachAnrThreadDump = false

        options.setBeforeSend { event, hint -> beforeSend(context, event, hint) }
    }

    private fun beforeSend(context: Context, event: SentryEvent, hint: Hint): SentryEvent? {
        // A revocation counts at once, in every process.
        val consent = TelemetryConsent.read(context)
        if (!consent.crashesOn) return null
        // An ANR or native crash read back from the system that happened while
        // reports were off is not sent: ProcessExits keeps it on the device
        // for the person to send or not, by the same rule (Consent.covers).
        exitTime(hint)?.let { time -> if (!consent.covers(time)) return null }
        SentryPrivacy.strip(event)
        if (hint.get(PRESCRUBBED) != true) SentryPrivacy.scrub(event)
        return event
    }

    private fun exitTime(hint: Hint): Long? = when (val sdkHint = HintUtils.getSentrySdkHint(hint)) {
        is AbnormalExit -> sdkHint.timestamp()
        is NativeCrashExit -> sdkHint.timestamp()
        else -> null
    }

    // What the main process finds of crashes it did not see happen: a panic
    // of the Go core in crash.log and, from Android 11, exits of every process.
    fun collectCrashes(context: Context) {
        if (!enabled || process != TelemetryFiles.MAIN) return
        synchronized(collectLock) {
            runCatching { GoCrashCollector.collect(context) }
                .onFailure { Logger.w(TAG, "core crashes not read: ${it.javaClass.simpleName}") }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                runCatching { ProcessExits.scan(context) }
                    .onFailure { Logger.w(TAG, "exits not read: ${it.javaClass.simpleName}") }
            }
        }
    }

    // Reports cached by Sentry in every process, waiting for a network:
    // <cache>/sentry[-remote]/<hash of the DSN>/*.envelope and its outbox/.
    fun cachedReports(context: Context): List<File> =
        TelemetryFiles.sentryCaches(context).flatMap { cache ->
            cache.walkTopDown()
                .filter { it.isFile && (it.name.endsWith(".envelope") || it.parentFile?.name == "outbox") }
                .toList()
        }

    // Only the reports: Sentry's own marks (last reported ANR) stay, or
    // turning reports on again would report an old ANR.
    fun clearCachedReports(context: Context) {
        cachedReports(context).forEach { it.delete() }
    }
}
