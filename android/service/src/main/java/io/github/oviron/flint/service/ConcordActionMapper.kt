package io.github.oviron.flint.service

import com.google.gson.JsonElement
import com.google.gson.JsonNull
import com.google.gson.JsonObject
import com.google.gson.JsonParser
import com.google.gson.JsonPrimitive

/**
 * Pure Kotlin translator between Flint's `Action` wire format
 * (`{"id": "...", "method": "...", "data": ...}`) and Concord's JSON-RPC 2.0
 * protocol (`schema/api.json`). Uses Gson so it runs cleanly on both Android
 * and plain JVM unit tests.
 */
object ConcordActionMapper {
    data class RpcRequest(
        val id: String,
        val actionMethod: String,
        val rpcMethod: String,
        val jsonRpc: String,
    )

    private val METHOD_MAP: Map<String, String> = mapOf(
        "initClash" to "core.init",
        "shutdown" to "engine.stop",
        "validateConfig" to "config.validate",
        "validateFilter" to "validate.filters",
        "updateConfig" to "config.patch",
        "getConfig" to "config.general",
        "setupConfig" to "config.apply",
        "resetTraffic" to "traffic.reset",
        "resetConnections" to "network.reset",
        "updateGeoDatabases" to "geo.update",
        "sideLoadExternalProvider" to "provider.sideLoad",
        "startListener" to "engine.start",
        "stopListener" to "engine.stop",
        "crash" to "debug.crash",
        "getProxies" to "proxy.groups",
        "changeProxy" to "proxy.select",
        "testDelay" to "delay.test",
        "testGroups" to "delay.run",
        "probeCurrentProxyIp" to "probe.outboundIp",
        "queryExternalProviders" to "provider.list",
        "getExternalProvider" to "provider.get",
        "updateExternalProvider" to "provider.update",
        "getTraffic" to "traffic.watch",
        "getMemory" to "core.stats",
        "getConnections" to "connection.watch",
        "subscribeConnections" to "connection.watch",
        "closeConnection" to "connection.close",
        "closeAllConnections" to "connection.close",
        "getDnsQueries" to "dns.watch",
        "clearDnsQueries" to "dns.clearCache",
        "startLog" to "log.watch",
    )

    fun supportedMethods(): Set<String> = METHOD_MAP.keys

    fun rpcMethodFor(actionMethod: String): String? = METHOD_MAP[actionMethod]

    /**
     * Converts a Flint `Action` JSON string into a JSON-RPC 2.0 request.
     * Returns `null` when the action method has no direct Concord RPC target.
     */
    fun toJsonRpc(actionJson: String): RpcRequest? {
        val action = parseObject(actionJson) ?: return null
        val id = action.stringOrEmpty("id")
        val method = action.stringOrEmpty("method")
        val rpcMethod = METHOD_MAP[method] ?: return null
        val params = buildParams(action.get("data"))
        val rpc = JsonObject().apply {
            addProperty("jsonrpc", "2.0")
            addProperty("id", id)
            addProperty("method", rpcMethod)
            add("params", params)
        }.toString()
        return RpcRequest(
            id = id,
            actionMethod = method,
            rpcMethod = rpcMethod,
            jsonRpc = rpc,
        )
    }

    /**
     * Wraps a JSON-RPC 2.0 response into Flint's `ActionResult` envelope
     * (`{"id": "...", "method": "...", "code": 0|-1, "data": ...}`).
     */
    fun fromJsonRpcResponse(request: RpcRequest, rpcResponseJson: String): String {
        val resp = parseObject(rpcResponseJson)
            ?: return actionError(request.id, request.actionMethod, "invalid JSON-RPC response from concord")
        val error = resp.get("error")?.takeIf { it.isJsonObject }?.asJsonObject
        if (error != null) {
            val message = error.stringOrDefault("message", "concord RPC error")
            return actionError(request.id, request.actionMethod, message)
        }
        val result = resp.get("result")?.takeUnless { it.isJsonNull } ?: JsonPrimitive("")
        return JsonObject().apply {
            addProperty("id", request.id)
            addProperty("method", request.actionMethod)
            addProperty("code", 0)
            add("data", result)
        }.toString()
    }

    fun actionOk(id: String, method: String, data: JsonElement = JsonPrimitive("")): String =
        JsonObject().apply {
            addProperty("id", id)
            addProperty("method", method)
            addProperty("code", 0)
            add("data", data)
        }.toString()

    fun actionError(id: String, method: String, message: String): String =
        JsonObject().apply {
            addProperty("id", id)
            addProperty("method", method)
            addProperty("code", -1)
            addProperty("data", message)
        }.toString()

    private fun buildParams(rawData: JsonElement?): JsonObject = when {
        rawData == null || rawData is JsonNull -> JsonObject()
        rawData.isJsonObject -> rawData.asJsonObject
        rawData.isJsonPrimitive && rawData.asJsonPrimitive.isString -> {
            val str = rawData.asString
            val trimmed = str.trim()
            when {
                trimmed.isEmpty() -> JsonObject()
                trimmed.startsWith("{") -> parseObject(trimmed) ?: JsonObject().apply {
                    addProperty("value", str)
                }
                else -> JsonObject().apply { addProperty("value", str) }
            }
        }
        else -> JsonObject().apply { add("value", rawData) }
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
}
