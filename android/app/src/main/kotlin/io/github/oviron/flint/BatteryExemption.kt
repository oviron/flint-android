package io.github.oviron.flint

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.PowerManager
import android.provider.Settings
import androidx.core.content.edit
import androidx.core.net.toUri
import io.github.oviron.flint.common.GlobalState

private const val NATIVE_PREFS = "native_state"
private const val BATTERY_EXEMPTION_ASKED = "battery_exemption_asked"

// Asked once, when the app says so: after the first check of a started tunnel, so
// the system dialog does not cover it. OEM battery savers otherwise kill the tunnel.
fun requestBatteryExemptionOnce(activity: Activity) {
    val app = GlobalState.application
    val prefs = app.getSharedPreferences(NATIVE_PREFS, Context.MODE_PRIVATE)
    if (prefs.getBoolean(BATTERY_EXEMPTION_ASKED, false)) return
    val power = app.getSystemService(PowerManager::class.java) ?: return
    if (power.isIgnoringBatteryOptimizations(app.packageName)) return
    val intent = Intent(
        Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
        "package:${app.packageName}".toUri(),
    )
    activity.runOnUiThread {
        runCatching { activity.startActivity(intent) }
            .onSuccess { prefs.edit { putBoolean(BATTERY_EXEMPTION_ASKED, true) } }
            .onFailure { GlobalState.log("Battery exemption request failed: $it") }
    }
}
