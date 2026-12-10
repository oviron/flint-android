package io.github.oviron.flint.service.models

import android.os.Parcelable
import kotlinx.parcelize.Parcelize

@Parcelize
data class NotificationParams(
    val title: String = "Flint",
    val stopText: String = "STOP",
    val pirateIcon: Boolean = false,
    val locale: String? = null,
    // Asks for a Live Update where the system has them (Android 16 QPR1+).
    val liveUpdate: Boolean = false,
) : Parcelable
