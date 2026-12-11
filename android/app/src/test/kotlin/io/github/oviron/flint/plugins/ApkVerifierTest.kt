package io.github.oviron.flint.plugins

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.nio.file.Files

// What a downloaded APK must be before Flint hands it to the installer: this
// app, the version Dart asked for, newer, and signed by the same keys.
class ApkVerifierTest {
    private val installed = ApkIdentity("io.github.oviron.flint", "1.0.0", 100, setOf("aa"))
    private val update = installed.copy(versionName = "1.1.0", versionCode = 110)

    @Test
    fun `a newer build of this app by the same signer passes`() {
        assertNull(ApkVerifier.refusal(installed, update, expectedVersion = "1.1.0"))
    }

    @Test
    fun `another app is refused`() {
        assertEquals(
            "APK package name mismatch",
            ApkVerifier.refusal(installed, update.copy(packageName = "org.example.other"), "1.1.0"),
        )
    }

    @Test
    fun `a version other than the one asked for is refused`() {
        assertEquals("APK version name mismatch", ApkVerifier.refusal(installed, update, "1.2.0"))
    }

    @Test
    fun `the same or an older build is refused`() {
        for (code in listOf(100L, 99L)) {
            assertEquals(
                "APK version code is not newer than installed",
                ApkVerifier.refusal(installed, update.copy(versionCode = code), "1.1.0"),
            )
        }
    }

    @Test
    fun `another signer is refused, and so is one more`() {
        for (signers in listOf(setOf("bb"), setOf("aa", "bb"), emptySet())) {
            assertEquals(
                "APK signing certificate mismatch",
                ApkVerifier.refusal(installed, update.copy(signers = signers), "1.1.0"),
            )
        }
    }

    // A build whose own signers did not read cannot vouch for anything.
    @Test
    fun `nothing passes when the installed signers are unknown`() {
        val unknown = installed.copy(signers = emptySet())
        assertEquals(
            "APK signing certificate mismatch",
            ApkVerifier.refusal(unknown, update.copy(signers = emptySet()), "1.1.0"),
        )
    }

    private val base = Files.createTempDirectory("apk-verifier").toFile().canonicalFile
    private val updates = File(base, "updates").apply { mkdirs() }

    @After
    fun tearDown() {
        base.deleteRecursively()
    }

    @Test
    fun `only an APK inside the updates cache is taken`() {
        val apk = File(updates, "flint.apk").apply { writeText("apk") }
        val outside = File(base, "flint.apk").apply { writeText("apk") }
        val sibling = File(base, "updates-other/flint.apk").apply {
            parentFile!!.mkdirs()
            writeText("apk")
        }
        assertTrue(ApkVerifier.isInside(apk, updates))
        assertFalse(ApkVerifier.isInside(outside, updates))
        assertFalse(ApkVerifier.isInside(File(updates, "../flint.apk"), updates))
        assertFalse(ApkVerifier.isInside(sibling, updates))
        assertFalse(ApkVerifier.isInside(File(updates, "missing.apk"), updates))
    }

    @Test
    fun `the ABI of the running APK is read from its native libraries`() {
        assertEquals(
            "arm64-v8a",
            ApkVerifier.abiOfEntries(sequenceOf("AndroidManifest.xml", "lib/arm64-v8a/libclash.so")),
        )
        assertNull(ApkVerifier.abiOfEntries(sequenceOf("lib/libx.so", "assets/a.so")))
        assertEquals("armeabi-v7a", ApkVerifier.abiOfNativeLibDir("arm"))
        assertNull(ApkVerifier.abiOfNativeLibDir("mips"))
    }
}
