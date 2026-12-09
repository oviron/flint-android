package io.github.oviron.flint.service.modules

import android.app.Notification.FOREGROUND_SERVICE_IMMEDIATE
import io.github.oviron.flint.common.modules.Module
import android.app.Service
import android.app.Service.STOP_FOREGROUND_REMOVE
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import androidx.core.app.NotificationCompat
import androidx.core.content.getSystemService
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.QuickAction
import io.github.oviron.flint.common.activeLaunchIntent
import io.github.oviron.flint.common.appLocale
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.common.quickIntent
import io.github.oviron.flint.common.receiveBroadcastFlow
import io.github.oviron.flint.common.startForeground
import io.github.oviron.flint.common.notificationRefreshFlow
import io.github.oviron.flint.common.toPendingIntent
import io.github.oviron.flint.service.R
import io.github.oviron.flint.service.State
import io.github.oviron.flint.service.models.NotificationParams
import io.github.oviron.flint.service.models.getSpeedTrafficText
import io.github.oviron.libmihomo.Clash
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.onStart
import kotlinx.coroutines.launch

data class ExtendedNotificationParams(
    val title: String,
    val stopText: String,
    val contentText: String,
    val pirateIcon: Boolean,
)

fun NotificationParams.toExtended(pirateIcon: Boolean): ExtendedNotificationParams =
    ExtendedNotificationParams(
        title, stopText, Clash.getSpeedTrafficText(appLocale(locale)), pirateIcon
    )

class NotificationModule(private val service: Service) : Module() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    override fun onInstall() {
        scope.launch {
            val screenFlow = service.receiveBroadcastFlow {
                addAction(Intent.ACTION_SCREEN_ON)
                addAction(Intent.ACTION_SCREEN_OFF)
            }.map { intent ->
                intent.action == Intent.ACTION_SCREEN_ON
            }.onStart {
                emit(isScreenOn())
            }

            notificationRefreshFlow(
                screenFlow, State.notificationParamsFlow, TICK_MS
            ).map { it.toExtended(service.isPirateIconEnabled()) }
                .distinctUntilChanged()
                .collect { extended ->
                    update(extended)
                }
        }
    }

    private fun isScreenOn(): Boolean {
        val pm = service.getSystemService<PowerManager>()
        return when (pm != null) {
            true -> pm.isInteractive
            false -> true
        }
    }

    private val notificationBuilder: NotificationCompat.Builder by lazy {
        with(
            NotificationCompat.Builder(
                service, GlobalState.NOTIFICATION_CHANNEL
            )
        ) {
            setSmallIcon(if (service.isPirateIconEnabled()) R.drawable.ic_pirate else R.drawable.ic)
            setContentTitle("Flint")
            setContentIntent(service.activeLaunchIntent().toPendingIntent)
            setPriority(NotificationCompat.PRIORITY_HIGH)
            setCategory(NotificationCompat.CATEGORY_SERVICE)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                foregroundServiceBehavior = FOREGROUND_SERVICE_IMMEDIATE
            }
            setOngoing(true)
            setShowWhen(true)
            setOnlyAlertOnce(true)
        }
    }

    private fun update(params: ExtendedNotificationParams) {
        service.startForeground(
            with(notificationBuilder) {
                setSmallIcon(if (params.pirateIcon) R.drawable.ic_pirate else R.drawable.ic)
                setContentIntent(service.activeLaunchIntent().toPendingIntent)
                setContentTitle(params.title)
                setContentText(params.contentText)
                clearActions()
                addAction(
                    0, params.stopText, QuickAction.STOP.quickIntent.toPendingIntent
                ).build()
            })
    }

    override fun onUninstall() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            service.stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            service.stopForeground(true)
        }
        scope.cancel()
    }

    companion object {
        private const val TICK_MS = 2000L
    }
}
