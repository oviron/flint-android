package io.github.oviron.flint.service

import com.google.gson.JsonArray
import com.google.gson.JsonElement
import com.google.gson.JsonNull
import com.google.gson.JsonObject
import com.google.gson.JsonParser
import com.google.gson.JsonPrimitive
import java.time.Instant

/**
 * Pure Kotlin translator between Flint's `Action` wire format
 * (`{"id": "...", "method": "...", "data": ...}`) and Concord's JSON-RPC 2.0
 * protocol (`schema/api.json`). Uses Gson so every mapping is unit-tested
 * directly on the JVM.
 */
@Suppress("TooManyFunctions")
object ConcordActionMapper {
    data class RpcRequest(
        val id: String,
        val actionMethod: String,
        val rpcMethod: String,
        val jsonRpc: String,
    )

    data class ProxiesTranslation(
        val proxiesJson: String,
        val order: List<String>,
    )

    /**
     * Converts a Flint `Action` JSON string into a JSON-RPC 2.0 request matching
     * `concord/schema/api.json`. Returns `null` for actions handled locally by
     * [ConcordAdapter] or with no direct Concord RPC target.
     */
    @Suppress("CyclomaticComplexMethod")
    fun toJsonRpc(actionJson: String, defaultConfigPath: String = ""): RpcRequest? {
        val action = parseObject(actionJson) ?: return null
        val id = action.stringOrEmpty("id")
        val method = action.stringOrEmpty("method")
        val rawData = action.get("data")?.takeUnless { it.isJsonNull }

        val mapped: Pair<String, JsonObject>? = when (method) {
            "initClash" -> "core.init" to mapInitParams(rawData)
            "setupConfig" -> "config.apply" to mapSetupParams(rawData, defaultConfigPath)
            "updateConfig" -> "config.patch" to mapUpdateParams(rawData)
            "validateConfig" -> "config.validate" to mapValidateConfigParams(rawData)
            "validateFilter" -> "validate.filters" to mapValidateFilterParams(rawData)
            "getConfig" -> "profile.inspect" to mapGetConfigParams(rawData)
            "getProxies" -> "proxy.groups" to JsonObject()
            "changeProxy" -> "proxy.select" to mapChangeProxyParams(rawData)
            "testDelay" -> "delay.test" to mapDelayTestParams(rawData)
            "testGroups" -> "delay.run" to mapDelayRunParams(rawData)
            "startListener" -> "engine.start" to JsonObject()
            "stopListener", "shutdown" -> "engine.stop" to JsonObject()
            "resetTraffic" -> "traffic.reset" to JsonObject()
            "resetConnections" -> "network.reset" to JsonObject()
            "closeConnection" -> "connection.close" to mapCloseConnectionParams(rawData)
            "closeAllConnections" -> "connection.close" to JsonObject().apply { addProperty("all", true) }
            "getMemory" -> "core.stats" to JsonObject()
            "queryExternalProviders" -> "provider.list" to JsonObject()
            "getExternalProvider" -> "provider.get" to mapProviderNameParams(rawData)
            "updateExternalProvider" -> "provider.update" to mapProviderNameParams(rawData)
            "sideLoadExternalProvider" -> "provider.sideLoad" to mapSideLoadParams(rawData)
            "crash" -> "debug.crash" to JsonObject()
            else -> null
        }

        val (rpcMethod, params) = mapped ?: return null
        return buildRpc(id, method, rpcMethod, params)
    }

    fun buildRpc(id: String, actionMethod: String, rpcMethod: String, params: JsonObject): RpcRequest {
        val rpc = JsonObject().apply {
            addProperty("jsonrpc", "2.0")
            addProperty("id", id)
            addProperty("method", rpcMethod)
            add("params", params)
        }.toString()
        return RpcRequest(
            id = id,
            actionMethod = actionMethod,
            rpcMethod = rpcMethod,
            jsonRpc = rpc,
        )
    }

    fun buildTunStartParams(
        handle: Long,
        mtu: Int,
        address: String,
        dns: String,
    ): JsonObject = JsonObject().apply {
        add(
            "source",
            JsonObject().apply {
                addProperty("kind", "inherited")
                addProperty("handle", handle)
            },
        )
        addProperty("mtu", mtu)
        add("address", splitCsvToJsonArray(address))
        add("dns", splitCsvToJsonArray(dns))
    }

