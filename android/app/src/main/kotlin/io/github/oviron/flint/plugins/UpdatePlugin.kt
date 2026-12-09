package io.github.oviron.flint.plugins

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentSender
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.core.content.IntentCompat
import androidx.core.content.pm.PackageInfoCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.LifecycleOwner
import io.github.oviron.flint.common.Components
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File
import java.lang.ref.WeakReference
import java.security.MessageDigest
import java.util.zip.ZipFile

// Method-name constants, mirrored on the Dart side in lib/plugins/method_names.dart
// (UpdateMethod). Renames here MUST land in the same PR as the Dart-side rename.
private object UpdateMethod {
    const val SUPPORTED_ABIS = "supportedAbis"
    const val CAN_REQUEST_PACKAGE_INSTALLS = "canRequestPackageInstalls"
    const val REQUEST_INSTALL_PERMISSION = "requestInstallPermission"
    const val INSTALL_APK = "installApk"
    const val DIRECT_GET = "directGet"
    const val DIRECT_DOWNLOAD = "directDownload"
    const val CANCEL_DIRECT_DOWNLOAD = "cancelDirectDownload"
    const val DOWNLOAD_PROGRESS = "downloadProgress"
}

private sealed class InstallOutcome {
    data object Installed : InstallOutcome()
    data object Cancelled : InstallOutcome()
    data class Failed(
        val code: String,
        val message: String,
        val details: Any? = null,
    ) : InstallOutcome()
}

private data class PendingConfirm(val sessionId: Int, val intent: Intent)

private object InstallSessionRegistry {
    const val ACTION_INSTALL_RESULT = "${Components.PACKAGE_NAME}.action.INSTALL_RESULT"

    private val lock = Any()
    private var activeSessionId: Int = -1
    private var activeDeferred: CompletableDeferred<InstallOutcome>? = null
    private var pendingConfirm: PendingConfirm? = null
    private var activityProvider: (() -> Activity?)? = null

    fun setActivityProvider(provider: (() -> Activity?)?) {
        synchronized(lock) {
            activityProvider = provider
        }
    }

    fun tryBegin(installer: PackageInstaller): CompletableDeferred<InstallOutcome>? {
        synchronized(lock) {
            val existing = activeDeferred
            if (existing != null) {
                val stale = activeSessionId != -1 && installer.getSessionInfo(activeSessionId) == null
                if (!stale) return null
                existing.complete(InstallOutcome.Cancelled)
                activeDeferred = null
                activeSessionId = -1
                pendingConfirm = null
            }
            val deferred = CompletableDeferred<InstallOutcome>()
            activeDeferred = deferred
            activeSessionId = -1
            pendingConfirm = null
            return deferred
        }
    }

    fun isActive(deferred: CompletableDeferred<InstallOutcome>): Boolean = synchronized(lock) {
        activeDeferred === deferred && !deferred.isCompleted
    }

    fun attachSession(deferred: CompletableDeferred<InstallOutcome>, sessionId: Int): Boolean {
        synchronized(lock) {
            if (activeDeferred !== deferred || deferred.isCompleted) return false
            activeSessionId = sessionId
            return true
        }
    }

    fun commitIfActive(
        deferred: CompletableDeferred<InstallOutcome>,
        session: PackageInstaller.Session,
        intentSender: IntentSender,
    ): Boolean = synchronized(lock) {
        if (activeDeferred !== deferred || deferred.isCompleted) return false
        session.commit(intentSender)
        true
    }

    fun storePendingConfirm(sessionId: Int, confirmIntent: Intent): Boolean {
        synchronized(lock) {
            if (activeSessionId != sessionId) return false
            pendingConfirm = PendingConfirm(sessionId, confirmIntent)
            return true
        }
    }

    fun takePendingConfirm(): PendingConfirm? = synchronized(lock) {
        pendingConfirm.also { pendingConfirm = null }
    }

    fun complete(sessionId: Int, outcome: InstallOutcome) {
        val deferred: CompletableDeferred<InstallOutcome>? = synchronized(lock) {
            if (activeSessionId != sessionId) return
            activeSessionId = -1
            pendingConfirm = null
            activeDeferred.also { activeDeferred = null }
        }
        deferred?.complete(outcome)
    }

