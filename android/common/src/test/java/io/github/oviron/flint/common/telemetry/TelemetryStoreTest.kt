package io.github.oviron.flint.common.telemetry

import com.google.gson.JsonParser
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

class TelemetryStoreTest {
    @get:Rule
    val folder = TemporaryFolder()

    private val endpoints = Endpoints("https://k3y@errors.example.com/7", "https://stats.example.com", "A-SH-1")

    private val release = ReleaseInfo(
        packageName = "io.github.oviron.flint.canary",
        versionName = "0.3.18-canary.11",
        versionCode = 11,
        environment = ReleaseInfo.environmentFor("io.github.oviron.flint.canary"),
        dist = "arm64-v8a",
        manufacturer = "Google",
        model = "Pixel 9",
        osVersion = "16",
    )

    @Test
    fun `consent is off until written, then reads back`() {
        val file = folder.root.resolve("telemetry.json")
        assertEquals(Consent(null, null), TelemetryConsent.read(file))
        TelemetryConsent.write(file, crashes = true, stats = null, now = 1)
        assertEquals(Consent(true, null, crashesSince = 1), TelemetryConsent.read(file))
        val json = JsonParser.parseString(file.readText()).asJsonObject
        assertEquals(1, json["version"].asInt)
        assertTrue(json["stats"].isJsonNull)
        TelemetryConsent.write(file, crashes = false, stats = true, now = 2)
        assertEquals(Consent(false, true, crashesSince = null), TelemetryConsent.read(file))
    }

    @Test
    fun `crash consent remembers since when it is on`() {
        val file = folder.root.resolve("telemetry.json")
        TelemetryConsent.write(file, crashes = true, stats = false, now = 100)
        // Changing statistics keeps the time crash reports were turned on.
        TelemetryConsent.write(file, crashes = true, stats = true, now = 200)
        val on = TelemetryConsent.read(file)
        assertEquals(100L, on.crashesSince)
        assertFalse(on.covers(99))
        assertTrue(on.covers(100))
        // Off and on again: crashes in between were never consented to.
        TelemetryConsent.write(file, crashes = false, stats = true, now = 300)
        assertFalse(TelemetryConsent.read(file).covers(350))
        TelemetryConsent.write(file, crashes = true, stats = true, now = 400)
        assertFalse(TelemetryConsent.read(file).covers(350))
        assertTrue(TelemetryConsent.read(file).covers(400))
    }

    @Test
    fun `a broken consent file sends nothing`() {
        val file = folder.root.resolve("telemetry.json")
        file.writeText("{\"crashes\": \"yes\", \"stats\": tru")
        val consent = TelemetryConsent.read(file)
        assertFalse(consent.crashesOn)
        assertFalse(consent.statsOn)
    }

    @Test
    fun `keeps the five newest pending crashes`() {
        val store = PendingCrashes(folder.root.resolve("pending"))
        repeat(7) { index ->
            store.add(PendingCrash("id$index", "main", "java", time = index.toLong(), type = "E", summary = "s$index"))
        }
        assertEquals(listOf("id6", "id5", "id4", "id3", "id2"), store.list().map { it.id })
        store.remove(listOf("id5"))
        assertEquals(4, store.list().size)
        folder.root.resolve("pending/torn.json").writeText("{\"id\":")
        assertEquals(4, store.list().size)
        store.clear()
        assertTrue(store.list().isEmpty())
    }

    @Test
    fun `drops temporary files a killed process left, not fresh ones`() {
        val dir = folder.newFolder("pending")
        val stale = dir.resolve("old.tmp").apply { writeText("{") }
        stale.setLastModified(1_000)
        val fresh = dir.resolve("new.tmp").apply { writeText("{") }
        fresh.setLastModified(100_000)
        val store = PendingCrashes(dir)
        store.add(PendingCrash("a", "main", "anr", 1, "ANR", "s"), now = 120_000)
        assertFalse(stale.exists())
        assertTrue(fresh.exists())
        assertTrue(store.contains("a"))
        // The same exit recorded again stays one record.
        store.add(PendingCrash("a", "main", "anr", 1, "ANR", "s2"), now = 120_000)
        assertEquals(listOf("s2"), store.list().map { it.summary })
    }

