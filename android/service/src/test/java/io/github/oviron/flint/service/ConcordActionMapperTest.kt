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
            defaultConfigPath = "/tmp/config.yaml",
        )!!
        val rpc = JsonParser.parseString(req.jsonRpc).asJsonObject
        assertEquals("config.apply", rpc.get("method").asString)
        val params = rpc.getAsJsonObject("params")
        val whole = params.getAsJsonObject("source").getAsJsonObject("whole")
        assertEquals("/tmp/config.yaml", whole.get("path").asString)
        assertEquals("DE", whole.getAsJsonObject("selection").get("VPN").asString)
        assertEquals("https://example.com", whole.getAsJsonObject("options").get("testUrl").asString)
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
        assertTrue(delayEnv.get("data").asJsonPrimitive.isNumber)
        assertEquals(123, delayEnv.get("data").asInt)

        val delayErrEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(
                delay,
                """{"jsonrpc":"2.0","id":"8","error":{"code":-32000,"message":"timeout"}}""",
            ),
        ).asJsonObject
        assertEquals(-1, delayErrEnv.get("code").asInt)
        assertTrue(delayErrEnv.get("data").asJsonPrimitive.isNumber)
        assertEquals(-1, delayErrEnv.get("data").asInt)

        val delayBadEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(
                delay,
                """{"jsonrpc":"2.0","id":"8","result":{"name":"DE","url":"https://example.com","value":"oops"}}""",
            ),
        ).asJsonObject
        assertEquals(-1, delayBadEnv.get("data").asInt)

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

    @Test
    fun `translates Concord ProviderInfo into Dart ExternalProvider format`() {
        val req = ConcordActionMapper.toJsonRpc("""{"id":"12","method":"queryExternalProviders","data":""}""")!!
        val rpcResp = """{
            "jsonrpc":"2.0",
            "id":"12",
            "result":{
                "providers":[
                    {
                        "name":"sub-a",
                        "type":"proxy",
                        "vehicleType":"HTTP",
                        "count":12,
                        "path":"/tmp/sub-a.yaml",
                        "updatedAt":null,
                        "subscriptionInfo":{"upload":10,"download":20,"total":100,"expire":1800000000}
                    },
                    {
                        "name":"rules-b",
                        "type":"rule",
                        "vehicleType":"File",
                        "count":5,
                        "path":"/tmp/rules-b.mrs",
                        "updatedAt":1700000000000
                    }
                ]
            }
        }"""
        val env = JsonParser.parseString(ConcordActionMapper.fromJsonRpcResponse(req, rpcResp)).asJsonObject
        val arr = JsonParser.parseString(env.get("data").asString).asJsonArray
        assertEquals(2, arr.size())

        val p0 = arr[0].asJsonObject
        assertEquals("sub-a", p0.get("name").asString)
        assertEquals("Proxy", p0.get("type").asString)
        assertEquals("HTTP", p0.get("vehicle-type").asString)
        assertEquals(12, p0.get("count").asInt)
        assertEquals("0001-01-01T00:00:00Z", p0.get("update-at").asString)
        val sub = p0.getAsJsonObject("subscription-info")
        assertEquals(10L, sub.get("Upload").asLong)
        assertEquals(20L, sub.get("Download").asLong)
        assertEquals(100L, sub.get("Total").asLong)
        assertEquals(1800000000L, sub.get("Expire").asLong)

        val p1 = arr[1].asJsonObject
        assertEquals("Rule", p1.get("type").asString)
        assertEquals("2023-11-14T22:13:20Z", p1.get("update-at").asString)
    }

    @Test
    fun `maps getExternalProvider and updateExternalProvider`() {
        val getReq = ConcordActionMapper.toJsonRpc(
            """{"id":"13","method":"getExternalProvider","data":"{\"name\":\"sub-a\",\"type\":\"Proxy\"}"}""",
        )!!
        assertEquals("provider.get", getReq.rpcMethod)
        assertEquals(
            "sub-a",
            JsonParser.parseString(getReq.jsonRpc).asJsonObject.getAsJsonObject("params").get("name").asString,
        )
        val getEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(
                getReq,
                """{"jsonrpc":"2.0","id":"13","result":{"name":"sub-a","type":"proxy","vehicleType":"HTTP","count":3,"path":"/p","updatedAt":null}}""",
            ),
        ).asJsonObject
        val obj = JsonParser.parseString(getEnv.get("data").asString).asJsonObject
        assertEquals("HTTP", obj.get("vehicle-type").asString)
        assertEquals("0001-01-01T00:00:00Z", obj.get("update-at").asString)

        val updReq = ConcordActionMapper.toJsonRpc(
            """{"id":"14","method":"updateExternalProvider","data":"{\"name\":\"sub-a\",\"type\":\"Proxy\"}"}""",
        )!!
        assertEquals("provider.update", updReq.rpcMethod)
        val updEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(updReq, """{"jsonrpc":"2.0","id":"14","result":{}}"""),
        ).asJsonObject
        assertEquals(0, updEnv.get("code").asInt)
        assertEquals("", updEnv.get("data").asString)
    }

    @Test
    fun `matches Dart invoke return types for every mapped ActionMethod`() {
        val boolMethods = listOf(
            "initClash",
            "startListener",
            "stopListener",
            "shutdown",
            "resetConnections",
            "closeConnection",
            "closeAllConnections",
        )
        for (method in boolMethods) {
            val req = ConcordActionMapper.toJsonRpc("""{"id":"b-$method","method":"$method","data":""}""")!!
            val env = JsonParser.parseString(
                ConcordActionMapper.fromJsonRpcResponse(req, """{"jsonrpc":"2.0","id":"b-$method","result":{}}"""),
            ).asJsonObject
            assertTrue("$method must return Boolean data", env.get("data").asJsonPrimitive.isBoolean)
        }

        val intReq = ConcordActionMapper.toJsonRpc("""{"id":"i-delay","method":"testDelay","data":"{\"proxy-name\":\"n\",\"test-url\":\"https://x\"}"}""")!!
        val intEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(intReq, """{"jsonrpc":"2.0","id":"i-delay","result":{"value":42}}"""),
        ).asJsonObject
        assertTrue("testDelay must return Int data", intEnv.get("data").asJsonPrimitive.isNumber)

        val stringMethods = listOf(
            "setupConfig",
            "updateConfig",
            "changeProxy",
            "validateConfig",
            "validateFilter",
            "getProxies",
            "getMemory",
            "resetTraffic",
            "queryExternalProviders",
            "getExternalProvider",
            "updateExternalProvider",
            "sideLoadExternalProvider",
            "testGroups",
        )
        for (method in stringMethods) {
            val req = ConcordActionMapper.toJsonRpc("""{"id":"s-$method","method":"$method","data":""}""")!!
            val resultJson = if (method == "getProxies") {
                """{"order":[],"groups":[],"nodes":[]}"""
            } else {
                """{}"""
            }
            val env = JsonParser.parseString(
                ConcordActionMapper.fromJsonRpcResponse(req, """{"jsonrpc":"2.0","id":"s-$method","result":$resultJson}"""),
            ).asJsonObject
            assertTrue("$method must return String data", env.get("data").asJsonPrimitive.isString)
        }

        val badProxiesReq = ConcordActionMapper.toJsonRpc("""{"id":"bad-p","method":"getProxies","data":""}""")!!
        val badProxiesEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(badProxiesReq, """{"jsonrpc":"2.0","id":"bad-p","result":{}}"""),
        ).asJsonObject
        assertEquals(-1, badProxiesEnv.get("code").asInt)

        val cfgReq = ConcordActionMapper.toJsonRpc("""{"id":"c-cfg","method":"getConfig","data":"/tmp/a.yaml"}""")!!
        assertEquals("profile.inspect", cfgReq.rpcMethod)
        val cfgParams = JsonParser.parseString(cfgReq.jsonRpc).asJsonObject.getAsJsonObject("params")
        assertTrue("getConfig must request full=true", cfgParams.get("full").asBoolean)
        val cfgEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(
                cfgReq,
                """{"jsonrpc":"2.0","id":"c-cfg","result":{"config":{"proxies":[{"name":"a"}],"proxy-groups":[{"name":"g"}],"sub-rules":{"s":["MATCH,g"]},"rules":["MATCH,DIRECT"]}}}""",
            ),
        ).asJsonObject
        assertTrue("getConfig must return JsonObject data", cfgEnv.get("data").isJsonObject)
        val cfgData = cfgEnv.getAsJsonObject("data")
        assertTrue("getConfig must copy rules -> rule", cfgData.has("rule"))
        assertEquals(1, cfgData.getAsJsonArray("proxies").size())
        assertEquals(1, cfgData.getAsJsonArray("proxy-groups").size())
        assertEquals(1, cfgData.getAsJsonObject("sub-rules").getAsJsonArray("s").size())

        val badCfgEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(
                cfgReq,
                """{"jsonrpc":"2.0","id":"c-cfg","result":{}}""",
            ),
        ).asJsonObject
        assertEquals(-1, badCfgEnv.get("code").asInt)

        val lightCfgEnv = JsonParser.parseString(
            ConcordActionMapper.fromJsonRpcResponse(
                cfgReq,
                """{"jsonrpc":"2.0","id":"c-cfg","result":{"proxies":2,"proxyGroups":1,"rules":3,"config":{"proxies":null,"proxy-groups":null,"rule":null}}}""",
            ),
        ).asJsonObject
        assertEquals(-1, lightCfgEnv.get("code").asInt)
    }

    @Test
    fun forwardsGenerationInSetupAndUpdateParams() {
        val setupReq = ConcordActionMapper.toJsonRpc(
            """{"id":"g1","method":"setupConfig","data":{"generation":7,"test-url":"https://example.invalid"}}""",
            defaultConfigPath = "/data/user/0/io.github.oviron.flint.dev/files/config.yaml",
        )!!
        val setupParams = JsonParser.parseString(setupReq.jsonRpc).asJsonObject.getAsJsonObject("params")
        assertEquals(7L, setupParams.get("generation").asLong)
        val whole = setupParams.getAsJsonObject("source").getAsJsonObject("whole")
        assertEquals(
            "/data/user/0/io.github.oviron.flint.dev/files/config.yaml",
            whole.get("path").asString,
        )
        assertEquals(
            "https://example.invalid",
            whole.getAsJsonObject("options").get("testUrl").asString,
        )

        val updateReq = ConcordActionMapper.toJsonRpc(
            """{"id":"g2","method":"updateConfig","data":{"generation":8,"allow-lan":true}}""",
        )!!
        val updateParams = JsonParser.parseString(updateReq.jsonRpc).asJsonObject.getAsJsonObject("params")
        assertEquals(8L, updateParams.get("generation").asLong)
    }
}