    fun completeDirect(deferred: CompletableDeferred<InstallOutcome>, outcome: InstallOutcome) {
        synchronized(lock) {
            if (activeDeferred === deferred) {
                activeSessionId = -1
                pendingConfirm = null
                activeDeferred = null
            }
        }
        deferred.complete(outcome)
    }

    fun cancelActive(installer: PackageInstaller?, clearProvider: Boolean) {
        val sessionToAbandon: Int
        val deferred: CompletableDeferred<InstallOutcome>?
        synchronized(lock) {
            sessionToAbandon = activeSessionId
            activeSessionId = -1
            pendingConfirm = null
            if (clearProvider) activityProvider = null
            deferred = activeDeferred
            activeDeferred = null
        }
        if (sessionToAbandon != -1 && installer != null) {
            runCatching { installer.abandonSession(sessionToAbandon) }
        }
        deferred?.complete(InstallOutcome.Cancelled)
    }

    fun isActiveSession(sessionId: Int): Boolean = synchronized(lock) {
        activeSessionId != -1 && activeSessionId == sessionId
    }

    fun resumedActivity(): Activity? = synchronized(lock) {
        val activity = activityProvider?.invoke() ?: return null
        val owner = activity as? LifecycleOwner ?: return activity
        if (owner.lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED)) activity else null
    }
}

private fun launchConfirmIntent(
    activity: Activity,
    installer: PackageInstaller,
    sessionId: Int,
    confirmIntent: Intent,
) {
    if (installer.getSessionInfo(sessionId) == null) {
        InstallSessionRegistry.complete(sessionId, InstallOutcome.Cancelled)
        return
    }
    runCatching { activity.startActivity(confirmIntent) }.onFailure { error ->
        runCatching { installer.abandonSession(sessionId) }
        InstallSessionRegistry.complete(
            sessionId,
            InstallOutcome.Failed("install_failed", error.message ?: "Failed to launch installer"),
        )
    }
}

class UpdateInstallReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != InstallSessionRegistry.ACTION_INSTALL_RESULT) return
        val sessionId = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1)
        if (!InstallSessionRegistry.isActiveSession(sessionId)) return

        val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
        when (status) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> handleUserAction(context, sessionId, intent)
            PackageInstaller.STATUS_SUCCESS ->
                InstallSessionRegistry.complete(sessionId, InstallOutcome.Installed)
            PackageInstaller.STATUS_FAILURE_ABORTED -> handleAborted(sessionId, intent)
            else -> {
                val detail: String = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
                    ?: "Install failed ($status)"
                InstallSessionRegistry.complete(sessionId, InstallOutcome.Failed("install_failed", detail))
            }
        }
    }

    private fun handleUserAction(context: Context, sessionId: Int, intent: Intent) {
        val confirmIntent: Intent? = IntentCompat.getParcelableExtra(intent, Intent.EXTRA_INTENT, Intent::class.java)
        val installer = context.packageManager.packageInstaller
        if (confirmIntent == null) {
            runCatching { installer.abandonSession(sessionId) }
            InstallSessionRegistry.complete(
                sessionId,
                InstallOutcome.Failed("install_failed", "Installer returned no confirmation intent"),
            )
            return
        }
        val activity = InstallSessionRegistry.resumedActivity()
        if (activity != null) {
            launchConfirmIntent(activity, installer, sessionId, confirmIntent)
        } else {
            // Defer until the Activity resumes so Android BAL never drops the prompt silently.
            InstallSessionRegistry.storePendingConfirm(sessionId, confirmIntent)
        }
    }

    private fun handleAborted(sessionId: Int, intent: Intent) {
        // Extra is available starting from Android 16 QPR2 (API 36.1); checking by
        // extra presence handles both API 36.1 and API 37+ while staying a no-op on older APIs.
        if (intent.hasExtra(PackageInstaller.EXTRA_DEVELOPER_VERIFICATION_FAILURE_REASON)) {
            val reason = intent.getIntExtra(
                PackageInstaller.EXTRA_DEVELOPER_VERIFICATION_FAILURE_REASON,
                PackageInstaller.DEVELOPER_VERIFICATION_FAILED_REASON_UNKNOWN,
            )
            val fallback = when (reason) {
                PackageInstaller.DEVELOPER_VERIFICATION_FAILED_REASON_NETWORK_UNAVAILABLE ->
                    "Developer verification requires a network connection"
                PackageInstaller.DEVELOPER_VERIFICATION_FAILED_REASON_DEVELOPER_BLOCKED ->
                    "Install blocked by Android developer verification"
                else -> "Android developer verification failed ($reason)"
            }
            val detail: String = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
                ?.takeIf { it.isNotBlank() } ?: fallback
            InstallSessionRegistry.complete(
                sessionId,
                InstallOutcome.Failed("verification_blocked", detail),
            )
            return
        }
        InstallSessionRegistry.complete(sessionId, InstallOutcome.Cancelled)
    }
}

