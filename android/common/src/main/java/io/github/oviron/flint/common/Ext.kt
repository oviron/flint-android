package io.github.oviron.flint.common

import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Context.RECEIVER_NOT_EXPORTED
import android.content.Intent
import android.content.IntentFilter
import android.content.ServiceConnection
import android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.onStart
import kotlinx.coroutines.withContext
import java.nio.charset.Charset
import kotlin.reflect.KClass

val KClass<*>.intent: Intent
    get() = Intent(GlobalState.application, this.java)

fun Service.startForegroundCompat(id: Int, notification: Notification) {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
        startForeground(id, notification, FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
    } else {
        startForeground(id, notification)
    }
}

val ComponentName.intent: Intent
    get() = Intent().apply {
        setComponent(this@intent)
        setPackage(GlobalState.packageName)
    }

val QuickAction.action: String
    get() = "${GlobalState.application.packageName}.action.${this.name}"

val QuickAction.quickIntent: Intent
    get() = Components.TEMP_ACTIVITY.intent.apply {
        action = this@quickIntent.action
        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_MULTIPLE_TASK)
    }

val BroadcastAction.action: String
    get() = "${GlobalState.application.packageName}.intent.action.${this.name}"

const val EXTRA_RUN_TIME = "runTime"

// SERVICE_DESTROYED by a revoke (RunCause.Revoke), not by the system.
const val EXTRA_REVOKED = "revoked"

fun BroadcastAction.sendBroadcast(extras: Intent.() -> Unit = {}) {
    val intent = Intent().apply {
        action = this@sendBroadcast.action
        Logger.d("sendBroadcast", "$action")
        setPackage(GlobalState.packageName)
        extras()
    }
    GlobalState.application.sendBroadcast(
        intent, GlobalState.RECEIVE_BROADCASTS_PERMISSIONS
    )
}


val Intent.toPendingIntent: PendingIntent
    get() = PendingIntent.getActivity(
        GlobalState.application,
        0,
        this,
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
    )


// A notification channel of low importance, made on first use. Made again
// each time, which the system takes as an update of its name only (the
// person's settings of it stay): a name changed in an update, or another
// language, shows in the system settings.
fun Context.lowImportanceChannel(id: String, name: CharSequence): String {
    getSystemService(NotificationManager::class.java)
        ?.createNotificationChannel(NotificationChannel(id, name, NotificationManager.IMPORTANCE_LOW))
    return id
}

// The channel of the service notification.
fun Context.startForegroundChannel(): String =
    lowImportanceChannel(GlobalState.NOTIFICATION_CHANNEL, getString(R.string.tunnel_channel))

fun Service.startForeground(notification: Notification) {
    startForegroundChannel()
    startForegroundCompat(GlobalState.NOTIFICATION_ID, notification)
}

@SuppressLint("UnspecifiedRegisterReceiverFlag")
fun Context.registerReceiverCompat(
    receiver: BroadcastReceiver,
    filter: IntentFilter,
) = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
    registerReceiver(receiver, filter, RECEIVER_NOT_EXPORTED)
} else {
    registerReceiver(receiver, filter)
}

fun Context.receiveBroadcastFlow(
    configure: IntentFilter.() -> Unit,
): Flow<Intent> = callbackFlow {
    val filter = IntentFilter().apply(configure)
    val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (context == null || intent == null) return
            trySend(intent)
        }
    }
    // On the application context: a service that is destroyed takes the
    // receivers registered on it along, and unregistering then throws.
    val context = applicationContext ?: this@receiveBroadcastFlow
    context.registerReceiverCompat(receiver, filter)
    val unregister = OneShotRelease { context.unregisterReceiver(receiver) }
    awaitClose { unregister.run() }
}

// Unknown reads as on: the safe side for what runs only while the screen is on.
fun Context.isScreenOn(): Boolean =
    getSystemService(PowerManager::class.java)?.isInteractive ?: true

// Whether the screen is on: now, then at each change.
fun Context.screenOnFlow(): Flow<Boolean> = receiveBroadcastFlow {
    addAction(Intent.ACTION_SCREEN_ON)
    addAction(Intent.ACTION_SCREEN_OFF)
}.map { it.action == Intent.ACTION_SCREEN_ON }
    .onStart { emit(isScreenOn()) }


// The service's binder once bound, then null and why once it is not. There is
// no retry: bindService answers false for a service that cannot be bound at all
// (missing, disabled, not permitted), which waiting does not change. The flow
// then fails, and the next bind asks again.
fun Context.bindServiceFlow(
    intent: Intent,
    flags: Int = Context.BIND_AUTO_CREATE,
): Flow<Pair<IBinder?, String>> = callbackFlow {
    val connection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName?, binder: IBinder?) {
            trySend(if (binder != null) binder to "" else null to "Binder empty")
        }

        override fun onServiceDisconnected(name: ComponentName?) {
            trySend(null to "Service disconnected")
        }
    }

    val bound = withContext(Dispatchers.Main) {
        bindService(intent, connection, flags)
    }
    if (!bound) {
        // Refused, the connection is still registered until it is unbound.
        runCatching { unbindService(connection) }
        throw IllegalStateException("bindService refused ${intent.component?.className}")
    }

    awaitClose {
        Handler(Looper.getMainLooper()).post { unbindService(connection) }
    }
}

fun String.chunkedForAidl(charset: Charset = Charsets.UTF_8): List<ByteArray> {
    val allBytes = toByteArray(charset)
    val total = allBytes.size
    if (total == 0) {
        return listOf(byteArrayOf())
    }
    val maxBytes = when {
        total <= 100 * 1024 -> total
        total <= 1024 * 1024 -> 64 * 1024
        total <= 10 * 1024 * 1024 -> 128 * 1024
        else -> 256 * 1024
    }

    val result = mutableListOf<ByteArray>()
    var index = 0
    while (index < total) {
        val end = minOf(index + maxBytes, total)
        result.add(allBytes.copyOfRange(index, end))
        index = end
    }
    return result
}


fun <T : List<ByteArray>> T.formatString(charset: Charset = Charsets.UTF_8): String {
    val totalSize = this.sumOf { it.size }
    val combined = ByteArray(totalSize)
    var offset = 0
    forEach { byteArray ->
        byteArray.copyInto(combined, offset)
        offset += byteArray.size
    }
    return String(combined, charset)
}
