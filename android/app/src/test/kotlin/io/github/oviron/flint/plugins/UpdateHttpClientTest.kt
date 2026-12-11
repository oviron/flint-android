package io.github.oviron.flint.plugins

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test
import java.io.ByteArrayInputStream
import java.io.File
import java.nio.file.Files

// The gates in front of an in-app update: where it may come from, where it may
// be written, and how much of an answer is read.
class UpdateHttpClientTest {
    @Test
    fun `only GitHub over https without credentials is trusted`() {
        val cases = mapOf(
            "https://github.com/oviron/flint-android/releases/download/v1/flint.apk" to true,
            "https://api.github.com/repos/oviron/flint-android/releases/latest" to true,
            "https://objects.githubusercontent.com/github-production-release-asset/1" to true,
            "https://release-assets.githubusercontent.com/x" to true,
            "https://GITHUB.com/x" to true,
            "http://github.com/x" to false,
            "ftp://github.com/x" to false,
            "https://user@github.com/x" to false,
            "https://user:pass@api.github.com/x" to false,
            "https://github.com.evil.example/x" to false,
            "https://evilgithub.com/x" to false,
            "https://githubusercontent.com/x" to false,
            "https://.githubusercontent.com/x" to false,
            "https://evil.example/github.com" to false,
            "https://evil.example/?u=https://github.com" to false,
            "github.com/x" to false,
            "not a url at all" to false,
            "" to false,
        )
        for ((url, trusted) in cases) {
            assertEquals(url, trusted, UpdateHttpClient.isTrustedReleaseUrl(url))
        }
    }

    private val base = Files.createTempDirectory("updates-gate").toFile().canonicalFile
    private val updates = File(base, "updates").apply { mkdirs() }

    @After
    fun tearDown() {
        base.deleteRecursively()
    }

    @Test
    fun `a download lands inside the updates cache or nowhere`() {
        File(base, "outside").mkdirs()
        Files.createSymbolicLink(File(updates, "link").toPath(), File(base, "outside").toPath())
        val cases = mapOf(
            "${updates.path}/flint.apk" to File(updates, "flint.apk"),
            "${updates.path}/nested/../flint.apk" to File(updates, "flint.apk"),
            "${updates.path}/../flint.apk" to null,
            "${base.path}/updates-other/flint.apk" to null,
            updates.path to null,
            "${updates.path}/link/flint.apk" to null,
            "/etc/passwd" to null,
            "flint.apk" to null,
        )
        for ((path, target) in cases) {
            assertEquals(path, target, UpdateHttpClient.confinedTarget(updates, path))
        }
    }

    private fun read(bytes: ByteArray, max: Int, truncate: Boolean) =
        UpdateHttpClient.readBoundedUtf8(ByteArrayInputStream(bytes), max, truncate)

    @Test
    fun `an answer is read up to its limit`() {
        assertEquals("", read(ByteArray(0), 8, truncate = false))
        assertEquals("abc", read("abc".toByteArray(), 8, truncate = false))
        assertEquals("abcdefgh", read("abcdefgh".toByteArray(), 8, truncate = false))
        assertEquals("abcdefgh", read("abcdefghij".toByteArray(), 8, truncate = true))
        assertEquals("päivää", read("päivää".toByteArray(), 64, truncate = false))
        val big = ByteArray(5 * 1024 * 1024) { 'a'.code.toByte() }
        assertEquals(big.size, read(big, 8 * 1024 * 1024, truncate = false).length)
    }

    @Test
    fun `an answer over its limit is refused when it must be whole`() {
        val error = assertThrows(DirectHttpError::class.java) { read("abcdefghi".toByteArray(), 8, truncate = false) }
        assertEquals("size_limit", error.code)
    }
}
