package io.github.oviron.flint.plugins

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.ByteArrayOutputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.zip.ZipEntry
import java.util.zip.ZipOutputStream

class ApkMinSdkTest {
    @get:Rule
    val tmp = TemporaryFolder()

    @Test
    fun `a newer Android than the device's is refused, the same or older is not`() {
        val refused = assertThrows(ApkMinSdk.NewerAndroidRequired::class.java) {
            ApkMinSdk.check(minSdk = 31, deviceSdk = 29)
        }
        assertEquals(31, refused.minSdk)
        assertEquals(29, refused.deviceSdk)
        ApkMinSdk.check(minSdk = 29, deviceSdk = 29)
        ApkMinSdk.check(minSdk = 24, deviceSdk = 35)
        ApkMinSdk.check(minSdk = null, deviceSdk = 29)
    }

    @Test
    fun `minSdkVersion is read from a compiled manifest`() {
        for (utf8 in listOf(true, false)) {
            assertEquals(31, ApkMinSdk.fromManifest(manifest(minSdk = 31, utf8 = utf8)))
            assertEquals(29, ApkMinSdk.fromManifest(manifest(minSdk = 29, utf8 = utf8, byName = true)))
        }
    }

    @Test
    fun `no uses-sdk is Android's default, a codename or garbage is unknown`() {
        assertEquals(1, ApkMinSdk.fromManifest(manifest(minSdk = null)))
        assertNull(ApkMinSdk.fromManifest(manifest(minSdk = 37, dataType = 0x03)))
        assertNull(ApkMinSdk.fromManifest(byteArrayOf(1, 2, 3)))
    }

    @Test
    fun `an APK's manifest is found in the archive`() {
        val apk = tmp.newFile("update.apk")
        ZipOutputStream(apk.outputStream()).use { zip ->
            zip.putNextEntry(ZipEntry("AndroidManifest.xml"))
            zip.write(manifest(minSdk = 33))
            zip.closeEntry()
        }
        assertEquals(33, ApkMinSdk.of(apk))
        assertNull(ApkMinSdk.of(tmp.newFile("empty.apk")))
    }

    // A compiled manifest as aapt2 lays it out: the string pool, the resource
    // ids of the attribute names, <manifest> and, unless [minSdk] is null,
    // <uses-sdk android:minSdkVersion> (by resource id, or by name alone).
    private fun manifest(
        minSdk: Int?,
        utf8: Boolean = true,
        byName: Boolean = false,
        dataType: Int = 0x10,
    ): ByteArray {
        val strings = listOf("minSdkVersion", "manifest", "uses-sdk")
        val chunks = ByteArrayOutputStream()
        chunks.write(stringPool(strings, utf8))
        if (!byName) chunks.write(chunk(0x0180, 8, le(0x0101020c)))
        chunks.write(startElement(name = 1, attrs = emptyList()))
        if (minSdk != null) chunks.write(startElement(name = 2, attrs = listOf(Triple(0, dataType, minSdk))))
        val body = chunks.toByteArray()
        return le16(0x0003) + le16(8) + le(8 + body.size) + body
    }

    private fun startElement(name: Int, attrs: List<Triple<Int, Int, Int>>): ByteArray {
        val ext = ByteArrayOutputStream()
        ext.write(le(-1)) // namespace
        ext.write(le(name))
        ext.write(le16(20) + le16(20) + le16(attrs.size) + le16(0) + le16(0) + le16(0))
        for ((attrName, type, value) in attrs) {
            ext.write(le(-1) + le(attrName) + le(-1))
            ext.write(le16(8) + byteArrayOf(0, type.toByte()) + le(value))
        }
        // lineNumber and comment complete the 16-byte header.
        return chunk(0x0102, 16, le(1) + le(-1) + ext.toByteArray())
    }

    private fun stringPool(strings: List<String>, utf8: Boolean): ByteArray {
        val data = ByteArrayOutputStream()
        val offsets = mutableListOf<Int>()
        for (s in strings) {
            offsets += data.size()
            if (utf8) {
                val bytes = s.toByteArray(Charsets.UTF_8)
                data.write(byteArrayOf(s.length.toByte(), bytes.size.toByte()) + bytes + 0)
            } else {
                data.write(le16(s.length))
                for (c in s) data.write(le16(c.code))
                data.write(le16(0))
            }
        }
        while (data.size() % 4 != 0) data.write(0)
        val header = 28
        val start = header + offsets.size * 4
        val fields = le(strings.size) + le(0) + le(if (utf8) 0x100 else 0) + le(start) + le(0)
        val offsetBytes = offsets.fold(ByteArray(0)) { acc, o -> acc + le(o) }
        return chunk(0x0001, header, fields + offsetBytes + data.toByteArray())
    }

    // [rest] is the header after its first 8 bytes, then the body.
    private fun chunk(type: Int, headerSize: Int, rest: ByteArray): ByteArray =
        le16(type) + le16(headerSize) + le(8 + rest.size) + rest

    private fun le(v: Int): ByteArray = ByteBuffer.allocate(4).order(ByteOrder.LITTLE_ENDIAN).putInt(v).array()

    private fun le16(v: Int): ByteArray =
        ByteBuffer.allocate(2).order(ByteOrder.LITTLE_ENDIAN).putShort(v.toShort()).array()
}
