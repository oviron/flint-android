package io.github.oviron.flint.common

import java.math.RoundingMode
import java.text.DecimalFormat
import java.text.DecimalFormatSymbols
import java.util.Locale

private const val UNIT_STEP = 1024
private val UNITS = listOf("B", "KB", "MB", "GB", "TB")
private val RUSSIAN_UNITS = listOf("Б", "КБ", "МБ", "ГБ", "ТБ")

private val Locale.isRussian: Boolean
    get() = language == "ru"

/**
 * The language picked in the app ("ru", "zh_CN"); the app's system language
 * when none was picked.
 */
fun appLocale(tag: String?): Locale =
    if (tag.isNullOrEmpty()) Locale.getDefault() else Locale.forLanguageTag(tag.replace('_', '-'))

/** "4,2 МБ" or "4.2 MB": as the app's screens write sizes in [locale]. */
fun Long.formatBytes(locale: Locale): String {
    val units = if (locale.isRussian) RUSSIAN_UNITS else UNITS
    var size = toDouble()
    var unit = 0
    while (size >= UNIT_STEP && unit < units.lastIndex) {
        size /= UNIT_STEP
        unit++
    }
    val number = DecimalFormat("0.#", DecimalFormatSymbols.getInstance(locale)).apply {
        roundingMode = RoundingMode.HALF_UP
    }
    return "${number.format(size)} ${units[unit]}"
}

/** "1,2 КБ/с↑  3 МБ/с↓" for the notification. */
fun speedText(up: Long, down: Long, locale: Locale): String {
    val second = if (locale.isRussian) "с" else "s"
    return "${up.formatBytes(locale)}/$second↑  ${down.formatBytes(locale)}/$second↓"
}