    @Test
    fun `records a java crash with its scrubbed message and the frames as they are`() {
        val error = IllegalStateException(
            "connect to proxy.example.net failed",
            java.io.IOException("dial 203.0.113.7:443"),
        )
        val crash = CrashRecorder.fromThrowable(error, "remote", 5)
        assertEquals("java.lang.IllegalStateException", crash.type)
        assertEquals("connect to <host> failed", crash.summary)
        assertTrue(crash.detail.contains("Caused by: java.io.IOException: dial <ip>:443"))
        assertTrue(crash.detail.contains("\tat io.github.oviron.flint.common.telemetry.TelemetryStoreTest"))
        val top = crash.frames.last()
        assertEquals("io.github.oviron.flint.common.telemetry.TelemetryStoreTest", top.module)
        assertEquals(true, top.inApp)
    }

    @Test
    fun `builds a crash envelope Bugsink can read`() {
        val crash = PendingCrash(
            id = "x", process = "remote", kind = "go", time = 1_765_000_000_000L,
            type = "panic", summary = "boom",
            frames = listOf(CrashFrame("main.main", "main", "main.go", "/src/main.go", 3, true)),
            detail = "panic: boom", tags = mapOf("signal" to "SIGSEGV"),
        )
        val event = DirectReports.crashEvent(crash, release)
        val envelope = String(DirectReports.envelope(event, endpoints, now = 1_765_000_001_000L)).split("\n")
        val header = JsonParser.parseString(envelope[0]).asJsonObject
        val item = JsonParser.parseString(envelope[1]).asJsonObject
        assertEquals(event["event_id"].asString, header["event_id"].asString)
        assertEquals(endpoints.dsn, header["dsn"].asString)
        // The same record is the same event when sent again.
        assertEquals(event["event_id"].asString, DirectReports.crashEvent(crash, release)["event_id"].asString)
        assertEquals("event", item["type"].asString)
        assertEquals(envelope[2].toByteArray().size, item["length"].asInt)
        val body = JsonParser.parseString(envelope[2]).asJsonObject
        assertEquals("native", body["platform"].asString)
        assertEquals("fatal", body["level"].asString)
        assertEquals("io.github.oviron.flint.canary@0.3.18-canary.11+11", body["release"].asString)
        assertEquals("canary", body["environment"].asString)
        assertEquals("arm64-v8a", body["dist"].asString)
        val tags = body["tags"].asJsonObject
        assertEquals("remote", tags["process"].asString)
        assertEquals("go", tags["crash_source"].asString)
        assertEquals("SIGSEGV", tags["signal"].asString)
        val exception = body["exception"].asJsonObject["values"].asJsonArray[0].asJsonObject
        assertEquals("panic", exception["type"].asString)
        val frame = exception["stacktrace"].asJsonObject["frames"].asJsonArray[0].asJsonObject
        assertEquals("/src/main.go", frame["abs_path"].asString)
        assertEquals(3, frame["lineno"].asInt)
        // No user, no device id, no install hash; only the allowed contexts.
        assertFalse(body.has("user"))
        val contexts = body["contexts"].asJsonObject
        assertEquals(setOf("os", "device", "app"), contexts.keySet())
        assertFalse(contexts["device"].asJsonObject.has("id"))
        assertFalse(contexts["app"].asJsonObject.has("device_app_hash"))
    }

    @Test
    fun `a user report is scrubbed and its log cut from the end`() {
        val log = "first line\n" + "line to keep 203.0.113.7\n".repeat(20_000)
        val event = DirectReports.reportEvent("it fails on vpn.example.org", log, release, now = 0)
        assertEquals("it fails on <host>", event["message"].asJsonObject["formatted"].asString)
        assertEquals("user", event["tags"].asJsonObject["report"].asString)
        val kept = event["extra"].asJsonObject["log"].asString
        assertTrue(kept.toByteArray().size <= DirectReports.MAX_LOG_BYTES)
        assertTrue(kept.startsWith("line to keep <ip>"))
        assertFalse(kept.contains("first line"))
    }

    @Test
    fun `only flint's own packages report`() {
        assertEquals("stable", ReleaseInfo.environmentFor("io.github.oviron.flint"))
        assertEquals("dev", ReleaseInfo.environmentFor("io.github.oviron.flint.dev"))
        assertNull(ReleaseInfo.environmentFor("com.example.fork"))
        assertFalse(release.copy(environment = null).enabled)
        assertEquals("main", TelemetryFiles.processLabel("io.github.oviron.flint", "io.github.oviron.flint"))
        assertEquals("remote", TelemetryFiles.processLabel("io.github.oviron.flint:remote", "io.github.oviron.flint"))
    }
}
