package io.github.oviron.flint.plugins

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.github.oviron.flint.common.Components
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.networkrules.NetworkRulesPreview
import io.github.oviron.flint.networkrules.NetworkRulesController
import io.github.oviron.flint.networkrules.NetworkRulesManager
import io.github.oviron.flint.networkrules.NetworkRulesStatus
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// Method names mirrored in lib/plugins/method_names.dart; renames must land in
// the same PR as the Dart side or the bridge silently breaks.
private object NetworkRulesMethod {
    const val SET_ENABLED = "setEnabled"
    const val GET_STATUS = "getStatus"
    const val REEVALUATE = "reevaluate"
    const val RESUME_AUTOMATION = "resumeAutomation"
    const val STATUS_CHANGED = "statusChanged"
    const val SWITCH_PROFILE = "switchProfile"
    const val SWITCH_SETTLED = "switchSettled"
    const val SWITCH_DROPPED = "switchDropped"
    const val PREVIEW = "preview"
}

class NetworkRulesPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var applicationContext: Context
    private lateinit var channel: MethodChannel
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        channel = MethodChannel(
            binding.binaryMessenger,
            "${Components.PACKAGE_NAME}/network_rules",
        )
        channel.setMethodCallHandler(this)
        NetworkRulesController.statusListener = { pushStatus(it) }
        NetworkRulesController.profileSwitchListener = { profileId, request, start, number ->
            pushSwitchProfile(switchPayload(profileId, request, start, number))
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        NetworkRulesController.statusListener = null
        NetworkRulesController.profileSwitchListener = null
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            NetworkRulesMethod.SET_ENABLED -> {
                val enabled = call.arguments as? Boolean ?: false
                if (enabled) {
                    NetworkRulesManager.start(applicationContext)
                } else {
                    NetworkRulesManager.stop(applicationContext)
                }
                result.success(true)
            }

            NetworkRulesMethod.GET_STATUS -> result.success(
                NetworkRulesController.status?.let(::statusPayload),
            )

            NetworkRulesMethod.REEVALUATE -> {
                NetworkRulesController.reevaluate()
                result.success(true)
            }

            NetworkRulesMethod.RESUME_AUTOMATION -> {
                NetworkRulesController.resumeAutomation()
                result.success(true)
            }

            // {request, profileId}: where a switch the engine handed over ended.
            NetworkRulesMethod.SWITCH_SETTLED -> {
                val request = call.argument<Number>("request")?.toLong()
                if (request != null) {
                    NetworkRulesController.switchSettled(request, call.argument<Number>("profileId")?.toLong())
                }
                result.success(request != null)
            }

            // {request, profileId}: a switch the engine handed over, dropped in
            // its turn, and the profile that runs.
            NetworkRulesMethod.SWITCH_DROPPED -> {
                val request = call.argument<Number>("request")?.toLong()
                if (request != null) {
                    NetworkRulesController.switchDropped(request, call.argument<Number>("profileId")?.toLong())
                }
                result.success(request != null)
            }

            // {mirror, type, ssid}: what the rules decide there, before the
            // service has reported.
            NetworkRulesMethod.PREVIEW -> result.success(
                NetworkRulesPreview.answer(
                    call.argument<String>("mirror").orEmpty(),
                    call.argument<String>("type"),
                    call.argument<String>("ssid"),
                ),
            )

            else -> result.notImplemented()
        }
    }

    private fun pushStatus(status: NetworkRulesStatus) {
        mainHandler.post {
            try {
                channel.invokeMethod(NetworkRulesMethod.STATUS_CHANGED, statusPayload(status))
            } catch (e: Throwable) {
                GlobalState.log("NetworkRulesPlugin push failed: $e")
            }
        }
    }

    private fun pushSwitchProfile(payload: Map<String, Any>) {
        mainHandler.post {
            try {
                channel.invokeMethod(NetworkRulesMethod.SWITCH_PROFILE, payload)
            } catch (e: Throwable) {
                GlobalState.log("NetworkRulesPlugin switchProfile push failed: $e")
            }
        }
    }
}

// [request] names the switch for Dart to echo in its start, stop and
// switchSettled; [start]: Dart starts the tunnel once the switch has ended,
// unless a decision after [number] does not want it on.
internal fun switchPayload(profileId: Long, request: Long, start: Boolean, number: Long): Map<String, Any> =
    mapOf("profileId" to profileId, "request" to request, "start" to start, "number" to number)

internal fun statusPayload(status: NetworkRulesStatus): Map<String, Any?> = mapOf(
    "type" to status.type.name,
    "ssid" to status.ssid,
    "decision" to status.decision.name,
    "reason" to status.reason,
    "ruleId" to status.ruleId,
    "override" to status.override?.name,
    "number" to status.number,
    "profileId" to status.profileId,
    "held" to status.held,
)
