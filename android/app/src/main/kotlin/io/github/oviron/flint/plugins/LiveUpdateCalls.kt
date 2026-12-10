package io.github.oviron.flint.plugins

import android.annotation.SuppressLint
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel.Result
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.canPostLiveUpdates
import io.github.oviron.flint.common.isLiveUpdateSupported

// Mirrored in lib/plugins/method_names.dart (AppMethod).
private object LiveUpdateMethod {
    const val GET_LIVE_UPDATE_STATE = "getLiveUpdateState"
    const val OPEN_LIVE_UPDATE_SETTINGS = "openLiveUpdateSettings"
}

// Live Updates of the tunnel's notification: whether the system has them and
// lets Flint post them, and the system's page for them. False for any other call.
fun handleLiveUpdateCall(context: Context, activity: Activity?, call: MethodCall, result: Result): Boolean {
    when (call.method) {
        LiveUpdateMethod.GET_LIVE_UPDATE_STATE -> result.success(liveUpdateState(context))
        LiveUpdateMethod.OPEN_LIVE_UPDATE_SETTINGS -> result.success(openLiveUpdateSettings(activity ?: context))
        else -> return false
    }
    return true
}

// With Live Updates turned off for Flint in the system's settings the app
// points there rather than at a switch of its own that does nothing.
private fun liveUpdateState(context: Context): Map<String, Boolean> =
    mapOf("supported" to isLiveUpdateSupported, "allowed" to context.canPostLiveUpdates())

// The promotion page is missing on some builds; the app's notification
// settings are the nearest place then. True when a page opened.
@SuppressLint("InlinedApi")
private fun openLiveUpdateSettings(context: Context): Boolean {
    val actions = buildList {
        if (isLiveUpdateSupported) add(Settings.ACTION_APP_NOTIFICATION_PROMOTION_SETTINGS)
        add(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
    }
    return actions.any { action ->
        val intent = Intent(action).putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
        if (context !is Activity) intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        runCatching { context.startActivity(intent) }
            .onFailure { GlobalState.log("Live update settings: $action failed: $it") }
            .isSuccess
    }
}
