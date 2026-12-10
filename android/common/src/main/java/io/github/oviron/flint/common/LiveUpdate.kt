package io.github.oviron.flint.common

import android.content.Context
import android.os.Build
import androidx.core.app.NotificationManagerCompat

// Android 16 QPR1 (API 36.1) shows a promoted ongoing notification as a Live
// Update: a chip in the status bar, the lock screen, Samsung's Now Bar.
// SDK_INT_FULL exists from 36 only, so it is read behind the plain check.
val isLiveUpdateSupported: Boolean
    get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA &&
        Build.VERSION.SDK_INT_FULL >= Build.VERSION_CODES_FULL.BAKLAVA_1

// The person can turn Live Updates off for Flint in the system's settings.
fun Context.canPostLiveUpdates(): Boolean =
    isLiveUpdateSupported && NotificationManagerCompat.from(this).canPostPromotedNotifications()

// What the tunnel's notification asks for: promotion, and a chip that counts
// the connection from [chronometerSince]; null shows no timer.
data class LiveUpdateLook(val promoted: Boolean, val chronometerSince: Long?)

// Turned off, or on a system without Live Updates, the notification stays as it
// always was. The run time is set only after the service has entered the
// foreground, and with the screen off nothing rebuilds the notification until
// it wakes; till then the timer counts from [postedAt], moments before it.
fun liveUpdateLook(enabled: Boolean, supported: Boolean, runTime: Long, postedAt: Long): LiveUpdateLook {
    val promoted = enabled && supported
    val since = if (runTime > 0) runTime else postedAt
    return LiveUpdateLook(promoted, since.takeIf { promoted })
}
