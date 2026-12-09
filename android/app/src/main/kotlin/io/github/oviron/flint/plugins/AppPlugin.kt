package io.github.oviron.flint.plugins

import android.Manifest
import android.app.Activity
import android.app.ActivityManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.VpnService
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.ContextCompat.getSystemService
import io.github.oviron.flint.AppIconHelper
import io.github.oviron.flint.AutoStartReceiver
import io.github.oviron.flint.CorePort
import io.github.oviron.flint.common.Components
import io.github.oviron.flint.invokeMethodOnMainThread
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.QuickTile
import io.github.oviron.flint.getPackageIconPath
import io.github.oviron.flint.healthStatsJson
import io.github.oviron.flint.models.Package
import io.github.oviron.flint.requestBatteryExemptionOnce
import io.github.oviron.flint.seedGeoDatabases
import io.github.oviron.flint.showToast
import io.github.oviron.flint.common.gson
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
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File
import java.lang.ref.WeakReference

// Method-name constants, mirrored on the Dart side in
// lib/plugins/method_names.dart. Renames here MUST land in the same PR
// as the Dart-side rename, or the bridge silently breaks.
private object AppMethod {
    const val EXIT = "exit"
    const val UNDERLYING_NETWORK = "underlyingNetwork"
    const val GET_UNDERLYING_NETWORK = "getUnderlyingNetwork"
    const val MOVE_TASK_TO_BACK = "moveTaskToBack"
    const val UPDATE_EXCLUDE_FROM_RECENTS = "updateExcludeFromRecents"
    const val INIT_SHORTCUTS = "initShortcuts"
    const val GET_PACKAGES = "getPackages"
    const val GET_PACKAGE_ICON = "getPackageIcon"
    const val TIP = "tip"
    const val IS_AUTO_START_ENABLED = "isAutoStartEnabled"
    const val SET_AUTO_START_ENABLED = "setAutoStartEnabled"
    const val GET_LOG_DIRECTORY = "getLogDirectory"
    const val REQUEST_LOCAL_NETWORK_PERMISSION = "requestLocalNetworkPermission"
    const val OPEN_FILE = "openFile"
    const val GET_HEALTH_STATS = "getHealthStats"
    const val REQUEST_ADD_TILE = "requestAddTile"
    const val IS_INSTALLED_APPS_PERMISSION_MISSING = "isInstalledAppsPermissionMissing"
    const val IS_PIRATE_ICON_ENABLED = "isPirateIconEnabled"
    const val SET_PIRATE_ICON_ENABLED = "setPirateIconEnabled"
    const val REQUEST_BATTERY_EXEMPTION = "requestBatteryExemption"
    const val GET_CORE_PORTS = "getCorePorts"
    const val SET_CORE_PORTS = "setCorePorts"
    const val SEED_GEO_DATABASES = "seedGeoDatabases"
}

private const val GET_INSTALLED_APPS = "com.android.permission.GET_INSTALLED_APPS"

// vivo, OPPO and Xiaomi hide most apps behind a vendor runtime permission; stock Android has none.
private fun isInstalledAppsPermissionMissing(): Boolean {
    val packageManager = GlobalState.application.packageManager
    try {
        packageManager.getPermissionInfo(GET_INSTALLED_APPS, 0)
    } catch (_: PackageManager.NameNotFoundException) {
        return false
    }
    return packageManager.checkPermission(GET_INSTALLED_APPS, GlobalState.application.packageName) !=
        PackageManager.PERMISSION_GRANTED
}

