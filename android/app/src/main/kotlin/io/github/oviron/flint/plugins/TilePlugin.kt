package io.github.oviron.flint.plugins

import io.github.oviron.flint.common.Components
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
    // numbers the start for Dart to echo in its own start (State.handleStartService);
    // tile.dart reads the arguments as the boolean alone, so the number goes along
    // only once it reads {restoring, request}.
    fun handleStart(restoring: Boolean, request: Long) {
        channel.invokeMethodOnMainThread<Any>("start", restoring)
    }

    // [request]: for Dart to echo in its stop; tile.dart ignores the arguments of a stop.
    fun handleStop(request: Long) {
        channel.invokeMethodOnMainThread<Any>("stop", request)
    }


    @Suppress("EmptyFunctionBlock")
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) { /* handled in Dart */ }
}
