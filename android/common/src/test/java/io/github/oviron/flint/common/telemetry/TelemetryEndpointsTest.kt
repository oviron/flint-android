package io.github.oviron.flint.common.telemetry

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

class TelemetryEndpointsTest {
    @get:Rule
    val folder = TemporaryFolder()

    private val day = TelemetryEndpoints.DAY_MS
    private val built = Endpoints("https://k@built.example.com/1", "https://stats-built.example.com", "A-SH-B")
    private val fetched = Endpoints("https://k@moved.example.com/2", "https://stats-moved.example.com", "A-SH-M")
    private val builtIn = BuiltInEndpoints(built, buildDay = 1_000 * day)

    private fun remote(enabled: Boolean = true, fetchedAt: Long) = RemoteEndpoints(enabled, fetched, fetchedAt)

    @Test
    fun `a fresh fetched config wins`() {
        val now = 1_100 * day
        assertEquals(fetched, TelemetryEndpoints.resolve(remote(fetchedAt = now - 30 * day), builtIn, now))
    }

    @Test
    fun `a fresh kill switch sends nothing`() {
        val now = 1_100 * day
        assertEquals(Endpoints.NONE, TelemetryEndpoints.resolve(remote(false, now - day), builtIn, now))
    }

    @Test
    fun `a stale fetched config falls back to the built-in endpoints while the build is young`() {
        val now = 1_100 * day
        assertEquals(built, TelemetryEndpoints.resolve(remote(false, now - 31 * day), builtIn, now))
        assertEquals(built, TelemetryEndpoints.resolve(null, builtIn, 1_180 * day))
    }

    @Test
    fun `an old build without a fresh config sends nothing`() {
        val now = 1_181 * day
        assertEquals(Endpoints.NONE, TelemetryEndpoints.resolve(null, builtIn, now))
        assertEquals(Endpoints.NONE, TelemetryEndpoints.resolve(remote(fetchedAt = now - 31 * day), builtIn, now))
        assertEquals(fetched, TelemetryEndpoints.resolve(remote(fetchedAt = now - day), builtIn, now))
    }

    @Test
    fun `reads the repository config and refuses what is not one`() {
        val ok = """{"version":1,"enabled":true,"crashes":{"dsn":"https://k@e.example.com/1"},
            "stats":{"url":"https://s.example.com","appKey":"A-SH-1"}}"""
        val remote = TelemetryEndpoints.parseRemote(ok, fetchedAt = 5)!!
        assertTrue(remote.enabled)
        assertEquals("https://e.example.com/api/1/envelope/", remote.endpoints.envelopeUrl)
        assertEquals("k", remote.endpoints.sentryKey)
        assertEquals("https://s.example.com/api/v0/events", remote.endpoints.statsEventsUrl)
        assertNull(TelemetryEndpoints.parseRemote(ok.replace("\"version\":1", "\"version\":2"), 5))
        assertNull(TelemetryEndpoints.parseRemote("not json", 5))
        // A part that does not check is off; the rest stands.
        val http = TelemetryEndpoints.parseRemote(ok.replace("https://k@", "http://k@"), 5)!!
        assertFalse(http.endpoints.crashesEnabled)
        assertTrue(http.endpoints.statsEnabled)
        val badKey = TelemetryEndpoints.parseRemote(ok.replace("A-SH-1", "A SH\n1"), 5)!!
        assertFalse(badKey.endpoints.statsEnabled)
        assertFalse(TelemetryEndpoints.parseRemote("""{"version":1,"enabled":false}""", 5)!!.enabled)
    }
}