private object ApkVerifier {
    fun installedAbis(context: Context): List<String> {
        val apkAbi = extractApkAbi(context.applicationInfo.publicSourceDir)
            ?: mapNativeLibDirAbi(context.applicationInfo.nativeLibraryDir)
        return if (apkAbi != null) listOf(apkAbi) else Build.SUPPORTED_ABIS.toList()
    }

    private fun extractApkAbi(apkPath: String?): String? {
        if (apkPath.isNullOrEmpty()) return null
        return runCatching {
            ZipFile(File(apkPath)).use { zip ->
                val entries = zip.entries()
                var found: String? = null
                while (entries.hasMoreElements() && found == null) {
                    val name: String = entries.nextElement().name
                    if (name.startsWith("lib/") && name.endsWith(".so")) {
                        val parts = name.split('/')
                        if (parts.size == 3 && parts[1].isNotEmpty()) found = parts[1]
                    }
                }
                found
            }
        }.getOrNull()
    }

    private fun mapNativeLibDirAbi(nativeLibDir: String?): String? {
        val dirName = nativeLibDir?.let { File(it).name } ?: return null
        return when (dirName) {
            "arm64" -> "arm64-v8a"
            "arm" -> "armeabi-v7a"
            "x86_64" -> "x86_64"
            "x86" -> "x86"
            else -> null
        }
    }

    fun verify(context: Context, apkFile: File, expectedVersion: String) {
        val updatesDir = File(context.cacheDir, "updates").canonicalFile
        val canonicalApk = apkFile.canonicalFile
        if (!canonicalApk.isFile || !canonicalApk.path.startsWith(updatesDir.path + File.separator)) {
            throw SecurityException("APK path outside updates cache")
        }

        val pm = context.packageManager
        val installed = getInstalledPackageInfo(pm, context.packageName)
        val archive = getArchivePackageInfo(pm, canonicalApk.path)
        if (archive == null) {
            // An APK for a newer Android does not parse here at all.
            refuseIfNewerAndroid(canonicalApk, ApkMinSdk.of(canonicalApk))
            failVerification(canonicalApk, "Invalid or unsigned APK archive")
        }

        if (archive.packageName != context.packageName) {
            failVerification(canonicalApk, "APK package name mismatch")
        }
        if (archive.versionName != expectedVersion) {
            failVerification(canonicalApk, "APK version name mismatch")
        }
        val archiveCode = PackageInfoCompat.getLongVersionCode(archive)
        val installedCode = PackageInfoCompat.getLongVersionCode(installed)
        if (archiveCode <= installedCode) {
            failVerification(canonicalApk, "APK version code is not newer than installed")
        }

        val installedSigners = signingCertDigests(installed)
        val archiveSigners = signingCertDigests(archive)
        if (installedSigners.isEmpty() || archiveSigners != installedSigners) {
            failVerification(canonicalApk, "APK signing certificate mismatch")
        }
        refuseIfNewerAndroid(canonicalApk, archive.applicationInfo?.minSdkVersion)
    }

    // Not installed, and not kept: this device cannot run it.
    private fun refuseIfNewerAndroid(apkFile: File, minSdk: Int?) {
        try {
            ApkMinSdk.check(minSdk, Build.VERSION.SDK_INT)
        } catch (e: ApkMinSdk.NewerAndroidRequired) {
            apkFile.delete()
            throw e
        }
    }

    private fun failVerification(apkFile: File, reason: String): Nothing {
        apkFile.delete()
        throw SecurityException(reason)
    }