    fun buildNetworkUpdateParams(
        dns: String,
        interfaceChanged: Boolean = false,
    ): JsonObject = JsonObject().apply {
        add("dnsServers", splitCsvToJsonArray(dns))
        addProperty("interfaceChanged", interfaceChanged)
    }

    fun buildTrafficWatchParams(): JsonObject = JsonObject()

    /**
     * Wraps a JSON-RPC 2.0 response into Flint's `ActionResult` envelope
     * (`{"id": "...", "method": "...", "code": 0|-1, "data": ...}`).
     *
     * When [request.actionMethod] is `getProxies`, [onGroupOrder] receives the
     * declared group order so `queryProxyGroupOrder` can return it verbatim.
     */
    @Suppress("CyclomaticComplexMethod")
    fun fromJsonRpcResponse(
        request: RpcRequest,
        rpcResponseJson: String,
        onGroupOrder: ((List<String>) -> Unit)? = null,
    ): String {
        val resp = parseObject(rpcResponseJson)
            ?: return actionError(request.id, request.actionMethod, "invalid JSON-RPC response from concord")
        val error = resp.get("error")?.takeIf { it.isJsonObject }?.asJsonObject
        if (error != null) {
            val message = error.stringOrDefault("message", "concord RPC error")
            return when (request.actionMethod) {
                "initClash", "startListener", "stopListener", "shutdown",
                "resetConnections", "closeConnection", "closeAllConnections",
                -> actionEnvelope(request.id, request.actionMethod, -1, JsonPrimitive(false))
                "testDelay" -> actionEnvelope(request.id, request.actionMethod, -1, JsonPrimitive(-1))
                "getMemory" -> actionEnvelope(request.id, request.actionMethod, -1, JsonPrimitive("0"))
                "queryExternalProviders" -> actionEnvelope(request.id, request.actionMethod, -1, JsonPrimitive("[]"))
                "getExternalProvider" -> actionEnvelope(request.id, request.actionMethod, -1, JsonPrimitive(""))
                "crash" -> actionEnvelope(request.id, request.actionMethod, -1, JsonPrimitive(false))
                else -> actionError(request.id, request.actionMethod, message)
            }
        }
        val result = resp.get("result")
        return when (request.actionMethod) {
            "initClash", "startListener", "stopListener", "shutdown",
            "resetConnections", "closeConnection", "closeAllConnections",
            -> actionOk(request.id, request.actionMethod, JsonPrimitive(true))

            "setupConfig", "updateConfig", "changeProxy" ->
                actionOk(request.id, request.actionMethod, JsonPrimitive(""))

            "validateConfig", "validateFilter" -> {
                val issues = result?.takeIf { it.isJsonObject }?.asJsonObject?.get("issues")
                if (issues == null || !issues.isJsonArray) {
                    actionError(request.id, request.actionMethod, "invalid validation response from concord")
                } else {
                    actionOk(request.id, request.actionMethod, JsonPrimitive(issuesMessage(result)))
                }
            }

            "getProxies" -> mapProxiesResponse(request, result, onGroupOrder)

            "testDelay" -> {
                val value = result?.takeIf { it.isJsonObject }?.asJsonObject
                    ?.get("value")?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isNumber }?.asInt ?: -1
                actionOk(request.id, request.actionMethod, JsonPrimitive(value))
            }

            "getMemory" -> {
                val rss = result?.takeIf { it.isJsonObject }?.asJsonObject
                    ?.get("rss")?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isNumber }
                    ?.let { runCatching { it.asLong }.getOrNull() } ?: 0L
                actionOk(request.id, request.actionMethod, JsonPrimitive(rss.toString()))
            }

            "getConfig" -> mapGetConfigResponse(request, result)

            "resetTraffic", "updateExternalProvider", "sideLoadExternalProvider" ->
                actionOk(request.id, request.actionMethod, JsonPrimitive(""))

            "queryExternalProviders" ->
                actionOk(request.id, request.actionMethod, JsonPrimitive(translateProvidersArray(result)))

            "getExternalProvider" -> {
                val obj = result?.takeIf { it.isJsonObject }?.asJsonObject
                val payload = if (obj != null) translateExternalProvider(obj).toString() else ""
                actionOk(request.id, request.actionMethod, JsonPrimitive(payload))
            }

            "testGroups" -> actionOk(request.id, request.actionMethod, JsonPrimitive("[]"))

