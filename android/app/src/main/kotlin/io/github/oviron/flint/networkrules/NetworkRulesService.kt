package io.github.oviron.flint.networkrules

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.IBinder
import androidx.core.app.NotificationCompat
import io.github.oviron.flint.AppIconHelper
import io.github.oviron.flint.R
import io.github.oviron.flint.common.activeLaunchIntent
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.common.startForegroundCompat

// Resident foreground service in the default (UI) process. Its whole job is to
// stay alive so NetworkRulesController keeps observing and deciding while the
// UI is killed and the VPN runs in :remote.
class NetworkRulesService : Service() {

    override fun onCreate() {
        super.onCreate()
        instance = this
        startForegroundCompat(NOTIFICATION_ID, buildNotification())
        NetworkRulesController.start(this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_STICKY

    override fun onDestroy() {
        if (instance === this) instance = null
        NetworkRulesController.stop()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun buildNotification(): Notification {
        val manager = getSystemService(NotificationManager::class.java)
        if (manager?.getNotificationChannel(CHANNEL) == null) {
            manager?.createNotificationChannel(
                NotificationChannel(
                    CHANNEL,
                    getString(R.string.network_rules_channel),
                    NotificationManager.IMPORTANCE_LOW,
                ),
            )
        }
        val open = NotificationCompat.Builder(this, CHANNEL)
            .setSmallIcon(AppIconHelper.statusIconRes(isPirateIconEnabled()))
            .setContentTitle("Flint")
            .setContentText(
                NetworkRulesController.heldStart?.let { getString(R.string.network_rules_held, it) }
                    ?: getString(R.string.network_rules_notification),
            )
            .setOngoing(true)
            .setShowWhen(false)
            .setPriority(NotificationCompat.PRIORITY_LOW)
        open.setContentIntent(
            android.app.PendingIntent.getActivity(
                this,
                0,
                activeLaunchIntent(),
                android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE,
            ),
        )
        return open.build()
    }

    companion object {
        const val CHANNEL = "FlintNetworkRules"
        const val NOTIFICATION_ID = 2

        @Volatile
        private var instance: NetworkRulesService? = null

        fun refreshNotification() {
            val service = instance ?: return
            val manager = service.getSystemService(NotificationManager::class.java) ?: return
            runCatching { manager.notify(NOTIFICATION_ID, service.buildNotification()) }
        }
    }
}
