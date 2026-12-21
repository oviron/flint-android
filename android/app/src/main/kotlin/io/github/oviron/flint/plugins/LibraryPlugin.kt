package io.github.oviron.flint.plugins

import android.content.Context
import android.os.Build
import io.github.oviron.flint.AarInstaller
import io.github.oviron.flint.BuildConfig
import io.github.oviron.flint.Service
import io.github.oviron.flint.common.ActiveLibs
import io.github.oviron.flint.common.Components
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result
import io.github.oviron.flint.service.CoreRegistry
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File
import java.io.IOException

// Method-name constants, mirrored on the Dart side in lib/plugins/method_names.dart
// (LibraryMethod). Renames here MUST land in the same PR as the Dart-side rename.
private object LibraryMethod {
    const val EXPECTED_BRIDGE_ABI = "expectedBridgeAbi"
    const val BUNDLED_VERSIONS = "bundledVersions"
    const val DEVICE_ABI = "deviceAbi"
    const val LIST_INSTALLED = "listInstalled"
    const val ACTIVE_DIRS = "activeDirs"
    const val INSTALL_FROM_AAR = "installFromAar"
    const val SET_ACTIVE = "setActive"
    const val CLEAR_ACTIVE = "clearActive"
    const val CLEAR_LOAD_FAILURE = "clearLoadFailure"
    const val DELETE_INSTALLED = "deleteInstalled"
    const val RUNNING_CORE = "runningCore"
    const val SELECTED_ENGINE = "selectedEngine"
    const val SET_SELECTED_ENGINE = "setSelectedEngine"
}

class LibraryPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var applicationContext: Context
    private lateinit var channel: MethodChannel
    private lateinit var scope: CoroutineScope

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
        channel = MethodChannel(binding.binaryMessenger, "${Components.PACKAGE_NAME}/library")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            LibraryMethod.EXPECTED_BRIDGE_ABI -> result.success(
                mapOf(
                    ActiveLibs.MIHOMO to CoreRegistry.forLabel(ActiveLibs.MIHOMO).expectedBridgeAbi,
                    ActiveLibs.CONCORD to CoreRegistry.forLabel(ActiveLibs.CONCORD).expectedBridgeAbi,
                )
            )

            LibraryMethod.BUNDLED_VERSIONS -> result.success(bundledVersions())

            LibraryMethod.DEVICE_ABI ->
                result.success(Build.SUPPORTED_ABIS.firstOrNull() ?: "")

            LibraryMethod.LIST_INSTALLED -> result.success(listInstalled())

            LibraryMethod.ACTIVE_DIRS -> result.success(
                mapOf(
                    ActiveLibs.MIHOMO to
                        ActiveLibs.dirFor(applicationContext, ActiveLibs.MIHOMO, ActiveLibs.MIHOMO_SO),
                    ActiveLibs.CONCORD to
                        ActiveLibs.dirFor(applicationContext, ActiveLibs.CONCORD, ActiveLibs.CONCORD_SO),
                )
            )

            LibraryMethod.SET_ACTIVE -> written(result) {
                ActiveLibs.setActive(
                    applicationContext,
                    call.argument<String>("label")!!,
                    call.argument<String>("dir"),
                )
            }

            LibraryMethod.CLEAR_ACTIVE -> written(result) {
                ActiveLibs.setActive(applicationContext, call.argument<String>("label")!!, null)
            }

            LibraryMethod.CLEAR_LOAD_FAILURE -> written(result) {
                ActiveLibs.clearFailure(applicationContext, call.argument<String>("label")!!)
            }

            LibraryMethod.INSTALL_FROM_AAR -> handleInstall(call, result)

            LibraryMethod.RUNNING_CORE -> scope.launch {
                val info = Service.loadedCore()
                withContext(Dispatchers.Main) { result.success(info) }
            }

            LibraryMethod.SELECTED_ENGINE -> scope.launch {
                val engine = ActiveLibs.selectedEngine(
                    applicationContext,
                    ActiveLibs.defaultEngineForPackage(applicationContext.packageName),
                )
                withContext(Dispatchers.Main) { result.success(engine) }
            }

            LibraryMethod.SET_SELECTED_ENGINE -> {
                val label = call.argument<String>("label")
                if (label != ActiveLibs.CONCORD && label != ActiveLibs.MIHOMO) {
                    result.error("invalid_arg", "Unknown core label: $label", null)
                } else {
                    written(result) {
                        ActiveLibs.setSelectedEngine(applicationContext, label)
                    }
                }
            }

            LibraryMethod.DELETE_INSTALLED -> {
                val ok = runCatching { File(call.argument<String>("dir")!!).deleteRecursively() }
                    .getOrDefault(false)
                result.success(ok)
            }

            else -> result.notImplemented()
        }
    }

    private fun handleInstall(call: MethodCall, result: Result) {
        val aarPath = call.argument<String>("aarPath")!!
        val ascPath = call.argument<String>("ascPath")!!
        val sigPath = call.argument<String>("sigPath")!!
        val sha = call.argument<String>("sha256")!!
        val label = call.argument<String>("label")!!
        val version = call.argument<String>("version")!!
        scope.launch {
            try {
                val abi = Build.SUPPORTED_ABIS.firstOrNull() ?: error("no supported ABI")
                val requiredSo = ActiveLibs.requiredSoFor(label)
                val dir = AarInstaller.install(
                    applicationContext,
                    AarInstaller.InstallSpec(
                        aar = File(aarPath),
                        asc = File(ascPath),
                        expectedSha256 = sha,
                        abi = abi,
                        requiredSo = requiredSo,
                        dirName = "$label-v$version",
                        version = version,
                        sig = File(sigPath),
                    ),
                )
                withContext(Dispatchers.Main) { result.success(dir.absolutePath) }
            } catch (e: Throwable) {
                withContext(Dispatchers.Main) { result.error("install_failed", e.message, null) }
            }
        }
    }

    // A selection not written is not made: Dart hears it failed.
    private fun written(result: Result, write: () -> Unit) {
        try {
            write()
            result.success(true)
        } catch (e: IOException) {
            result.error("write_failed", e.message, null)
        }
    }

    // Only cores that can be loaded count as installed (ActiveLibs.installed).
    private fun listInstalled(): List<Map<String, Any>> {
        return ActiveLibs.installed(applicationContext)
            .mapNotNull { d ->
                val sep = d.name.indexOf("-v")
                if (sep <= 0) return@mapNotNull null
                mapOf(
                    "label" to d.name.substring(0, sep),
                    "version" to d.name.substring(sep + 2),
                    "dir" to d.absolutePath,
                    "sizeBytes" to d.walkTopDown().filter { it.isFile }.map { it.length() }.sum(),
                )
            }
    }

    private fun bundledVersions(): Map<String, String> = buildMap {
        put(ActiveLibs.MIHOMO, BuildConfig.BUNDLED_MIHOMO_VERSION)
        if (BuildConfig.BUNDLED_CONCORD_VERSION.isNotEmpty()) {
            put(ActiveLibs.CONCORD, BuildConfig.BUNDLED_CONCORD_VERSION)
        }
    }
}
