package io.github.oviron.flint.common.telemetry

import io.github.oviron.flint.common.Logger
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.nio.file.Files

// A telemetry file that does not read still sends nothing, and now says so in
// the log: by the error's type, never with what the file held.
class TelemetryFilesLogTest {
    private lateinit var dir: File
    private val logged = mutableListOf<String>()

    @Before
    fun setUp() {
        dir = Files.createTempDirectory("telemetry-files").toFile()
        Logger.installRemoteForward { _, _, payload -> logged += payload }
    }

    @After
    fun tearDown() {
        Logger.installRemoteForward { _, _, _ -> }
        dir.deleteRecursively()
    }

    @Test
    fun `a consent file that does not read is no consent, logged without its text`() {
        val file = File(dir, "telemetry.json").apply { writeText("{\"crashes\": secret-value") }
        assertEquals(Consent(crashes = null, stats = null), TelemetryConsent.read(file))
        assertTrue(logged.single().contains("consent"))
        assertFalse(logged.single().contains("secret"))
    }

    @Test
    fun `a stored endpoints file that does not read is none, logged without its text`() {
        val file = File(dir, "endpoints.json").apply { writeText("[\"https://secret.example.com\"]") }
        assertNull(TelemetryEndpoints.readRemote(file))
        assertTrue(logged.single().contains("endpoints"))
        assertFalse(logged.single().contains("secret"))
    }

    @Test
    fun `a fetched endpoints config that is not one is refused and logged without its text`() {
        assertNull(TelemetryEndpoints.parseRemote("secret text", 5))
        assertTrue(logged.single().contains("endpoints"))
        assertFalse(logged.single().contains("secret"))
    }
}
