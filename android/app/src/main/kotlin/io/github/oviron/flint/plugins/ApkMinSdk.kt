package io.github.oviron.flint.plugins

import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.zip.ZipFile

/**
 * The Android version an update APK needs, read from its binary manifest.
 * PackageManager cannot say: an APK whose minSdkVersion is above the device's
 * does not parse there at all, so getPackageArchiveInfo answers null for it
 * as for a broken file.
 */
internal object ApkMinSdk {
    /** Thrown when the APK needs a newer Android than the device runs. */
    class NewerAndroidRequired(val minSdk: Int, val deviceSdk: Int) :
        Exception("This version needs API $minSdk; the device runs API $deviceSdk")

    /** The minSdkVersion of the APK at [apk], or null when it cannot be read. */
    fun of(apk: File): Int? = runCatching {
        ZipFile(apk).use { zip ->
            val entry = zip.getEntry("AndroidManifest.xml") ?: return@use null
            fromManifest(zip.getInputStream(entry).use { it.readBytes() })
        }
    }.getOrNull()

    /** Refuses an APK needing [minSdk] on a device running [deviceSdk]. */
    fun check(minSdk: Int?, deviceSdk: Int) {
        if (minSdk != null && minSdk > deviceSdk) throw NewerAndroidRequired(minSdk, deviceSdk)
    }

    private const val RES_STRING_POOL = 0x0001
    private const val RES_XML_RESOURCE_MAP = 0x0180
    private const val RES_XML_START_ELEMENT = 0x0102
    private const val UTF8_FLAG = 0x100
    private const val ATTR_MIN_SDK = 0x0101020c
    private const val TYPE_INT_DEC = 0x10
    private const val TYPE_INT_HEX = 0x11

    /**
     * minSdkVersion of a compiled AndroidManifest.xml: 1 without `uses-sdk`
     * (Android's default), null for a codename or what does not read.
     */
    fun fromManifest(bytes: ByteArray): Int? = runCatching { parse(bytes) }.getOrNull()

    private fun parse(bytes: ByteArray): Int? {
        val buf = ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN)
        var strings: List<String> = emptyList()
        var resourceIds = IntArray(0)
        var at = buf.getShort(2).toInt() and 0xffff
        while (at + 8 <= bytes.size) {
            val type = buf.getShort(at).toInt() and 0xffff
            val headerSize = buf.getShort(at + 2).toInt() and 0xffff
            val size = buf.getInt(at + 4)
            require(size >= 8 && at + size <= bytes.size) { "broken chunk" }
            when (type) {
                RES_STRING_POOL -> strings = readStrings(buf, at)
                RES_XML_RESOURCE_MAP ->
                    resourceIds = IntArray((size - headerSize) / 4) { buf.getInt(at + headerSize + it * 4) }
                RES_XML_START_ELEMENT -> {
                    val ext = at + headerSize
                    if (strings.getOrNull(buf.getInt(ext + 4)) == "uses-sdk") {
                        return usesSdkMinSdk(buf, ext, strings, resourceIds)
                    }
                }
            }
            at += size
        }
        return 1
    }

    // The minSdkVersion attribute of the `uses-sdk` element whose attributes
    // follow [ext], by resource id or, failing that, by name.
    private fun usesSdkMinSdk(buf: ByteBuffer, ext: Int, strings: List<String>, resourceIds: IntArray): Int? {
        val attrStart = buf.getShort(ext + 8).toInt() and 0xffff
        val attrSize = buf.getShort(ext + 10).toInt() and 0xffff
        val attrCount = buf.getShort(ext + 12).toInt() and 0xffff
        val attr = (0 until attrCount).map { ext + attrStart + it * attrSize }.firstOrNull {
            val nameIndex = buf.getInt(it + 4)
            resourceIds.getOrNull(nameIndex) == ATTR_MIN_SDK || strings.getOrNull(nameIndex) == "minSdkVersion"
        } ?: return 1
        val dataType = buf.get(attr + 15).toInt() and 0xff
        return if (dataType == TYPE_INT_DEC || dataType == TYPE_INT_HEX) buf.getInt(attr + 16) else null
    }

    private fun readStrings(buf: ByteBuffer, chunk: Int): List<String> {
        val count = buf.getInt(chunk + 8)
        val flags = buf.getInt(chunk + 16)
        val stringsStart = chunk + buf.getInt(chunk + 20)
        val headerSize = buf.getShort(chunk + 2).toInt() and 0xffff
        val utf8 = flags and UTF8_FLAG != 0
        return List(count) { i ->
            val at = stringsStart + buf.getInt(chunk + headerSize + i * 4)
            if (utf8) readUtf8(buf, at) else readUtf16(buf, at)
        }
    }

    private fun readUtf8(buf: ByteBuffer, start: Int): String {
        var at = start
        // A length is one byte, or two with the high bit of the first set.
        fun length(): Int {
            val first = buf.get(at).toInt() and 0xff
            if (first and 0x80 == 0) {
                at += 1
                return first
            }
            val value = ((first and 0x7f) shl 8) or (buf.get(at + 1).toInt() and 0xff)
            at += 2
            return value
        }
        length() // in characters
        val bytes = length()
        return String(ByteArray(bytes) { buf.get(at + it) }, Charsets.UTF_8)
    }

    private fun readUtf16(buf: ByteBuffer, start: Int): String {
        var at = start
        var length = buf.getShort(at).toInt() and 0xffff
        at += 2
        if (length and 0x8000 != 0) {
            length = ((length and 0x7fff) shl 16) or (buf.getShort(at).toInt() and 0xffff)
            at += 2
        }
        return String(CharArray(length) { k -> buf.getChar(at + k * 2) })
    }
}
