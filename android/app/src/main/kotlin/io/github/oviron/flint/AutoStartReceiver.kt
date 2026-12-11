package io.github.oviron.flint

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import io.github.oviron.flint.common.RunCause
import io.github.oviron.flint.networkrules.BootStarts
import io.github.oviron.flint.networkrules.NetworkRulesManager


// What counts as the system coming up for the app: a boot, and an update of
// the app, which kills both processes. Fast-boot firmware (Xiaomi, HTC and
// others) can skip BOOT_COMPLETED and send QUICKBOOT_POWERON instead. The
// manifest filters of the receivers that use it match it (ManifestTest).
//
// Three receivers act on these, apart because each is on for its own reason
// (its component is enabled or not by its setting):
// - AutoStartReceiver, on with "connect at boot": starts the tunnel;
// - PackageReplacedReceiver, always on, update only: brings back a tunnel that
//   ran before the update (the recovery check), whatever the setting;
// - NetworkRulesBootReceiver, on with network rules: starts their service.
// A start from two of them at once is one start: State serialises them.
val BOOT_ACTIONS = setOf(
    Intent.ACTION_BOOT_COMPLETED,
    Intent.ACTION_MY_PACKAGE_REPLACED,
    "android.intent.action.QUICKBOOT_POWERON",
    "com.htc.intent.action.QUICKBOOT_POWERON",
)

class AutoStartReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action !in BOOT_ACTIONS) return
        val start = startsAtBoot(intent.action, NetworkRulesManager.isEnabled(context)) ||
            // With the rules on, the wish waits for their first decision, or
            // meets it when that came first (BootStart).
            BootStarts.boot.wanted()
        if (start) State.request { handleStartServiceAction(RunCause.System) }
    }
}

// Whether "connect at boot" starts the tunnel on [action] itself: not with
// network rules on ([rulesOn]), which own on and off. Their service starts at
// boot too (NetworkRulesBootReceiver), and its first decision starts the tunnel
// with the profile it picks, or, leaving the VPN as it is, carries out this
// wish (BootStart); a start of this one's own would race it with the profile
// that ran before. The app's auto-start waits for the rules the same way.
internal fun startsAtBoot(action: String?, rulesOn: Boolean): Boolean = action in BOOT_ACTIONS && !rulesOn
