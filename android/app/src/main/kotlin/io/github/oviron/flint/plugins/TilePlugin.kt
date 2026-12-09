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

    // [restoring]: a recovery start, which Dart starts without a toast.
    fun handleStart(restoring: Boolean = false) {
        channel.invokeMethodOnMainThread<Any>("start", restoring)
    }

    fun handleStop() {
        channel.invokeMethodOnMainThread<Any>("stop", null)
    }


    @Suppress("EmptyFunctionBlock")
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) { /* handled in Dart */ }
}
