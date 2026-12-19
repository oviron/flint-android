package io.github.oviron.flint.service

import com.google.gson.JsonParser
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Test

class ConcordActionMapperTest {
    @Test
    fun `maps core Flint actions to Concord JSON-RPC 2_0 methods`() {
        val cases = mapOf(
            "initClash" to "core.init",
            "setupConfig" to "config.apply",
            "updateConfig" to "config.patch",
            "validateConfig" to "config.validate",
            "getProxies" to "proxy.groups",
            "changeProxy" to "proxy.select",
            "testDelay" to "delay.test",
            "testGroups" to "delay.run",
            "resetTraffic" to "traffic.reset",
            "resetConnections" to "network.reset",
            "updateGeoDatabases" to "geo.update",
            "startListener" to "engine.start",
            "stopListener" to "engine.stop",
            "getMemory" to "core.stats",
        )
        for ((action, expectedRpc) in cases) {
            val req = ConcordActionMapper.toJsonRpc("""{"id":"1","method":"$action","data":""}""")
            assertNotNull("Expected mapping for $action", req)
            val parsed = JsonParser.parseString(req!!.jsonRpc).asJsonObject
            assertEquals("2.0", parsed.get("jsonrpc").asString)
            assertEquals("1", parsed.get("id").asString)
            assertEquals(expectedRpc, parsed.get("method").asString)
        }
    }

    @Test
    fun `parses JSON string data as params object`() {
        val req = ConcordActionMapper.toJsonRpc(
            """{"id":"42","method":"changeProxy","data":"{\"group-name\":\"Proxy\",\"proxy-name\":\"EU\"}"}""",
        )!!
        val params = JsonParser.parseString(req.jsonRpc).asJsonObject.getAsJsonObject("params")
        assertEquals("Proxy", params.get("group-name").asString)
        assertEquals("EU", params.get("proxy-name").asString)
    }

    @Test
    fun `returns null for unknown action method`() {
        assertNull(ConcordActionMapper.toJsonRpc("""{"id":"9","method":"doesNotExist","data":""}"""))
    }

    @Test
    fun `wraps JSON-RPC result and error into ActionResult`() {
        val req = ConcordActionMapper.toJsonRpc("""{"id":"7","method":"getProxies","data":""}""")!!

        val ok = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(req, """{"jsonrpc":"2.0","id":"7","result":{"ok":true}}"""),
        ).asJsonObject
        assertEquals("7", ok.get("id").asString)
        assertEquals("getProxies", ok.get("method").asString)
        assertEquals(0, ok.get("code").asInt)
        assertEquals(true, ok.getAsJsonObject("data").get("ok").asBoolean)

        val err = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(
                req,
                """{"jsonrpc":"2.0","id":"7","error":{"code":-32601,"message":"not found"}}""",
            ),
        ).asJsonObject
        assertEquals(-1, err.get("code").asInt)
        assertEquals("not found", err.get("data").asString)
    }
}
