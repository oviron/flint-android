package io.github.oviron.flint

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.appwidget.AppWidgetProviderInfo
import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.widget.RemoteViews
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.QuickAction
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.common.quickIntent
import io.github.oviron.flint.common.toPendingIntent

class VpnWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        manager.updateAppWidget(ids, views(context))
        State.request { handleSyncState() }
    }

    companion object {
        fun refresh() {
            val app = GlobalState.application
            val manager = AppWidgetManager.getInstance(app) ?: return
            val ids = manager.getAppWidgetIds(ComponentName(app, VpnWidget::class.java))
            if (ids.isNotEmpty()) manager.updateAppWidget(ids, views(app))
        }

        // Separated from refresh() because Android 15+ throttles setWidgetPreview()
        // to ~2 calls/hour; only publish when the icon itself changes.
        fun updatePreview() {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.VANILLA_ICE_CREAM) return
            val app = GlobalState.application
            val manager = AppWidgetManager.getInstance(app) ?: return
            val component = ComponentName(app, VpnWidget::class.java)
            runCatching {
                manager.setWidgetPreview(
                    component,
                    AppWidgetProviderInfo.WIDGET_CATEGORY_HOME_SCREEN,
                    views(app),
                )
            }
        }

        private fun views(context: Context): RemoteViews {
            val runState = State.runStateFlow.value
            val status = when (runState) {
                RunState.START -> R.string.widget_on
                RunState.PENDING -> R.string.widget_pending
                RunState.STOP -> R.string.widget_off
            }
            val background = when (runState) {
                RunState.START -> R.drawable.widget_bg_on
                else -> R.drawable.widget_bg_off
            }
            return RemoteViews(context.packageName, R.layout.vpn_widget).apply {
                setImageViewResource(
                    R.id.widget_icon,
                    AppIconHelper.statusIconRes(context.isPirateIconEnabled()),
                )
                setTextViewText(R.id.widget_profile, State.sharedState.currentProfileName)
                setTextViewText(R.id.widget_status, context.getString(status))
                setInt(R.id.widget_root, "setBackgroundResource", background)
                setOnClickPendingIntent(R.id.widget_root, QuickAction.TOGGLE.quickIntent.toPendingIntent)
            }
        }
    }
}
