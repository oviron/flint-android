package io.github.oviron.flint.service.models

import android.os.Parcelable
import kotlinx.parcelize.Parcelize

@Parcelize
data class NotificationParams(
    val title: String = "Flint",
    val stopText: String = "STOP",
    val pirateIcon: Boolean = false,
    val locale: String? = null,
) : Parcelable
