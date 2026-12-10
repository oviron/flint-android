package io.github.oviron.flint.common.telemetry

import com.google.gson.JsonObject
import com.google.gson.JsonParser
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.IOException
import kotlin.random.Random

class TelemetryStatsTest {
    @get:Rule
    val folder = TemporaryFolder()

    private var now = 1_765_000_000_000L
    private var statsOn = true
    private val sent = mutableListOf<List<JsonObject>>()
    private var answer: () -> Int = { 200 }

    private fun stats() = TelemetryStats(
        queue = folder.root.resolve("telemetry/stats-main.jsonl"),
        statsOn = { statsOn },
        systemProps = { JsonObject().apply { addProperty("osName", "Android") } },
        send = { body ->
            sent += JsonParser.parseString(body).asJsonArray.map { it.asJsonObject }
            answer()
        },
        clock = { now },
        random = Random(1),
    )

    @Test
    fun `sends queued events in batches of 25 and empties the queue`() {
        val stats = stats()
        repeat(60) { stats.track("app_open", mapOf("n" to it)) }
        assertEquals(TelemetryStats.Flush.SENT, stats.flush())
        assertEquals(listOf(25, 25, 10), sent.map { it.size })
        assertEquals(0, stats.queued())
        val first = sent[0][0]
        assertEquals("app_open", first["eventName"].asString)
        assertEquals(0, first["props"].asJsonObject["n"].asInt)
        assertEquals("Android", first["systemProps"].asJsonObject["osName"].asString)
        assertEquals("2025-12-06T05:46:40Z", first["timestamp"].asString)
    }

    @Test
    fun `keeps the batch for a retry when the server is busy or unreachable`() {
        val stats = stats()
        repeat(3) { stats.track("vpn_start", emptyMap()) }
        answer = { 503 }
        assertEquals(TelemetryStats.Flush.RETRY, stats.flush())
        answer = { 429 }
        assertEquals(TelemetryStats.Flush.RETRY, stats.flush())
        answer = { throw IOException("unreachable") }
        assertEquals(TelemetryStats.Flush.RETRY, stats.flush())
        assertEquals(3, stats.queued())
        answer = { 200 }
        assertEquals(TelemetryStats.Flush.SENT, stats.flush())
        assertEquals(0, stats.queued())
    }

    @Test
    fun `drops a batch the server will never take`() {
        val stats = stats()
        repeat(30) { stats.track("route_check", emptyMap()) }
        answer = { 422 }
        stats.flush()
        assertEquals(0, stats.queued())
        assertEquals(listOf(25, 5), sent.map { it.size })
    }

    @Test
    fun `drops events older than 23 hours before sending`() {
        val stats = stats()
        stats.track("old", emptyMap())
        now += TelemetryStats.MAX_AGE_MS + 1
        stats.track("new", emptyMap())
        stats.flush()
        assertEquals(listOf("new"), sent.single().map { it["eventName"].asString })
    }

    @Test
    fun `keeps the newest 500 events`() {
        val stats = stats()
        repeat(TelemetryStats.MAX_EVENTS + 20) { stats.track("e", mapOf("n" to it)) }
        assertEquals(TelemetryStats.MAX_EVENTS, stats.queued())
        stats.flush()
        assertEquals(20, sent.first().first()["props"].asJsonObject["n"].asInt)
    }

    @Test
    fun `keeps the queue under its size limit`() {
        val stats = stats()
        val big = "x".repeat(180)
        repeat(400) { stats.track("e", (1..10).associate { "k$it" to big }) }
        val file = folder.root.resolve("telemetry/stats-main.jsonl")
        assertTrue(file.length() <= TelemetryStats.MAX_BYTES)
        assertTrue(stats.queued() < 400)
    }

    @Test
    fun `revoked consent deletes the queue and sends nothing`() {
        val stats = stats()
        stats.track("app_open", emptyMap())
        statsOn = false
        assertEquals(TelemetryStats.Flush.EMPTY, stats.flush())
        assertTrue(sent.isEmpty())
        assertEquals(0, stats.queued())
        stats.track("app_open", emptyMap())
        assertEquals(0, stats.queued())
    }

    @Test
    fun `keeps the session for an hour of activity, then starts a new one`() {
        val stats = stats()
        stats.track("a", emptyMap())
        now += TelemetryStats.SESSION_IDLE_MS - 1
        stats.track("b", emptyMap())
        now += TelemetryStats.SESSION_IDLE_MS + 1
        stats.track("c", emptyMap())
        stats.flush()
        val sessions = sent.single().map { it["sessionId"].asString }
        assertEquals(sessions[0], sessions[1])
        assertNotEquals(sessions[1], sessions[2])
        assertTrue(sessions.all { it.length == 18 && it.all(Char::isDigit) })
        assertTrue(sessions[0].startsWith("${1_765_000_000_000L / 1000}"))
    }

    @Test
    fun `cuts names, keys and values to what Aptabase takes`() {
        val stats = stats()
        stats.track("n".repeat(70), mapOf("k".repeat(50) to "v".repeat(200), "ok" to true, "none" to null))
        stats.flush()
        val event = sent.single().single()
        assertEquals(60, event["eventName"].asString.length)
        val props = event["props"].asJsonObject
        assertEquals(180, props["k".repeat(40)].asString.length)
        assertTrue(props["ok"].asBoolean)
        assertFalse(props.has("none"))
    }

    @Test
    fun `skips a torn line`() {
        val stats = stats()
        stats.track("a", emptyMap())
        folder.root.resolve("telemetry/stats-main.jsonl").appendText("{\"timestamp\":\"20\n")
        stats.track("b", emptyMap())
        stats.flush()
        assertEquals(listOf("a", "b"), sent.single().map { it["eventName"].asString })
        assertEquals(0, stats.queued())
    }

    @Test
    fun `consent revoked while a batch was taken stops the send`() {
        var checks = 0
        val stats = TelemetryStats(
            queue = folder.root.resolve("telemetry/stats-main.jsonl"),
            // On for track and for taking the batch, off at the send.
            statsOn = { checks++ < 2 },
            systemProps = { JsonObject() },
            send = { sent += emptyList<JsonObject>(); 200 },
            clock = { now },
        )
        stats.track("a", emptyMap())
        assertEquals(TelemetryStats.Flush.EMPTY, stats.flush())
        assertTrue(sent.isEmpty())
        assertEquals(0, stats.queued())
    }

    @Test
    fun `a disk that cannot be written loses the event, not the process`() {
        val dir = folder.newFolder("blocked")
        // The queue path is a directory: every write fails.
        val stats = TelemetryStats(dir, { true }, { JsonObject() }, { 200 }, { now })
        stats.track("a", emptyMap())
        assertEquals(TelemetryStats.Flush.EMPTY, stats.flush())
        assertEquals(0, stats.queued())
    }

    @Test
    fun `backs off from 30 seconds to an hour`() {
        assertEquals(30_000L, TelemetryStats.backoff(0))
        assertEquals(60_000L, TelemetryStats.backoff(1))
        assertEquals(3_600_000L, TelemetryStats.backoff(10))
        assertEquals(3_600_000L, TelemetryStats.backoff(1000))
    }
}
