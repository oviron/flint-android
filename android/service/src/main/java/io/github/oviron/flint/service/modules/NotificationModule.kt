package io.github.oviron.flint.service.modules

import android.app.Notification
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
import io.github.oviron.flint.common.isLiveUpdateSupported
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.common.liveUpdateLook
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
    val liveUpdate: Boolean,
    // The Live Update's timer counts from here; 0 until the start has settled,
    // the module's postedAt stands in till then.
    val runTime: Long,
)

fun NotificationParams.toExtended(pirateIcon: Boolean): ExtendedNotificationParams =
    ExtendedNotificationParams(
        title, stopText, Clash.getSpeedTrafficText(appLocale(locale)), pirateIcon,
        liveUpdate, State.runTime,
    )

class NotificationModule(private val service: Service) : Module() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    // Ticks run on the collector, onUninstall on the loader: the lock keeps a tick
    // that is already building from entering the foreground again after it ended.
    private val lock = Any()
    private var uninstalled = false

    // When the notification first went up: the header's time, as the builder
    // had it before Live Updates, and the timer's start until the run time is known.
    private val postedAt = System.currentTimeMillis()

    // The service enters the foreground here, inside the start, so a start the
    // system refuses (a background start without an exemption) fails the start
    // instead of a coroutine nobody waits for: the caller then reports no tunnel.
    override fun onInstall() {
        val first = State.notificationParamsFlow.value ?: NotificationParams()
        enterForeground(build(first.toExtendedOrBlank(service.isPirateIconEnabled())))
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
                    // Once in the foreground the service may call it again; a
                    // failure here must not take the process down with it.
                    runCatching { update(extended) }
                        .onFailure { GlobalState.log("Notification update failed: $it") }
                }
        }
    }

    private fun isScreenOn(): Boolean =
        service.getSystemService<PowerManager>()?.isInteractive ?: true

    private val notificationBuilder: NotificationCompat.Builder by lazy {
        with(
            NotificationCompat.Builder(
                service, GlobalState.NOTIFICATION_CHANNEL
            )
        ) {
            setSmallIcon(if (service.isPirateIconEnabled()) R.drawable.ic_pirate else R.drawable.ic)
            setContentTitle("Flint")
            setContentIntent(service.activeLaunchIntent().toPendingIntent)
            // Matches the IMPORTANCE_LOW channel.
            setPriority(NotificationCompat.PRIORITY_LOW)
            setCategory(NotificationCompat.CATEGORY_SERVICE)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                foregroundServiceBehavior = FOREGROUND_SERVICE_IMMEDIATE
            }
            setOngoing(true)
            setShowWhen(true)
            setOnlyAlertOnce(true)
        }
    }

    private fun build(params: ExtendedNotificationParams): Notification =
        with(notificationBuilder) {
            setSmallIcon(if (params.pirateIcon) R.drawable.ic_pirate else R.drawable.ic)
            setContentIntent(service.activeLaunchIntent().toPendingIntent)
            setContentTitle(params.title)
            setContentText(params.contentText)
            // The builder is reused, so each build sets all three: turning Live
            // Updates off takes back the promotion and the timer.
            val look = liveUpdateLook(params.liveUpdate, isLiveUpdateSupported, params.runTime, postedAt)
            setRequestPromotedOngoing(look.promoted)
            setUsesChronometer(look.chronometerSince != null)
            setWhen(look.chronometerSince ?: postedAt)
            clearActions()
            addAction(
                0, params.stopText, QuickAction.STOP.quickIntent.toPendingIntent
            ).build()
        }

    private fun enterForeground(notification: Notification) {
        try {
            service.startForeground(notification)
        } catch (e: IllegalStateException) {
            // ForegroundServiceStartNotAllowedException (Android 12+) is one.
            GlobalState.log("Foreground refused: $e")
            throw e
        }
    }

    // Every update goes through startForeground with the same ID, not notify():
    // once the system has dropped a stopping service, startForeground on it posts
    // nothing, while notify() would leave an ongoing notification behind.
    private fun update(params: ExtendedNotificationParams) {
        val notification = build(params)
        synchronized(lock) {
            if (!uninstalled) service.startForeground(notification)
        }
    }

    override fun onUninstall() {
        scope.cancel()
        synchronized(lock) {
            uninstalled = true
            service.stopForeground(STOP_FOREGROUND_REMOVE)
        }
    }

    companion object {
        // Often enough for a speed line to read as live, rarely enough not to
        // wake the process for nothing while the screen is on.
        private const val TICK_MS = 4000L
    }
}

// The first notification goes up before the core may answer for its traffic.
private fun NotificationParams.toExtendedOrBlank(pirateIcon: Boolean): ExtendedNotificationParams =
    runCatching { toExtended(pirateIcon) }
        .getOrDefault(
            ExtendedNotificationParams(title, stopText, "", pirateIcon, liveUpdate, State.runTime)
        )