private fun handleLauncherIconCall(
    context: Context,
    activity: Activity?,
    call: MethodCall,
    result: Result,
): Boolean {
    return when (call.method) {
        AppMethod.IS_PIRATE_ICON_ENABLED -> {
            result.success(context.isPirateIconEnabled())
            true
        }

        AppMethod.SET_PIRATE_ICON_ENABLED -> {
            val enabled = call.arguments as Boolean
            AppIconHelper.applyPirateIcon(context, activity, enabled)
            result.success(true)
            true
        }

        // Asked by the app after the first check of a started tunnel.
        AppMethod.REQUEST_BATTERY_EXEMPTION -> {
            activity?.let(::requestBatteryExemptionOnce)
            result.success(true)
            true
        }

        // A call of the app's made the core open its port: the ports it holds now.
        AppMethod.SET_CORE_PORTS -> {
            CorePort.record((call.arguments as List<*>).filterIsInstance<Int>().toSet())
            result.success(true)
            true
        }

        else -> false
    }
}

// Calls that only read something now; false for any other.
private fun handleQueryCall(
    call: MethodCall,
    result: Result,
    context: Context,
    underlying: UnderlyingNetworkWatcher?,
): Boolean {
    val answer: Any? = when (call.method) {
        AppMethod.GET_UNDERLYING_NETWORK -> underlying?.current() ?: ""
        AppMethod.IS_INSTALLED_APPS_PERMISSION_MISSING -> isInstalledAppsPermissionMissing()
        AppMethod.GET_HEALTH_STATS -> context.healthStatsJson()
        AppMethod.GET_CORE_PORTS -> CorePort.owned().toList()
        else -> return false
    }
    result.success(answer)
    return true
}

// Before the core's init: the copy of the bundled geo databases it reads.
private fun seedGeoDatabases(context: Context, scope: CoroutineScope, result: Result) {
    scope.launch(Dispatchers.IO) {
        val seeded = context.seedGeoDatabases()
        withContext(Dispatchers.Main) { result.success(seeded) }
    }
}

class AppPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    private lateinit var applicationContext: Context

    companion object {
        const val VPN_PERMISSION_REQUEST_CODE = 1001
        const val START_PERMISSIONS_REQUEST_CODE = 1002
        const val LOCAL_NETWORK_REQUEST_CODE = 1003
    }

    private var activityRef: WeakReference<Activity>? = null

    val activity: Activity?
        get() = activityRef?.get()

    private lateinit var channel: MethodChannel

    private var underlyingNetworks: UnderlyingNetworkWatcher? = null

    private lateinit var scope: CoroutineScope

    @Volatile
    private var vpnConsent: CompletableDeferred<Boolean>? = null

    private var startPermissionsCallback: (() -> Unit)? = null

    private var localNetworkCallback: ((Boolean) -> Unit)? = null

    private val packages = mutableListOf<Package>()
    private val packagesLock = Any()
    private var packagesPermissionMissing = false

    private var startPermissionsAsked: Boolean = false

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            AppMethod.MOVE_TASK_TO_BACK -> {
                activityRef?.get()?.moveTaskToBack(true)
                result.success(true)
            }

            AppMethod.UPDATE_EXCLUDE_FROM_RECENTS -> {
                val value = call.argument<Boolean>("value")
                updateExcludeFromRecents(value)
                result.success(true)
            }

            AppMethod.INIT_SHORTCUTS -> {
                initShortcuts(call.arguments as String)
                result.success(true)
            }

            AppMethod.GET_PACKAGES -> {
                scope.launch {
                    result.success(getPackagesToJson())
                }
            }

            AppMethod.REQUEST_LOCAL_NETWORK_PERMISSION -> {
                requestLocalNetworkPermission { result.success(it) }
            }

            AppMethod.GET_PACKAGE_ICON -> {
                handleGetPackageIcon(call, result)
            }

            AppMethod.TIP -> {
                GlobalState.application.showToast(call.argument<String>("message"))
                result.success(true)
            }

            AppMethod.IS_AUTO_START_ENABLED -> {
                val context = applicationContext
                val enabled = context.packageManager.getComponentEnabledSetting(
                    ComponentName(context, AutoStartReceiver::class.java)
                ).and(PackageManager.COMPONENT_ENABLED_STATE_ENABLED) != 0
                result.success(enabled)
            }

            AppMethod.SET_AUTO_START_ENABLED -> {
                val enabled = call.arguments as Boolean
                val context = applicationContext
                val value = if (enabled) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                else PackageManager.COMPONENT_ENABLED_STATE_DISABLED
                context.packageManager.setComponentEnabledSetting(
                    ComponentName(context, AutoStartReceiver::class.java),
                    value,
                    PackageManager.DONT_KILL_APP
                )
                result.success(true)
            }

            AppMethod.SEED_GEO_DATABASES -> seedGeoDatabases(applicationContext, scope, result)

            AppMethod.GET_LOG_DIRECTORY -> {
                // App-scoped external; no MANAGE_EXTERNAL_STORAGE needed.
                val dir = File(applicationContext.getExternalFilesDir(null), "Flint")
                if (!dir.exists()) dir.mkdirs()
                result.success(dir.absolutePath)
            }

            AppMethod.REQUEST_ADD_TILE -> {
                val label = call.arguments<String>().orEmpty()
                QuickTile.requestAdd(activityRef?.get(), label) { code ->
                    scope.launch(Dispatchers.Main) { result.success(code) }
                }
            }

            else -> {
                if (!handleQueryCall(call, result, applicationContext, underlyingNetworks) &&
                    !handleLauncherIconCall(applicationContext, activityRef?.get(), call, result)
                ) {
                    result.notImplemented()
                }
            }
        }
    }


    private fun handleGetPackageIcon(call: MethodCall, result: Result) {
        scope.launch {
            val packageName = call.argument<String>("packageName")
            if (packageName == null) {
                result.success("")
                return@launch
            }
            val path = GlobalState.application.packageManager.getPackageIconPath(packageName)
            result.success(path)
        }
    }

    private fun initShortcuts(label: String) {
        AppIconHelper.updateToggleShortcut(
            GlobalState.application,
            label,
            GlobalState.application.isPirateIconEnabled(),
        )
    }

    private fun updateExcludeFromRecents(value: Boolean?) {
        val am = getSystemService(GlobalState.application, ActivityManager::class.java)
        val task = am?.appTasks?.firstOrNull {
            it.taskInfo?.taskId == activityRef?.get()?.taskId
        }
        task?.setExcludeFromRecents(value == true)
    }


    private fun getPackages(): List<Package> {
        synchronized(packagesLock) {
            val permissionMissing = isInstalledAppsPermissionMissing()
            if (packagesPermissionMissing && !permissionMissing) packages.clear()
            if (packages.isNotEmpty()) return packages.toList()
            packagesPermissionMissing = permissionMissing
            val packageManager = GlobalState.application.packageManager
                ?: return emptyList()
            packageManager.getInstalledPackages(
                PackageManager.GET_META_DATA or PackageManager.GET_PERMISSIONS,
            ).filter {
                it.packageName != GlobalState.application.packageName && it.packageName != "android"
            }.map {
                Package(
                    packageName = it.packageName,
                    label = it.applicationInfo?.loadLabel(packageManager).toString(),
                    system = (it.applicationInfo?.flags?.and(ApplicationInfo.FLAG_SYSTEM)) != 0,
                    lastUpdateTime = it.lastUpdateTime,
                    internet = it.requestedPermissions?.contains(Manifest.permission.INTERNET) == true,
                )
            }.let { packages.addAll(it) }
            return packages.toList()
        }
    }

    private suspend fun getPackagesToJson(): String {
        return withContext(Dispatchers.Default) {
            gson.toJson(getPackages())
        }
    }

    // Asked once per process; a denial still lets the VPN start.
    fun requestStartPermissions(callBack: () -> Unit) {
        startPermissionsCallback = callBack
        // ACCESS_LOCAL_NETWORK: from target 37 the core's DIRECT dials and allow-lan inbound
        // to LAN addresses are blocked without it.
        val wanted = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                add(Manifest.permission.POST_NOTIFICATIONS)
            }
            if (Build.VERSION.SDK_INT >= 37) add(Manifest.permission.ACCESS_LOCAL_NETWORK)
        }
        val missing = wanted.filter {
            ContextCompat.checkSelfPermission(GlobalState.application, it) !=
                PackageManager.PERMISSION_GRANTED
        }
        val activity = activityRef?.get()
        if (missing.isEmpty() || startPermissionsAsked || activity == null) {
            invokeStartPermissionsCallback()
            return
        }
        ActivityCompat.requestPermissions(
            activity, missing.toTypedArray(), START_PERMISSIONS_REQUEST_CODE
        )
    }

    // A subscription on a LAN host is fetched before any VPN start has asked for it.
    private fun requestLocalNetworkPermission(callBack: (Boolean) -> Unit) {
        if (Build.VERSION.SDK_INT < 37 || ContextCompat.checkSelfPermission(
                GlobalState.application, Manifest.permission.ACCESS_LOCAL_NETWORK
            ) == PackageManager.PERMISSION_GRANTED
        ) {
            callBack(true)
            return
        }
        val activity = activityRef?.get()
        if (activity == null || localNetworkCallback != null) {
            callBack(false)
            return
        }
        localNetworkCallback = callBack
        ActivityCompat.requestPermissions(
            activity, arrayOf(Manifest.permission.ACCESS_LOCAL_NETWORK), LOCAL_NETWORK_REQUEST_CODE
        )
    }

    fun invokeStartPermissionsCallback() {
        startPermissionsCallback?.invoke()
        startPermissionsCallback = null
    }

    suspend fun prepareVpn(): Boolean {
        val intent = VpnService.prepare(GlobalState.application) ?: return true
        val activity = activityRef?.get() ?: return false
        val consent = CompletableDeferred<Boolean>()
        vpnConsent?.complete(false)
        vpnConsent = consent
        withContext(Dispatchers.Main) {
            activity.startActivityForResult(intent, VPN_PERMISSION_REQUEST_CODE)
        }
        return consent.await()
    }

    private fun resolveVpnConsent(granted: Boolean) {
        vpnConsent?.complete(granted)
        vpnConsent = null
    }


    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = flutterPluginBinding.applicationContext
        // SupervisorJob: one failing call must not cancel the others in flight.
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
        channel =
            MethodChannel(flutterPluginBinding.binaryMessenger, "${Components.PACKAGE_NAME}/app")
        channel.setMethodCallHandler(this)
        underlyingNetworks = UnderlyingNetworkWatcher(applicationContext) { id ->
            channel.invokeMethodOnMainThread<Any>(AppMethod.UNDERLYING_NETWORK, id)
        }.also { it.start() }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        underlyingNetworks?.stop()
        underlyingNetworks = null
        channel.setMethodCallHandler(null)
        scope.cancel()
        // Drop the cached package list; engine may reattach to a different
        // FlutterEngine instance with a different installed-package snapshot
        // (or the user installed/removed apps while the engine was detached).
        synchronized(packagesLock) {
            packages.clear()
        }
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityRef = WeakReference(binding.activity)
        binding.addActivityResultListener(::onActivityResult)
        binding.addRequestPermissionsResultListener(::onRequestPermissionsResultListener)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityRef = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivity() {
        channel.invokeMethod(AppMethod.EXIT, null)
        activityRef = null
        resolveVpnConsent(false)
        startPermissionsCallback = null
        localNetworkCallback?.invoke(false)
        localNetworkCallback = null
    }

    private fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != VPN_PERMISSION_REQUEST_CODE) return false
        resolveVpnConsent(resultCode == Activity.RESULT_OK)
        return true
    }

    private fun onRequestPermissionsResultListener(
        requestCode: Int, permissions: Array<String>, grantResults: IntArray
    ): Boolean {
        when (requestCode) {
            START_PERMISSIONS_REQUEST_CODE -> {
                startPermissionsAsked = true
                invokeStartPermissionsCallback()
            }

            LOCAL_NETWORK_REQUEST_CODE -> {
                localNetworkCallback?.invoke(
                    grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
                )
                localNetworkCallback = null
            }

            else -> return false
        }
        return true
    }
}
