package io.github.oviron.flint.networkrules

import android.content.Context
import android.provider.Settings
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.networkrules.BootStart

// "Connect at boot" with network rules on (BootStart): the wish kept in shared
// preferences for the boot it was made in, which Settings.Global.BOOT_COUNT
// numbers, until the rules' first decision.
object BootStarts : BootStart.Store {
    private const val PREFS = "boot_start"
    private const val WISH_BOOT = "wish_boot"

    private val prefs
        get() = GlobalState.application.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    override var wishBoot: Long?
        get() = prefs.takeIf { it.contains(WISH_BOOT) }?.getLong(WISH_BOOT, 0)
        // Written at once: the process may go before the decision comes.
        set(value) {
            prefs.edit().apply { if (value == null) remove(WISH_BOOT) else putLong(WISH_BOOT, value) }.commit()
        }

    private fun bootCount(): Long =
        Settings.Global.getInt(GlobalState.application.contentResolver, Settings.Global.BOOT_COUNT, 0).toLong()

    val boot = BootStart(this, ::bootCount)
}
