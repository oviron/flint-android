package io.github.oviron.flint.service.models

import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.speedText
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.service.CoreAdapter
import java.util.Locale

data class Traffic(
    val up: Long,
    val down: Long,
)

fun CoreAdapter.getSpeedTrafficText(locale: Locale): String {
    try {
        val res = getTraffic()
        val traffic = gson.fromJson(res, Traffic::class.java)
        return speedText(traffic.up, traffic.down, locale)
    } catch (e: Exception) {
        GlobalState.log(e.message + "")
        return ""
    }
}
