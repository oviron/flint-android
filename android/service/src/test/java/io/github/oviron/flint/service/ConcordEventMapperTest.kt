package io.github.oviron.flint.service

import com.google.gson.JsonParser
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ConcordEventMapperTest {
    @Test
    fun `dns buffer evicts oldest, ignores rejected appendIf and clears`() {
        val buf = ConcordDnsBuffer(capacity = 3)
        fun item(name: String) = JsonParser.parseString("""{"domain":"$name"}""").asJsonObject

        buf.appendIf(listOf(item("a.test"), item("b.test"))) { false }
        assertEquals("[]", buf.toJsonArrayString())

        buf.appendIf(listOf(item("1.test"), item("2.test"), item("3.test"), item("4.test"))) { true }
        val arr = JsonParser.parseString(buf.toJsonArrayString()).asJsonArray
        assertEquals(3, arr.size())
        assertEquals("2.test", arr[0].asJsonObject.get("domain").asString)
        assertEquals("4.test", arr[2].asJsonObject.get("domain").asString)

        buf.clear()
        assertEquals("[]", buf.toJsonArrayString())
    }

    @Test
    fun `toTrackerInfo preserves providerChains and handles non-array fields and bad start`() {
        val raw = JsonParser.parseString(
            """{"id":"x1","start":9999999999999999999,"chains":["node"],"providerChains":["prov"],"uid":"bad","upload":"bad","download":42}""",
        ).asJsonObject
        val out = ConcordEventMapper.toTrackerInfo(raw)
        assertEquals("x1", out.get("id").asString)
        assertEquals(0L, out.get("upload").asLong)
        assertEquals(42L, out.get("download").asLong)
        assertEquals(0, out.getAsJsonObject("metadata").get("uid").asInt)
        assertEquals("node", out.getAsJsonArray("chains")[0].asString)
        assertEquals("prov", out.getAsJsonArray("providerChains")[0].asString)
        assertTrue(out.get("start").asString.isNotBlank())
    }

    @Test
    fun `toDartDnsQuery handles null answers, non-numeric delay and malformed timestamp`() {
        val raw = JsonParser.parseString(
            """{"domain":"bad.test","type":"A","answers":null,"delay":"oops","time":9999999999999999999}""",
        ).asJsonObject
        val out = ConcordEventMapper.toDartDnsQuery(raw)
        assertEquals("bad.test", out.get("domain").asString)
        assertEquals(0, out.getAsJsonArray("answers").size())
        assertEquals(0, out.get("delay").asInt)
        assertTrue(out.get("time").asString.isNotBlank())
    }

    @Test
    fun `toDartLog normalizes levels and falls back across text, Payload and message`() {
        val warn = ConcordEventMapper.toDartLog(JsonParser.parseString("""{"level":"warn","Payload":"p1"}""").asJsonObject)
        assertEquals("warning", warn.get("LogLevel").asString)
        assertEquals("p1", warn.get("Payload").asString)

        val trace = ConcordEventMapper.toDartLog(JsonParser.parseString("""{"level":"TRACE","message":"m1"}""").asJsonObject)
        assertEquals("debug", trace.get("LogLevel").asString)
        assertEquals("m1", trace.get("Payload").asString)

        val fatal = ConcordEventMapper.toDartLog(JsonParser.parseString("""{"level":"fatal","text":"t1"}""").asJsonObject)
        assertEquals("error", fatal.get("LogLevel").asString)
        assertEquals("t1", fatal.get("Payload").asString)
    }
}
