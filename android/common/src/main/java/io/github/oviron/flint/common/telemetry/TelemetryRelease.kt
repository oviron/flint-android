package io.github.oviron.flint.common.telemetry

import android.content.Context
import android.os.Build
import android.os.Process
import java.io.File

// Which build is running, as reports and statistics name it.
data class ReleaseInfo(
    val packageName: String,
    val versionName: String,
    val versionCode: Long,
    // "stable", "canary" or "dev"; null for a package that is not Flint's.
    val environment: String?,
    // ABI the process runs as: the APK is split per ABI.
    val dist: String,
    val manufacturer: String,
    val model: String,
    val osVersion: String,
) {
    // A fork under another package sends nothing at all.
    val enabled: Boolean get() = environment != null

    val release: String get() = "$packageName@$versionName+$versionCode"

    val isDebug: Boolean get() = environment == "dev"

    val deviceModel: String get() = "$manufacturer $model".take(MAX_DEVICE)

    companion object {
        private const val MAX_DEVICE = 100

        // The three channels of this repository (lib/common/constant.dart, Siblings.kt).
        fun environmentFor(packageName: String): String? = when (packageName) {
            "io.github.oviron.flint" -> "stable"
            "io.github.oviron.flint.canary" -> "canary"
            "io.github.oviron.flint.dev" -> "dev"
            else -> null
        }

        fun of(context: Context): ReleaseInfo {
            val info = context.packageManager.getPackageInfo(context.packageName, 0)
            val abi = if (Process.is64Bit()) Build.SUPPORTED_64_BIT_ABIS else Build.SUPPORTED_32_BIT_ABIS
            return ReleaseInfo(
                packageName = context.packageName,
                versionName = info.versionName.orEmpty(),
                versionCode = info.longVersionCode,
                environment = environmentFor(context.packageName),
                dist = abi.firstOrNull().orEmpty(),
                manufacturer = Build.MANUFACTURER.orEmpty(),
                model = Build.MODEL.orEmpty(),
                osVersion = Build.VERSION.RELEASE.orEmpty(),
            )
        }
    }
}

// Where the telemetry of each process keeps its files.
object TelemetryFiles {
    const val MAIN = "main"
    const val REMOTE = "remote"
    const val OTHER = "other"

    // "main", "remote" or "other" for a process of this package.
    fun processLabel(processName: String, packageName: String): String = when {
        processName == packageName -> MAIN
        processName.endsWith(":remote") -> REMOTE
        else -> OTHER
    }

    fun dir(context: Context) = File(context.filesDir, "telemetry")

    fun pending(context: Context) = PendingCrashes(File(dir(context), "pending"))

    fun statsQueue(context: Context, process: String) = File(dir(context), "stats-$process.jsonl")

    fun statsQueues(context: Context): List<File> =
        dir(context).listFiles { file -> file.name.startsWith("stats-") && file.name.endsWith(".jsonl") }
            ?.toList().orEmpty()

    // Each process its own cache: two Sentry instances must not share one.
    fun sentryCache(context: Context, process: String) =
        File(context.cacheDir, if (process == MAIN) "sentry" else "sentry-$process")

    fun sentryCaches(context: Context): List<File> =
        context.cacheDir.listFiles { file -> file.isDirectory && file.name.startsWith("sentry") }
            ?.toList().orEmpty()

    // The core's log folder (debug.log, and crash.log beside it). AppPlugin hands
    // the same folder to Dart, which sets it in the core; :remote sets it too.
    fun logDirectory(context: Context): File? =
        context.getExternalFilesDir(null)?.let { File(it, "Flint") }

    fun goCrashLog(context: Context): File? = logDirectory(context)?.let { File(it, "crash.log") }
}