    private fun getInstalledPackageInfo(pm: PackageManager, packageName: String): PackageInfo {
        return when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> pm.getPackageInfo(
                packageName,
                PackageManager.PackageInfoFlags.of(PackageManager.GET_SIGNING_CERTIFICATES.toLong()),
            )
            else -> {
                @Suppress("DEPRECATION")
                pm.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
            }
        }
    }

    private fun getArchivePackageInfo(pm: PackageManager, apkPath: String): PackageInfo? {
        return when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> pm.getPackageArchiveInfo(
                apkPath,
                PackageManager.PackageInfoFlags.of(PackageManager.GET_SIGNING_CERTIFICATES.toLong()),
            )
            else -> {
                @Suppress("DEPRECATION")
                pm.getPackageArchiveInfo(apkPath, PackageManager.GET_SIGNING_CERTIFICATES)
            }
        }
    }

    private fun signingCertDigests(info: PackageInfo): Set<String> {
        val signingInfo = info.signingInfo ?: return emptySet()
        val signatures = signingInfo.apkContentsSigners ?: signingInfo.signingCertificateHistory
            ?: return emptySet()
        return signatures.map { sig ->
            val digest = MessageDigest.getInstance("SHA-256").digest(sig.toByteArray())
            digest.joinToString("") { "%02x".format(it) }
        }.toSet()
    }
}

class UpdatePlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    companion object {
        private const val REQUEST_INSTALL_PERMISSION = 2001
    }

    private lateinit var applicationContext: Context
    private lateinit var channel: MethodChannel
    private lateinit var scope: CoroutineScope

    private val httpClient = UpdateHttpClient()
    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    private var engineAttached = false

    private var activityRef: WeakReference<Activity>? = null
    private var observedLifecycle: Lifecycle? = null
    private var permissionDeferred: CompletableDeferred<Boolean>? = null

    private val lifecycleObserver = LifecycleEventObserver { _, event ->
        if (event == Lifecycle.Event.ON_RESUME) {
            val activity = activityRef?.get() ?: return@LifecycleEventObserver
            val pending = InstallSessionRegistry.takePendingConfirm() ?: return@LifecycleEventObserver
            launchConfirmIntent(
                activity,
                applicationContext.packageManager.packageInstaller,
                pending.sessionId,
                pending.intent,
            )
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
        channel = MethodChannel(binding.binaryMessenger, "${Components.PACKAGE_NAME}/update")
        channel.setMethodCallHandler(this)
        engineAttached = true
        InstallSessionRegistry.setActivityProvider { activityRef?.get() }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        engineAttached = false
        detachLifecycleObserver()
        channel.setMethodCallHandler(null)
        val cancelled = httpClient.cancelAll()
        if (cancelled.isNotEmpty()) {
            // Disconnect on IO so engine teardown on Main never triggers NetworkOnMainThread.
            CoroutineScope(Dispatchers.IO).launch {
                for (handle in cancelled) handle.disconnect()
            }
        }
        InstallSessionRegistry.cancelActive(
            applicationContext.packageManager.packageInstaller,
            clearProvider = true,
        )
        resolvePermission(false)
        scope.cancel()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        detachLifecycleObserver()
        activityRef = WeakReference(binding.activity)
        binding.addActivityResultListener(::onActivityResult)
        val lifecycle = (binding.activity as? LifecycleOwner)?.lifecycle
        if (lifecycle != null) {
            lifecycle.addObserver(lifecycleObserver)
            observedLifecycle = lifecycle
        }
    }

    override fun onDetachedFromActivityForConfigChanges() {
        detachLifecycleObserver()
        activityRef = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivity() {
        detachLifecycleObserver()
        activityRef = null
        InstallSessionRegistry.cancelActive(
            applicationContext.packageManager.packageInstaller,
            clearProvider = false,
        )
        resolvePermission(false)
    }

    private fun detachLifecycleObserver() {
        observedLifecycle?.removeObserver(lifecycleObserver)
        observedLifecycle = null
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            UpdateMethod.SUPPORTED_ABIS -> result.success(ApkVerifier.installedAbis(applicationContext))
            UpdateMethod.CAN_REQUEST_PACKAGE_INSTALLS -> result.success(canInstallPackages())
            UpdateMethod.REQUEST_INSTALL_PERMISSION -> handleRequestInstallPermission(result)
            UpdateMethod.INSTALL_APK -> handleInstallApk(call, result)
            UpdateMethod.DIRECT_GET -> handleDirectGet(call, result)
            UpdateMethod.DIRECT_DOWNLOAD -> handleDirectDownload(call, result)
            UpdateMethod.CANCEL_DIRECT_DOWNLOAD -> handleCancelDirectDownload(call, result)
            else -> result.notImplemented()
        }
    }

    private fun handleDirectGet(call: MethodCall, result: Result) {
        val url = call.argument<String>("url")
        if (url.isNullOrEmpty()) {
            result.error("invalid_args", "url is required", null)
            return
        }
        val rawHeaders = call.argument<Map<*, *>>("headers").orEmpty()
        val headers = buildMap {
            for ((k, v) in rawHeaders) {
                if (k is String && v is String) put(k, v)
            }
        }
        scope.launch {
            try {
                val res = httpClient.getText(applicationContext, url, headers)
                withContext(Dispatchers.Main) {
                    result.success(mapOf("statusCode" to res.statusCode, "body" to res.body))
                }
            } catch (e: DirectHttpError) {
                withContext(Dispatchers.Main) { result.error(e.code, e.message, null) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error("transport_error", e.message ?: "Network error", null)
                }
            }
        }
    }

    private fun handleDirectDownload(call: MethodCall, result: Result) {
        val id = call.argument<String>("id")
        val url = call.argument<String>("url")
        val destPath = call.argument<String>("destPath")
        val userAgent = call.argument<String>("userAgent").orEmpty()
        val maxBytes = call.argument<Number>("maxBytes")?.toLong() ?: 0L
        val expectedSize = call.argument<Number>("expectedSize")?.toLong() ?: 0L
        if (id.isNullOrEmpty() || url.isNullOrEmpty() || destPath.isNullOrEmpty()) {
            result.error("invalid_args", "id, url, and destPath are required", null)
            return
        }
        if (!scope.isActive) {
            result.error("cancelled", "Download cancelled", null)
            return
        }
        val handle = try {
            httpClient.beginDownload(id)
        } catch (e: DirectHttpError) {
            result.error(e.code, e.message, null)
            return
        }
        scope.launch {
            try {
                val request = DirectDownloadRequest(
                    id = id,
                    url = url,
                    destPath = destPath,
                    userAgent = userAgent,
                    maxBytes = maxBytes,
                    expectedSize = expectedSize,
                )
                val res = httpClient.downloadFile(applicationContext, request, handle) { received, total ->
                    emitDownloadProgress(id, received, total)
                }
                withContext(Dispatchers.Main) {
                    result.success(
                        mapOf(
                            "statusCode" to res.statusCode,
                            "bytes" to res.bytes,
                            "body" to res.body,
                        ),
                    )
                }
            } catch (e: DirectHttpError) {
                withContext(Dispatchers.Main) { result.error(e.code, e.message, null) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error("transport_error", e.message ?: "Network error", null)
                }
            }
        }
    }

    private fun handleCancelDirectDownload(call: MethodCall, result: Result) {
        val id = call.argument<String>("id")
        if (!id.isNullOrEmpty()) {
            val handle = httpClient.markDownloadCancelled(id)
            if (handle != null) {
                scope.launch { handle.disconnect() }
            }
        }
        result.success(true)
    }

    private fun emitDownloadProgress(id: String, received: Long, total: Long) {
        if (!engineAttached) return
        mainHandler.post {
            if (!engineAttached) return@post
            runCatching {
                channel.invokeMethod(
                    UpdateMethod.DOWNLOAD_PROGRESS,
                    mapOf("id" to id, "received" to received, "total" to total),
                )
            }
        }
    }

    private fun canInstallPackages(): Boolean {
        return applicationContext.packageManager.canRequestPackageInstalls()
    }

    private fun handleRequestInstallPermission(result: Result) {
        if (canInstallPackages()) {
            result.success(true)
            return
        }
        val activity = activityRef?.get()
        if (activity == null) {
            result.success(false)
            return
        }
        resolvePermission(false)
        val deferred = CompletableDeferred<Boolean>()
        permissionDeferred = deferred
        val intent = Intent(
            Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
            Uri.parse("package:${applicationContext.packageName}"),
        )
        runCatching {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, REQUEST_INSTALL_PERMISSION)
        }.onFailure {
            resolvePermission(false)
        }
        scope.launch {
            val granted = deferred.await()
            withContext(Dispatchers.Main) { result.success(granted) }
        }
    }

    private fun handleInstallApk(call: MethodCall, result: Result) {
        val path = call.argument<String>("path")
        val expectedVersion = call.argument<String>("expectedVersion")
        val preflightError: Pair<String, String>? = when {
            path.isNullOrEmpty() || expectedVersion.isNullOrEmpty() ->
                "invalid_args" to "path and expectedVersion are required"
            !canInstallPackages() ->
                "permission_denied" to "Install unknown apps permission required"
            else -> null
        }
        if (preflightError != null) {
            result.error(preflightError.first, preflightError.second, null)
            return
        }
        if (!scope.isActive) {
            result.success("cancelled")
            return
        }
        val installer = applicationContext.packageManager.packageInstaller
        val deferred = InstallSessionRegistry.tryBegin(installer)
        if (deferred == null) {
            result.error("already_installing", "An update install is already in progress", null)
            return
        }

        scope.launch {
            val outcome = runInstall(installer, deferred, File(path!!), expectedVersion!!)
            withContext(Dispatchers.Main) {
                when (outcome) {
                    InstallOutcome.Installed -> result.success("installed")
                    InstallOutcome.Cancelled -> result.success("cancelled")
                    is InstallOutcome.Failed -> result.error(outcome.code, outcome.message, outcome.details)
                }
            }
        }
    }

    private suspend fun runInstall(
        installer: PackageInstaller,
        deferred: CompletableDeferred<InstallOutcome>,
        apkFile: File,
        expectedVersion: String,
    ): InstallOutcome {
        val outcome: InstallOutcome? = try {
            ApkVerifier.verify(applicationContext, apkFile, expectedVersion)
            when {
                !InstallSessionRegistry.isActive(deferred) -> InstallOutcome.Cancelled
                else -> stageAndCommitSession(installer, apkFile, deferred)
            }
        } catch (e: ApkMinSdk.NewerAndroidRequired) {
            InstallOutcome.Failed(
                "needs_newer_android",
                e.message ?: "A newer Android is needed",
                mapOf("minSdk" to e.minSdk, "deviceSdk" to e.deviceSdk),
            ).also { InstallSessionRegistry.completeDirect(deferred, it) }
        } catch (e: SecurityException) {
            InstallOutcome.Failed("verification_failed", e.message ?: "APK verification failed").also {
                InstallSessionRegistry.completeDirect(deferred, it)
            }
        } catch (e: Exception) {
            InstallOutcome.Failed("install_failed", e.message ?: "APK verification failed").also {
                InstallSessionRegistry.completeDirect(deferred, it)
            }
        }
        return outcome ?: deferred.await()
    }

    private fun stageAndCommitSession(
        installer: PackageInstaller,
        apkFile: File,
        deferred: CompletableDeferred<InstallOutcome>,
    ): InstallOutcome? {
        var session: PackageInstaller.Session? = null
        try {
            val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL).apply {
                setAppPackageName(applicationContext.packageName)
                setSize(apkFile.length())
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
                }
            }
            val sessionId = installer.createSession(params)
            if (!InstallSessionRegistry.attachSession(deferred, sessionId)) {
                runCatching { installer.abandonSession(sessionId) }
                return InstallOutcome.Cancelled
            }
            session = installer.openSession(sessionId)
            apkFile.inputStream().use { input ->
                session.openWrite("base.apk", 0, apkFile.length()).use { output ->
                    input.copyTo(output)
                    session.fsync(output)
                }
            }
            val callbackIntent = Intent(applicationContext, UpdateInstallReceiver::class.java).apply {
                action = InstallSessionRegistry.ACTION_INSTALL_RESULT
            }
            val pendingFlags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
            val pending = PendingIntent.getBroadcast(applicationContext, sessionId, callbackIntent, pendingFlags)
            if (!InstallSessionRegistry.commitIfActive(deferred, session, pending.intentSender)) {
                runCatching { session.abandon() }
                runCatching { session.close() }
                session = null
                return InstallOutcome.Cancelled
            }
            session.close()
            session = null
            return null
        } catch (e: Exception) {
            runCatching { session?.abandon() }
            runCatching { session?.close() }
            val failed = InstallOutcome.Failed("install_failed", e.message ?: "Failed to stage APK")
            InstallSessionRegistry.completeDirect(deferred, failed)
            return failed
        }
    }

    private fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_INSTALL_PERMISSION) return false
        resolvePermission(canInstallPackages())
        return true
    }

    private fun resolvePermission(granted: Boolean) {
        permissionDeferred?.complete(granted)
        permissionDeferred = null
    }
}
