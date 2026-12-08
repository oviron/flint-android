package io.github.oviron.flint

import android.app.Activity
import android.app.ActivityManager
import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.provider.DocumentsContract
import androidx.core.content.ContextCompat
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat
import io.github.oviron.flint.common.Components
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.QuickAction
import io.github.oviron.flint.common.quickIntent
import io.github.oviron.flint.networkrules.NetworkRulesService
import kotlinx.coroutines.launch

object AppIconHelper {
    private const val SHORTCUT_TOGGLE_ID = "toggle"
    private const val TASK_ICON_SIZE_PX = 192
    private const val OPAQUE_ALPHA_MASK = 0xFF000000.toInt()

    fun statusIconRes(pirate: Boolean): Int =
        if (pirate) {
            io.github.oviron.flint.service.R.drawable.ic_pirate
        } else {
            io.github.oviron.flint.service.R.drawable.ic
        }

    fun launcherIconRoundRes(context: Context, pirate: Boolean): Int {
        val isDev = context.packageName.endsWith(".dev")
        val isCanary = context.packageName.endsWith(".canary")
        return when {
            pirate && isDev -> R.mipmap.ic_launcher_pirate_dev_round
            pirate && isCanary -> R.mipmap.ic_launcher_pirate_canary_round
            pirate -> R.mipmap.ic_launcher_pirate_round
            isDev -> R.mipmap.ic_launcher_dev_round
            isCanary -> R.mipmap.ic_launcher_canary_round
            else -> R.mipmap.ic_launcher_round
        }
    }

    private fun launcherAlias(context: Context, pirate: Boolean): ComponentName {
        val name = if (pirate) "LauncherPirate" else "LauncherDefault"
        return ComponentName(context.packageName, "${Components.PACKAGE_NAME}.$name")
    }

    fun renderLauncherIconBitmap(context: Context, pirate: Boolean, sizePx: Int = TASK_ICON_SIZE_PX): Bitmap? {
        val drawable = ContextCompat.getDrawable(context, launcherIconRoundRes(context, pirate)) ?: return null
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)
        return bitmap
    }

    // Pass an in-memory Bitmap so AOSP Launcher3 Quickstep TaskIconCache updates
    // Recents immediately on API 24..37 instead of falling back to the component icon.
    fun withTaskIcon(
        base: ActivityManager.TaskDescription?,
        bitmap: Bitmap?,
    ): ActivityManager.TaskDescription? {
        if (bitmap == null) return base
        val primaryColor = base?.primaryColor ?: 0
        val opaqueColor = if (primaryColor != 0) primaryColor or OPAQUE_ALPHA_MASK else 0
        @Suppress("DEPRECATION")
        return ActivityManager.TaskDescription(base?.label, bitmap, opaqueColor)
    }

    fun applyTaskIcon(activity: Activity, pirate: Boolean) {
        if (activity is MainActivity) {
            activity.refreshTaskIcon(pirate)
            return
        }
        val desc = withTaskIcon(null, renderLauncherIconBitmap(activity, pirate)) ?: return
        runCatching { activity.setTaskDescription(desc) }
    }

    fun updateToggleShortcut(context: Context, label: String, pirate: Boolean) {
        val shortcut = ShortcutInfoCompat.Builder(context, SHORTCUT_TOGGLE_ID)
            .setActivity(launcherAlias(context, pirate))
            .setShortLabel(label)
            .setIcon(IconCompat.createWithResource(context, launcherIconRoundRes(context, pirate)))
            .setIntent(QuickAction.TOGGLE.quickIntent)
            .build()
        ShortcutManagerCompat.setDynamicShortcuts(context, listOf(shortcut))
    }

    fun applyPirateIcon(context: Context, activity: Activity?, enabled: Boolean) {
        val pm = context.packageManager
        val main = launcherAlias(context, pirate = false)
        val pirate = launcherAlias(context, pirate = true)
        val pirateOn = pm.getComponentEnabledSetting(pirate) == PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        val mainState = pm.getComponentEnabledSetting(main)
        val mainOn = mainState == PackageManager.COMPONENT_ENABLED_STATE_ENABLED ||
            mainState == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT
        if (pirateOn == enabled && mainOn != enabled) return

        // Read the existing localized shortcut label BEFORE disabling the old alias:
        // disabling the alias can cause ShortcutService to prune its shortcuts.
        val existingLabel = ShortcutManagerCompat.getDynamicShortcuts(context)
            .firstOrNull { it.id == SHORTCUT_TOGGLE_ID }
            ?.shortLabel
            ?.toString()

        val on = PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        val off = PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        pm.setComponentEnabledSetting(if (enabled) pirate else main, on, PackageManager.DONT_KILL_APP)
        pm.setComponentEnabledSetting(if (enabled) main else pirate, off, PackageManager.DONT_KILL_APP)

        if (!existingLabel.isNullOrEmpty()) {
            updateToggleShortcut(context, existingLabel, enabled)
        }
        if (activity != null) {
            applyTaskIcon(activity, enabled)
        }
        VpnWidget.refresh()
        VpnWidget.updatePreview()
        NetworkRulesService.refreshNotification()
        runCatching {
            val rootsUri = DocumentsContract.buildRootsUri("${context.packageName}.files")
            context.contentResolver.notifyChange(rootsUri, null)
        }
        if (State.runStateFlow.value == RunState.START) {
            GlobalState.launch { State.syncState() }
        }
    }
}
