package io.github.oviron.flint.telemetry

import io.sentry.JsonSerializer
import io.sentry.SentryEvent
import io.sentry.SentryOptions
import io.sentry.protocol.App
import io.sentry.protocol.Device
import io.sentry.protocol.Message
import io.sentry.protocol.OperatingSystem
import io.sentry.protocol.User
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.StringWriter

class SentryPrivacyTest {

    private fun event() = SentryEvent().apply {
        user = User().apply { id = "installation-id" }
        contexts.setDevice(
            Device().apply {
                id = "installation-id"
                manufacturer = "Google"
                model = "Pixel 9"
                memorySize = 8L shl 30
                bootTime = java.util.Date(0)
            },
        )
        contexts.setApp(
            App().apply {
                appIdentifier = "io.github.oviron.flint"
                appVersion = "0.3.18"
                deviceAppHash = "hash-of-this-install"
                appStartTime = java.util.Date(0)
            },
        )
        contexts.setOperatingSystem(OperatingSystem().apply { name = "Android" })
        contexts.put("gpu", mapOf("name" to "Adreno"))
        message = Message().apply { formatted = "dial tcp 203.0.113.7:443 failed" }
    }

    private fun serialize(event: SentryEvent): String =
        StringWriter().also { JsonSerializer(SentryOptions()).serialize(event, it) }.toString()

    @Test
    fun `keeps only the allowed contexts and no identity`() {
        val event = event()
        SentryPrivacy.strip(event)
        SentryPrivacy.scrub(event)
        val json = serialize(event)
        assertFalse(json, json.contains("installation-id"))
        assertFalse(json, json.contains("device_app_hash"))
        assertFalse(json, json.contains("hash-of-this-install"))
        assertFalse(json, json.contains("memory_size"))
        assertFalse(json, json.contains("boot_time"))
        assertFalse(json, json.contains("Adreno"))
        assertFalse(json, json.contains("\"user\""))
        assertTrue(json, json.contains("Pixel 9"))
        assertTrue(json, json.contains("0.3.18"))
        assertEquals(setOf("device", "app", "os"), event.contexts.keys().toList().toSet())
        assertTrue(json, json.contains("dial tcp <ip>:443 failed"))
    }
}
