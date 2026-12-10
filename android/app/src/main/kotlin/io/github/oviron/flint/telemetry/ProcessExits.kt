package io.github.oviron.flint.telemetry

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.Context
import android.os.Build
import androidx.annotation.RequiresApi
import io.github.oviron.flint.common.telemetry.Consent
import io.github.oviron.flint.common.telemetry.PendingCrash
import io.github.oviron.flint.common.telemetry.PendingCrashes
import io.github.oviron.flint.common.telemetry.TelemetryConsent
import io.github.oviron.flint.common.telemetry.TelemetryFiles
import io.github.oviron.flint.common.telemetry.TelemetryScrubber
import java.io.File

// Deaths of Flint's processes the app itself cannot see: the system killing
// them for memory, a frozen app, a signal. Android 11 keeps them in
// ApplicationExitInfo for every process of the package; the main process reads
// those newer than the last it handled and counts each as `process_exit`.
//
// An ANR or a native crash that crash reports did not cover when it happened
// also becomes a local record the person may send; one they covered Sentry
// reports itself (AnrV2, Tombstone). Java crashes are recorded by
// PendingCrashHandler, with the stack.
@RequiresApi(Build.VERSION_CODES.R)
object ProcessExits {
    private const val KB_PER_MB = 1024
    private const val MAX_TRACE_CHARS = PendingCrashes.MAX_DETAIL

    // Exits that are how a process ends normally, whatever its state was.
    private val normal = setOf(
        ApplicationExitInfo.REASON_USER_REQUESTED,
        ApplicationExitInfo.REASON_USER_STOPPED,
        ApplicationExitInfo.REASON_PERMISSION_CHANGE,
        ApplicationExitInfo.REASON_DEPENDENCY_DIED,
        REASON_PACKAGE_STATE_CHANGE,
        REASON_PACKAGE_UPDATED,
    )

    fun scan(context: Context) {
        val manager = context.getSystemService(ActivityManager::class.java) ?: return
        val exits = manager.getHistoricalProcessExitReasons(null, 0, 0)
        val marker = File(TelemetryFiles.dir(context), "exits-seen")
        val seen = runCatching { marker.readText().trim().toLong() }.getOrNull()
        val newest = maxOf(exits.maxOfOrNull { it.timestamp } ?: 0L, seen ?: 0L)
        // The first scan only sets the mark: exits before it are history.
        if (seen != null) {
            val consent = TelemetryConsent.read(context)
            exits.filter { it.timestamp > seen && !isNormal(it) }
                .sortedBy { it.timestamp }
                .forEach { report(context, it, consent) }
        }
        marker.parentFile?.mkdirs()
        marker.writeText((if (seen == null && newest == 0L) System.currentTimeMillis() else newest).toString())
    }

    private fun isNormal(exit: ApplicationExitInfo): Boolean =
        exit.reason in normal || (exit.reason == ApplicationExitInfo.REASON_EXIT_SELF && exit.status == 0)

    private fun report(context: Context, exit: ApplicationExitInfo, consent: Consent) {
        val process = TelemetryFiles.processLabel(exit.processName, context.packageName)
        StatsUploader.track(
            "process_exit",
            mapOf(
                "process" to process,
                "reason" to reasonName(exit.reason),
                "importance" to exit.importance,
                "pss_mb" to exit.pss / KB_PER_MB,
                "rss_mb" to exit.rss / KB_PER_MB,
            ),
        )
        // Sentry reports it (beforeSend applies the same Consent.covers); one or the other, never both.
        if (Telemetry.started && consent.covers(exit.timestamp)) return
        val store = TelemetryFiles.pending(context)
        if (store.contains(recordId(exit))) return
        val record = when (exit.reason) {
            ApplicationExitInfo.REASON_ANR -> anr(exit, process)
            ApplicationExitInfo.REASON_CRASH_NATIVE -> record(exit, process, "native", "Native crash", "")
            else -> null
        }
        record?.let { store.add(it) }
    }

    // One record per exit, whichever scan finds it.
    private fun recordId(exit: ApplicationExitInfo) = "exit-${exit.pid}-${exit.timestamp}"

    // The trace's message lines are scrubbed; its frames (`  at …`, `  native: …`) are kept.
    private fun anr(exit: ApplicationExitInfo, process: String): PendingCrash {
        val trace = runCatching {
            exit.traceInputStream?.bufferedReader()?.use { reader ->
                val buffer = CharArray(MAX_TRACE_CHARS)
                val read = reader.read(buffer)
                if (read > 0) String(buffer, 0, read) else ""
            }
        }.getOrNull().orEmpty()
        val detail = trace.lineSequence().joinToString("\n") { line ->
            val code = line.trimStart().let { it.startsWith("at ") || it.startsWith("native: ") }
            if (code) line else TelemetryScrubber.scrub(line)
        }
        return record(exit, process, "anr", "ANR", detail)
    }

    private fun record(exit: ApplicationExitInfo, process: String, kind: String, type: String, detail: String) =
        PendingCrash(
            id = recordId(exit),
            process = process,
            kind = kind,
            time = exit.timestamp,
            type = type,
            summary = TelemetryScrubber.scrub(exit.description ?: type),
            detail = detail,
        )

    private fun reasonName(reason: Int): String = when (reason) {
        ApplicationExitInfo.REASON_EXIT_SELF -> "exit_self"
        ApplicationExitInfo.REASON_SIGNALED -> "signaled"
        ApplicationExitInfo.REASON_LOW_MEMORY -> "low_memory"
        ApplicationExitInfo.REASON_CRASH -> "crash"
        ApplicationExitInfo.REASON_CRASH_NATIVE -> "crash_native"
        ApplicationExitInfo.REASON_ANR -> "anr"
        ApplicationExitInfo.REASON_INITIALIZATION_FAILURE -> "initialization_failure"
        ApplicationExitInfo.REASON_EXCESSIVE_RESOURCE_USAGE -> "excessive_resource_usage"
        ApplicationExitInfo.REASON_OTHER -> "other"
        REASON_FREEZER -> "freezer"
        else -> "reason_$reason"
    }

    // Newer than Android 11; the values are fixed in the platform.
    private const val REASON_FREEZER = 14
    private const val REASON_PACKAGE_STATE_CHANGE = 15
    private const val REASON_PACKAGE_UPDATED = 16
}
