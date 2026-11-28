package io.github.oviron.flint.common

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager

fun Context.isPirateIconEnabled(): Boolean {
    val pirate = ComponentName(packageName, "${Components.PACKAGE_NAME}.LauncherPirate")
    return packageManager.getComponentEnabledSetting(pirate) ==
        PackageManager.COMPONENT_ENABLED_STATE_ENABLED
}

// Resolves to the active launcher activity-alias (LauncherPirate or LauncherDefault)
// so Android 12+ splash screen displays the matching icon when opened from notifications.
fun Context.activeLaunchIntent(): Intent {
    val launch = packageManager.getLaunchIntentForPackage(packageName)
    return (launch ?: Intent().setComponent(Components.MAIN_ACTIVITY)).apply {
        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
    }
}
