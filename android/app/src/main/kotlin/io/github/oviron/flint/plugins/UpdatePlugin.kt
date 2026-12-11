package io.github.oviron.flint.plugins

import android.app.Activity
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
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