            else -> {
                val data = when {
                    result == null || result.isJsonNull -> JsonPrimitive("")
                    result.isJsonPrimitive -> result
                    else -> JsonPrimitive(result.toString())
                }
                actionOk(request.id, request.actionMethod, data)
            }
        }
    }

    /**
     * Translates Concord's `ProxyGroups` (`{order, groups, nodes}`) into
     * mihomo's `/proxies` JSON object (`{"proxies": {"<name>": {...}}}`).
     */
    fun translateProxyGroups(result: JsonElement?): ProxiesTranslation {
        val obj = result?.takeIf { it.isJsonObject }?.asJsonObject
            ?: return ProxiesTranslation("""{"proxies":{}}""", emptyList())
        val order = obj.get("order")?.takeIf { it.isJsonArray }?.asJsonArray
            ?.mapNotNull { it.takeIf { el -> el.isJsonPrimitive }?.asString }
            .orEmpty()
        val proxies = JsonObject()
        obj.get("nodes")?.takeIf { it.isJsonArray }?.asJsonArray?.forEach { el ->
            val node = el.takeIf { it.isJsonObject }?.asJsonObject ?: return@forEach
            val name = node.stringOrEmpty("name")
            if (name.isEmpty()) return@forEach
            proxies.add(
                name,
                JsonObject().apply {
                    addProperty("name", name)
                    addProperty("type", node.stringOrEmpty("type"))
                    node.get("provider")?.takeUnless { it.isJsonNull }?.let { add("provider-name", it) }
                },
            )
        }
        obj.get("groups")?.takeIf { it.isJsonArray }?.asJsonArray?.forEach { el ->
            val grp = el.takeIf { it.isJsonObject }?.asJsonObject ?: return@forEach
            val name = grp.stringOrEmpty("name")
            if (name.isEmpty()) return@forEach
            proxies.add(
                name,
                JsonObject().apply {
                    addProperty("name", name)
                    addProperty("type", normalizeGroupType(grp.stringOrEmpty("type")))
                    grp.get("now")?.takeUnless { it.isJsonNull }?.let { add("now", it) }
                    add("all", grp.get("all")?.takeIf { it.isJsonArray }?.asJsonArray ?: JsonArray())
                    addProperty("hidden", grp.get("hidden")?.takeIf { it.isJsonPrimitive }?.asBoolean ?: false)
                    addProperty("icon", grp.stringOrEmpty("icon"))
                    addProperty("testUrl", grp.stringOrEmpty("testUrl"))
                    grp.get("expectedStatus")?.takeUnless { it.isJsonNull }?.let { add("expectedStatus", it) }
                    grp.get("fixed")?.takeUnless { it.isJsonNull }?.let { add("fixed", it) }
                },
            )
        }
        val root = JsonObject().apply { add("proxies", proxies) }
        return ProxiesTranslation(root.toString(), order)
    }

    /** Extracts a human-readable error message from a JSON-RPC response, or null on success. */
    fun extractRpcError(rpcResponseJson: String): String? {
        val resp = parseObject(rpcResponseJson) ?: return "invalid JSON-RPC response from concord"
        val error = resp.get("error")?.takeIf { it.isJsonObject }?.asJsonObject ?: return null
        return error.stringOrDefault("message", "concord RPC error")
    }

    fun actionOk(id: String, method: String, data: JsonElement = JsonPrimitive("")): String =
        actionEnvelope(id, method, 0, data)

    fun actionError(id: String, method: String, message: String): String =
        actionEnvelope(id, method, -1, JsonPrimitive(message))

    fun actionEnvelope(id: String, method: String, code: Int, data: JsonElement): String =
        JsonObject().apply {
            addProperty("id", id)
            addProperty("method", method)
            addProperty("code", code)
            add("data", data)
        }.toString()

    internal fun mapInitParams(rawData: JsonElement?): JsonObject {
        val src = asObject(rawData)
        return JsonObject().apply {
            val home = src.stringOrDefault("home-dir", src.stringOrEmpty("home"))
            addProperty("home", home)
            val sdk = src.get("version")?.takeIf { it.isJsonPrimitive }?.asInt
                ?: src.get("sdkInt")?.takeIf { it.isJsonPrimitive }?.asInt
            if (sdk != null) addProperty("sdkInt", sdk)
        }
    }

    internal fun mapSetupParams(rawData: JsonElement?, defaultConfigPath: String = ""): JsonObject {
        val src = asObject(rawData)
        val selection = src.get("selected-map")?.takeIf { it.isJsonObject }?.asJsonObject
            ?: src.get("selection")?.takeIf { it.isJsonObject }?.asJsonObject
            ?: JsonObject()
        val testUrl = src.stringOrDefault("test-url", src.stringOrEmpty("testUrl"))
        val explicitPath = src.stringOrEmpty("path")
        val configPath = explicitPath.ifEmpty { defaultConfigPath }
        val setup = JsonObject().apply {
            add("selection", selection)
            add(
                "options",
                JsonObject().apply {
                    addProperty("testUrl", testUrl)
                },
            )
        }
        return JsonObject().apply {
            if (configPath.isNotEmpty()) {
                setup.addProperty("path", configPath)
                add("source", JsonObject().apply { add("whole", setup) })
            } else {
                add("source", JsonObject().apply { add("replay", JsonObject()) })
            }
            copyGeneration(src)
        }
    }

    private fun mapUpdateParams(rawData: JsonElement?): JsonObject {
        val src = asObject(rawData)
        return JsonObject().apply {
            copyInt(src, "mixed-port", "mixedPort")
            copyBool(src, "allow-lan", "allowLan")
            copyString(src, "find-process-mode", "findProcessMode")
            copyString(src, "mode", "mode")
            copyString(src, "log-level", "logLevel")
            copyBool(src, "ipv6", "ipv6")
            copyBool(src, "tcp-concurrent", "tcpConcurrent")
            copyGeneration(src)
        }
    }

    private fun JsonObject.copyGeneration(src: JsonObject) {
        val el = src.get("generation") ?: return
        if (el.isJsonPrimitive && el.asJsonPrimitive.isNumber) {
            val gen = runCatching { el.asLong }.getOrNull()
            if (gen != null && gen > 0L) addProperty("generation", gen)
        }
    }

    private fun mapValidateConfigParams(rawData: JsonElement?): JsonObject {
        val path = asString(rawData)
        return JsonObject().apply {
            add("profile", JsonObject().apply { addProperty("path", path) })
        }
    }

    private fun mapValidateFilterParams(rawData: JsonElement?): JsonObject {
        val filter = asString(rawData)
        return JsonObject().apply {
            add("filters", JsonArray().apply { add(filter) })
        }
    }

    private fun mapGetConfigParams(rawData: JsonElement?): JsonObject {
        val path = asString(rawData)
        return JsonObject().apply {
            add("profile", JsonObject().apply { addProperty("path", path) })
            addProperty("full", true)
        }
    }

    private fun mapChangeProxyParams(rawData: JsonElement?): JsonObject {
        val src = asObject(rawData)
        return JsonObject().apply {
            addProperty("group", src.stringOrDefault("group-name", src.stringOrEmpty("group")))
            addProperty("proxy", src.stringOrDefault("proxy-name", src.stringOrEmpty("proxy")))
        }
    }

    private fun mapDelayTestParams(rawData: JsonElement?): JsonObject {
        val src = asObject(rawData)
        return JsonObject().apply {
            addProperty("proxy", src.stringOrDefault("proxy-name", src.stringOrEmpty("proxy")))
            val url = src.stringOrDefault("test-url", src.stringOrEmpty("url"))
            if (url.isNotEmpty()) addProperty("url", url)
            val timeout = src.get("timeout")?.takeIf { it.isJsonPrimitive }?.asLong
            if (timeout != null && timeout > 0L) addProperty("timeout", timeout)
        }
    }

    private fun mapDelayRunParams(rawData: JsonElement?): JsonObject {
        val src = asObject(rawData)
        return JsonObject().apply {
            add("proxies", src.getAsJsonArray("group-names") ?: src.getAsJsonArray("proxies") ?: JsonArray())
            val url = src.stringOrDefault("test-url", src.stringOrEmpty("url"))
            if (url.isNotEmpty()) addProperty("url", url)
            val timeout = src.get("timeout")?.takeIf { it.isJsonPrimitive }?.asLong
            if (timeout != null && timeout > 0L) addProperty("timeout", timeout)
        }
    }

    private fun mapCloseConnectionParams(rawData: JsonElement?): JsonObject {
        val id = asString(rawData).toLongOrNull()
        return JsonObject().apply {
            if (id != null) {
                add("ids", JsonArray().apply { add(id) })
            } else {
                addProperty("all", false)
            }
        }
    }

    private fun translateProvidersArray(result: JsonElement?): String {
        val arr = when {
            result == null || result.isJsonNull -> JsonArray()
            result.isJsonArray -> result.asJsonArray
            result.isJsonObject -> result.asJsonObject.getAsJsonArray("providers") ?: JsonArray()
            else -> JsonArray()
        }
        return JsonArray().apply {
            arr.forEach { el ->
                el.takeIf { it.isJsonObject }?.asJsonObject?.let { add(translateExternalProvider(it)) }
            }
        }.toString()
    }

    private fun mapProviderNameParams(rawData: JsonElement?): JsonObject {
        val src = asObject(rawData)
        return JsonObject().apply {
            addProperty("name", src.stringOrDefault("external-provider-name", src.stringOrEmpty("name")))
        }
    }

    private fun translateExternalProvider(raw: JsonObject): JsonObject {
        val rawType = raw.stringOrEmpty("type")
        val type = when (rawType.lowercase()) {
            "proxy" -> "Proxy"
            "rule" -> "Rule"
            else -> rawType
        }
        return JsonObject().apply {
            addProperty("name", raw.stringOrEmpty("name"))
            addProperty("type", type)
            addProperty("vehicle-type", raw.stringOrDefault("vehicleType", raw.stringOrEmpty("vehicle-type")))
            addProperty("count", raw.get("count")?.takeIf { it.isJsonPrimitive }?.asInt ?: 0)
            addProperty("path", raw.stringOrEmpty("path"))
            addProperty("update-at", formatProviderTimestamp(raw.get("updatedAt") ?: raw.get("update-at")))
            val sub = (raw.get("subscriptionInfo") ?: raw.get("subscription-info"))
                ?.takeIf { it.isJsonObject }?.asJsonObject
            if (sub != null) {
                add(
                    "subscription-info",
                    JsonObject().apply {
                        addProperty("Upload", sub.longOrDefault("upload", sub.longOrDefault("Upload", 0L)))
                        addProperty("Download", sub.longOrDefault("download", sub.longOrDefault("Download", 0L)))
                        addProperty("Total", sub.longOrDefault("total", sub.longOrDefault("Total", 0L)))
                        addProperty("Expire", sub.longOrDefault("expire", sub.longOrDefault("Expire", 0L)))
                    },
                )
            }
        }
    }

    private fun formatProviderTimestamp(updatedEl: JsonElement?): String = when {
        updatedEl != null && updatedEl.isJsonPrimitive && updatedEl.asJsonPrimitive.isNumber -> {
            val v = updatedEl.asLong
            when {
                v <= 0L -> ZERO_TIMESTAMP
                v < MILLIS_THRESHOLD -> Instant.ofEpochSecond(v).toString()
                else -> Instant.ofEpochMilli(v).toString()
            }
        }
        updatedEl != null && updatedEl.isJsonPrimitive && updatedEl.asJsonPrimitive.isString &&
            updatedEl.asString.isNotEmpty() -> updatedEl.asString
        else -> ZERO_TIMESTAMP
    }

    private fun mapProxiesResponse(
        request: RpcRequest,
        result: JsonElement?,
        onGroupOrder: ((List<String>) -> Unit)?,
    ): String {
        val obj = result?.takeIf { it.isJsonObject }?.asJsonObject
        return if (obj == null || (!obj.has("groups") && !obj.has("nodes"))) {
            actionError(request.id, request.actionMethod, "invalid proxy.groups response from concord")
        } else {
            val translated = translateProxyGroups(result)
            onGroupOrder?.invoke(translated.order)
            actionOk(request.id, request.actionMethod, JsonPrimitive(translated.proxiesJson))
        }
    }

    private fun mapGetConfigResponse(request: RpcRequest, result: JsonElement?): String {
        val resObj = result?.takeIf { it.isJsonObject }?.asJsonObject
        val cfg = resObj?.get("config")?.takeIf { it.isJsonObject }?.asJsonObject
        return when {
            cfg == null ->
                actionError(request.id, request.actionMethod, "invalid profile.inspect response from concord")
            isTruncatedInspectResponse(resObj, cfg) -> actionError(
                request.id,
                request.actionMethod,
                "profile.inspect omitted proxies/groups/rules; core does not support full=true",
            )
            else -> {
                // Flint's Dart layer reads `data['rule']` while Concord returns `config.rules`.
                if (cfg.has("rules") && !cfg.has("rule")) {
                    cfg.add("rule", cfg.get("rules"))
                }
                actionOk(request.id, request.actionMethod, cfg)
            }
        }
    }

    private fun isTruncatedInspectResponse(result: JsonObject, config: JsonObject): Boolean {
        fun missingArray(key: String, altKey: String? = null): Boolean {
            val el = config.get(key) ?: altKey?.let(config::get)
            return el == null || !el.isJsonArray
        }
        val proxiesCount = result.longOrDefault("proxies", 0L)
        val groupsCount = result.longOrDefault("proxyGroups", 0L)
        val rulesCount = result.longOrDefault("rules", 0L)
        return (proxiesCount > 0L && missingArray("proxies")) ||
            (groupsCount > 0L && missingArray("proxy-groups")) ||
            (rulesCount > 0L && missingArray("rule", "rules"))
    }

    private fun JsonObject.longOrDefault(key: String, default: Long): Long {
        val el = get(key) ?: return default
        return if (el.isJsonPrimitive && el.asJsonPrimitive.isNumber) el.asLong else default
    }

    private fun mapSideLoadParams(rawData: JsonElement?): JsonObject {
        val src = asObject(rawData)
        return JsonObject().apply {
            addProperty("name", src.stringOrDefault("providerName", src.stringOrEmpty("name")))
            addProperty("data", src.stringOrEmpty("data"))
        }
    }

    private fun issuesMessage(result: JsonElement?): String {
        val issues = result?.takeIf { it.isJsonObject }?.asJsonObject?.getAsJsonArray("issues")
            ?: return ""
        if (issues.size() == 0) return ""
        return issues.mapNotNull { el ->
            el.takeIf { it.isJsonObject }?.asJsonObject?.stringOrDefault("message", el.toString())
        }.joinToString("; ")
    }

    private fun normalizeGroupType(raw: String): String = when (raw.lowercase()) {
        "select", "selector" -> "Selector"
        "url-test", "urltest" -> "URLTest"
        "fallback" -> "Fallback"
        "load-balance", "loadbalance" -> "LoadBalance"
        "relay" -> "Relay"
        else -> raw
    }

    private fun splitCsvToJsonArray(csv: String): JsonArray = JsonArray().apply {
        csv.split(',')
            .map { it.trim() }
            .filter { it.isNotEmpty() }
            .forEach(::add)
    }

    private fun JsonObject.copyInt(src: JsonObject, from: String, to: String) {
        val el = src.get(from) ?: src.get(to) ?: return
        if (el.isJsonPrimitive && el.asJsonPrimitive.isNumber) addProperty(to, el.asInt)
    }

    private fun JsonObject.copyBool(src: JsonObject, from: String, to: String) {
        val el = src.get(from) ?: src.get(to) ?: return
        if (el.isJsonPrimitive && el.asJsonPrimitive.isBoolean) addProperty(to, el.asBoolean)
    }

    private fun JsonObject.copyString(src: JsonObject, from: String, to: String) {
        val el = src.get(from) ?: src.get(to) ?: return
        if (el.isJsonPrimitive && el.asJsonPrimitive.isString) addProperty(to, el.asString)
    }

    private fun asObject(rawData: JsonElement?): JsonObject = when {
        rawData == null || rawData is JsonNull -> JsonObject()
        rawData.isJsonObject -> rawData.asJsonObject
        rawData.isJsonPrimitive && rawData.asJsonPrimitive.isString -> {
            parseObject(rawData.asString) ?: JsonObject()
        }
        else -> JsonObject()
    }

    private fun asString(rawData: JsonElement?): String = when {
        rawData == null || rawData is JsonNull -> ""
        rawData.isJsonPrimitive -> rawData.asString
        else -> rawData.toString()
    }

    private fun parseObject(json: String): JsonObject? =
        runCatching { JsonParser.parseString(json) }
            .getOrNull()
            ?.takeIf { it.isJsonObject }
            ?.asJsonObject

    private fun JsonObject.stringOrEmpty(key: String): String = stringOrDefault(key, "")

    private fun JsonObject.stringOrDefault(key: String, default: String): String {
        val el = get(key) ?: return default
        return if (el.isJsonPrimitive) el.asString else default
    }

    private const val ZERO_TIMESTAMP = "0001-01-01T00:00:00Z"
    private const val MILLIS_THRESHOLD = 1_000_000_000_000L
}
