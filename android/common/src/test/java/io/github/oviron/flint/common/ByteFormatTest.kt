package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Test
import java.util.Locale

class ByteFormatTest {

    private val ru = appLocale("ru")
    private val en = appLocale("en")

    @Test
    fun `Russian has its own units and a decimal comma`() {
        assertEquals("0 Б", 0L.formatBytes(ru))
        assertEquals("1023 Б", 1023L.formatBytes(ru))
        assertEquals("1 КБ", 1024L.formatBytes(ru))
        assertEquals("1,5 КБ", 1536L.formatBytes(ru))
        assertEquals("16 МБ", (16L shl 20).formatBytes(ru))
        assertEquals("2,5 ГБ", (5L shl 29).formatBytes(ru))
        assertEquals("1 ТБ", (1L shl 40).formatBytes(ru))
    }

    @Test
    fun `other languages keep Latin units and their own decimal mark`() {
        assertEquals("1.5 KB", 1536L.formatBytes(en))
        assertEquals("1.5 KB", 1536L.formatBytes(appLocale("zh_CN")))
        assertEquals("1.5 KB", 1536L.formatBytes(appLocale("ja")))
        assertEquals("1,5 KB", 1536L.formatBytes(Locale.GERMANY))
    }

    @Test
    fun `the largest unit takes all that is above it`() {
        assertEquals("2048 TB", (1L shl 51).formatBytes(en))
    }

    @Test
    fun `the speed reads in the language of the app`() {
        assertEquals("1,5 КБ/с↑  3 МБ/с↓", speedText(1536, 3L shl 20, ru))
        assertEquals("1.5 KB/s↑  3 MB/s↓", speedText(1536, 3L shl 20, en))
    }

    @Test
    fun `the picked language wins over the system one`() {
        val system = Locale.getDefault()
        try {
            Locale.setDefault(Locale.US)
            assertEquals("1,5 КБ", 1536L.formatBytes(appLocale("ru")))
            assertEquals("1,5 КБ", 1536L.formatBytes(appLocale("ru_RU")))
            assertEquals("1.5 KB", 1536L.formatBytes(appLocale(null)))
            Locale.setDefault(Locale.forLanguageTag("ru-RU"))
            assertEquals("1.5 KB", 1536L.formatBytes(appLocale("en")))
            assertEquals("1,5 КБ", 1536L.formatBytes(appLocale(null)))
            assertEquals("1,5 КБ", 1536L.formatBytes(appLocale("")))
        } finally {
            Locale.setDefault(system)
        }
    }
}
