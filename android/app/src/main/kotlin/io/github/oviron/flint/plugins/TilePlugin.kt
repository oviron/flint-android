package io.github.oviron.flint.plugins

import io.github.oviron.flint.common.Components
import io.github.oviron.flint.common.RunCause
import io.github.oviron.flint.invokeMethodOnMainThread
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class TilePlugin : FlutterPlugin, MethodChannel.MethodCallHandler {

    private lateinit var channel: MethodChannel

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel =
            MethodChannel(flutterPluginBinding.binaryMessenger, "${Components.PACKAGE_NAME}/tile")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    // [restoring]: a recovery start, which Dart starts without a toast. [request]
    // numbers the start for Dart to echo in its own start (State.handleStartService).
    fun handleStart(restoring: Boolean, request: Long, cause: RunCause) {
        channel.invokeMethodOnMainThread<Any>("start", tileStartPayload(restoring, request, cause))
    }

    // [request]: for Dart to echo in its stop.
    fun handleStop(request: Long) {
        channel.invokeMethodOnMainThread<Any>("stop", request)
    }


    // Only Kotlin calls on this channel; Dart answers them and has nothing to ask.
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) = result.notImplemented()
}

// A network rule's start carries its decision's number ("decision"), so Dart
// drops it once a later decision does not want the VPN on; any other, none.
internal fun tileStartPayload(restoring: Boolean, request: Long, cause: RunCause): Map<String, Any?> =
    mapOf("restoring" to restoring, "request" to request, "decision" to (cause as? RunCause.Engine)?.decision)
