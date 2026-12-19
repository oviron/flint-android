package io.github.oviron.flint.service

import com.google.gson.JsonParser
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ConcordActionMapperTest {
    @Test
    fun `maps initClash to core_init with home and sdkInt`() {
        val req = ConcordActionMapper.toJsonRpc(
            """{"id":"1","method":"initClash","data":"{\"home-dir\":\"/data/files\",\"version\":37}"}""",
        )!!
        val rpc = JsonParser.parseString(req.jsonRpc).asJsonObject
        assertEquals("2.0", rpc.get("jsonrpc").asString)
        assertEquals("core.init", rpc.get("method").asString)
        val params = rpc.getAsJsonObject("params")
        assertEquals("/data/files", params.get("home").asString)
        assertEquals(37, params.get("sdkInt").asInt)

        val ok = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(req, """{"jsonrpc":"2.0","id":"1","result":{}}"""),
        ).asJsonObject
        assertEquals(0, ok.get("code").asInt)
        assertTrue(ok.get("data").asBoolean)

        val err = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(
                req,
                """{"jsonrpc":"2.0","id":"1","error":{"code":-32000,"message":"boom"}}""",
            ),
        ).asJsonObject
        assertEquals(-1, err.get("code").asInt)
        assertFalse(err.get("data").asBoolean)
    }

    @Test
    fun `maps setupConfig to config_apply with selection and options_testUrl`() {
        val req = ConcordActionMapper.toJsonRpc(
            """{"id":"2","method":"setupConfig","data":"{\"selected-map\":{\"VPN\":\"DE\"},\"test-url\":\"https://example.com\"}"}""",
        )!!
        val rpc = JsonParser.parseString(req.jsonRpc).asJsonObject
        assertEquals("config.apply", rpc.get("method").asString)
        val params = rpc.getAsJsonObject("params")
        assertEquals("DE", params.getAsJsonObject("selection").get("VPN").asString)
        assertEquals("https://example.com", params.getAsJsonObject("options").get("testUrl").asString)
        assertNull(params.get("profile"))

        val ok = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(req, """{"jsonrpc":"2.0","id":"2","result":{"warnings":[]}}"""),
        ).asJsonObject
        assertEquals(0, ok.get("code").asInt)
        assertEquals("", ok.get("data").asString)
    }

    @Test
    fun `maps updateConfig to config_patch with camelCase keys`() {
        val req = ConcordActionMapper.toJsonRpc(
            """{"id":"3","method":"updateConfig","data":"{\"mixed-port\":7890,\"allow-lan\":false,\"find-process-mode\":\"strict\",\"mode\":\"rule\",\"log-level\":\"info\",\"ipv6\":true,\"tcp-concurrent\":true}"}""",
        )!!
        val rpc = JsonParser.parseString(req.jsonRpc).asJsonObject
        assertEquals("config.patch", rpc.get("method").asString)
        val p = rpc.getAsJsonObject("params")
        assertEquals(7890, p.get("mixedPort").asInt)
        assertEquals(false, p.get("allowLan").asBoolean)
        assertEquals("strict", p.get("findProcessMode").asString)
        assertEquals("rule", p.get("mode").asString)
        assertEquals("info", p.get("logLevel").asString)
        assertEquals(true, p.get("ipv6").asBoolean)
        assertEquals(true, p.get("tcpConcurrent").asBoolean)
    }

    @Test
    fun `maps validateConfig and validateFilter`() {
        val cfgReq = ConcordActionMapper.toJsonRpc(
            """{"id":"4","method":"validateConfig","data":"/data/config.yaml"}""",
        )!!
        assertEquals("config.validate", cfgReq.rpcMethod)
        assertEquals(
            "/data/config.yaml",
            JsonParser.parseString(cfgReq.jsonRpc).asJsonObject
                .getAsJsonObject("params").getAsJsonObject("profile").get("path").asString,
        )
        val cfgOk = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(cfgReq, """{"jsonrpc":"2.0","id":"4","result":{"issues":[]}}"""),
        ).asJsonObject
        assertEquals("", cfgOk.get("data").asString)

        val fltReq = ConcordActionMapper.toJsonRpc(
            """{"id":"5","method":"validateFilter","data":"^DE"}""",
        )!!
        assertEquals("validate.filters", fltReq.rpcMethod)
        assertEquals(
            "^DE",
            JsonParser.parseString(fltReq.jsonRpc).asJsonObject
                .getAsJsonObject("params").getAsJsonArray("filters")[0].asString,
        )
        val fltBad = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(
                fltReq,
                """{"jsonrpc":"2.0","id":"5","result":{"issues":[{"message":"bad regex"}]}}""",
            ),
        ).asJsonObject
        assertEquals("bad regex", fltBad.get("data").asString)
    }

    @Test
    fun `translates proxy_groups into mihomo proxies JSON string and captures order`() {
        val req = ConcordActionMapper.toJsonRpc("""{"id":"6","method":"getProxies","data":""}""")!!
        assertEquals("proxy.groups", req.rpcMethod)
        val rpcResp = """
            {"jsonrpc":"2.0","id":"6","result":{
                "order":["GLOBAL","VPN"],
                "groups":[{"name":"VPN","type":"select","now":"DE","all":["DE","NL"],"testUrl":"https://cp.cloudflare.com","hidden":false,"icon":"","emptyFallback":"REJECT"}],
                "nodes":[{"name":"DE","type":"vless"},{"name":"NL","type":"ss","provider":"sub1"}]
            }}
        """.trimIndent()
        var capturedOrder: List<String> = emptyList()
        val env = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(req, rpcResp) { capturedOrder = it },
        ).asJsonObject
        assertEquals(0, env.get("code").asInt)
        assertEquals(listOf("GLOBAL", "VPN"), capturedOrder)

        val proxiesJson = env.get("data").asString
        val proxies = JsonParser.parseString(proxiesJson).asJsonObject.getAsJsonObject("proxies")
        val vpn = proxies.getAsJsonObject("VPN")
        assertEquals("Selector", vpn.get("type").asString)
        assertEquals("DE", vpn.get("now").asString)
        assertEquals("NL", vpn.getAsJsonArray("all")[1].asString)
        assertEquals("vless", proxies.getAsJsonObject("DE").get("type").asString)
        assertEquals("sub1", proxies.getAsJsonObject("NL").get("provider-name").asString)
    }

    @Test
    fun `maps changeProxy, testDelay, getMemory, closeAllConnections`() {
        val sel = ConcordActionMapper.toJsonRpc(
            """{"id":"7","method":"changeProxy","data":"{\"group-name\":\"VPN\",\"proxy-name\":\"NL\"}"}""",
        )!!
        assertEquals("proxy.select", sel.rpcMethod)
        val sp = JsonParser.parseString(sel.jsonRpc).asJsonObject.getAsJsonObject("params")
        assertEquals("VPN", sp.get("group").asString)
        assertEquals("NL", sp.get("proxy").asString)

        val delay = ConcordActionMapper.toJsonRpc(
            """{"id":"8","method":"testDelay","data":"{\"proxy-name\":\"DE\",\"test-url\":\"https://example.com\",\"timeout\":3000}"}""",
        )!!
        assertEquals("delay.test", delay.rpcMethod)
        val dp = JsonParser.parseString(delay.jsonRpc).asJsonObject.getAsJsonObject("params")
        assertEquals("DE", dp.get("proxy").asString)
        assertEquals("https://example.com", dp.get("url").asString)
        assertEquals(3000, dp.get("timeout").asInt)
        val delayEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(
                delay,
                """{"jsonrpc":"2.0","id":"8","result":{"name":"DE","url":"https://example.com","value":123}}""",
            ),
        ).asJsonObject
        assertEquals(123, delayEnv.get("data").asInt)

        val mem = ConcordActionMapper.toJsonRpc("""{"id":"9","method":"getMemory","data":""}""")!!
        val memEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(mem, """{"jsonrpc":"2.0","id":"9","result":{"rss":4096}}"""),
        ).asJsonObject
        assertEquals("4096", memEnv.get("data").asString)

        val closeAll = ConcordActionMapper.toJsonRpc("""{"id":"10","method":"closeAllConnections","data":""}""")!!
        assertEquals("connection.close", closeAll.rpcMethod)
        assertTrue(
            JsonParser.parseString(closeAll.jsonRpc).asJsonObject
                .getAsJsonObject("params").get("all").asBoolean,
        )
    }

    @Test
    fun `builds exact TunStartParams and NetworkUpdateParams`() {
        val tun = ConcordActionMapper.buildTunStartParams(
            handle = 42L,
            mtu = 1400,
            address = "172.19.0.1/30,fdfe:dcba:9876::1/126",
            dns = "172.19.0.2,fdfe:dcba:9876::2",
        )
        assertEquals("inherited", tun.getAsJsonObject("source").get("kind").asString)
        assertEquals(42L, tun.getAsJsonObject("source").get("handle").asLong)
        assertEquals(1400, tun.get("mtu").asInt)
        assertEquals(2, tun.getAsJsonArray("address").size())
        assertEquals("172.19.0.1/30", tun.getAsJsonArray("address")[0].asString)
        assertEquals("172.19.0.2", tun.getAsJsonArray("dns")[0].asString)

        val net = ConcordActionMapper.buildNetworkUpdateParams("192.168.1.1:53, 8.8.8.8:53")
        assertEquals("192.168.1.1:53", net.getAsJsonArray("dnsServers")[0].asString)
        assertEquals("8.8.8.8:53", net.getAsJsonArray("dnsServers")[1].asString)
        assertFalse(net.get("interfaceChanged").asBoolean)
    }

    @Test
    fun `returns null for unknown action method`() {
        assertNull(ConcordActionMapper.toJsonRpc("""{"id":"99","method":"doesNotExist","data":""}"""))
    }

    @Test
    fun `serializes non-primitive RPC results as JSON strings for Dart String casts`() {
        val req = ConcordActionMapper.toJsonRpc("""{"id":"11","method":"queryExternalProviders","data":""}""")!!
        val env = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(req, """{"jsonrpc":"2.0","id":"11","result":{"providers":[]}}"""),
        ).asJsonObject
        assertEquals(0, env.get("code").asInt)
        assertTrue(env.get("data").asJsonPrimitive.isString)
        assertEquals("[]", env.get("data").asString)
    }
}
