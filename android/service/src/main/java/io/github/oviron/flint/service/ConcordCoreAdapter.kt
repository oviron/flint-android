package io.github.oviron.flint.service

import com.google.gson.JsonArray
import com.google.gson.JsonElement
import com.google.gson.JsonObject
import com.google.gson.JsonParser
import com.google.gson.JsonPrimitive
import io.github.oviron.flint.common.ActiveLibs
import io.github.oviron.flint.common.Logger
import io.github.oviron.libconcord.PlatformHost
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicLong

/**
 * [CoreAdapter] implementation backed by [ConcordTransport] (JNI `libconcord.so`
 * in production, fake in JVM unit tests) and [ConcordSessionClient].
 */
@Suppress("TooManyFunctions")
class ConcordCoreAdapter(
    private val transport: ConcordTransport,
    syncTimeoutSeconds: Long = 10L,
    private val delayRunTimeoutSeconds: Long = 6L,
    clientVersion: String = "1.0.2",
) : CoreAdapter {
    override val label: String = ActiveLibs.CONCORD
    override val coreSoName: String = "libconcord.so"
    override val requiredSo: List<String> = ActiveLibs.CONCORD_SO
    override val expectedBridgeAbi: Int
        get() = transport.expectedBridgeAbi

    @Volatile
    private var initialized: Boolean = false

    @Volatile
    private var loadFailedReason: String? = null

    @Volatile
    private var eventListener: ((String?) -> Unit)? = null

    @Volatile
    private var lastGroupOrder: List<String> = emptyList()

    private val appliedGeneration = AtomicLong(0L)
    private val fencedGeneration = AtomicLong(0L)
    private val uidPackages = ConcurrentHashMap<Int, String>()

    // Serializes quickSetup, setupConfig, and fenceConfig so a fence always waits
    // for any in-flight config apply before returning the applied generation.
    private val configExecutor = Executors.newSingleThreadExecutor { runnable ->
        Thread(runnable, "concord-config-mutator").apply { isDaemon = true }
    }

    private val client = ConcordSessionClient(
        transport = transport,
        syncTimeoutSeconds = syncTimeoutSeconds,
        clientVersion = clientVersion,
        onCoreEvent = { type, data -> emitCoreEvent(type, data) },
    )

    override fun load(dir: String) {
        loadFailedReason = null
        transport.load(dir)
        if (!transport.isLoaded()) {
            loadFailedReason = transport.loadFailureReason()
            return
        }
        if (client.ensureSession() == 0L) {
            loadFailedReason = client.lastSessionError ?: "concord session handshake failed"
        }
    }

    override fun isLoaded(): Boolean = transport.isLoaded() && loadFailedReason == null

    override fun loadFailureReason(): String = loadFailedReason ?: transport.loadFailureReason()

    override fun invokeAction(data: String, callback: (String?) -> Unit) {
        if (!isLoaded()) {
            callback(ConcordActionMapper.actionError("", "", loadFailureReason()))
            return
        }
        val actionObj = parseObject(data)
        val id = actionObj?.get("id")?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()
        val method = actionObj?.get("method")?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()
        val rawData = actionObj?.get("data")

        val localReply = handleLocalAction(id, method)
        when {
            localReply != null -> callback(localReply)
            method == "fenceConfig" -> handleFenceConfig(id, rawData, callback)
            method == "testGroups" -> handleDelayRun(id, rawData, callback)
            method == "probeCurrentProxyIp" -> handleProbeCurrentProxyIp(id, rawData, callback)
            method == "forwardHostLog" -> {
                handleForwardHostLog(rawData)
                callback(ConcordActionMapper.actionOk(id, method, JsonPrimitive(true)))
            }
            method == "deleteFile" -> handleDeleteFile(id, rawData, callback)
            method == "setupConfig" || method == "updateConfig" ->
                handleConfigMutation(id, method, data, rawData, callback)
            else -> dispatchMappedAction(id, method, data, rawData, callback)
        }
    }

    override fun quickSetup(
        initParamsString: String,
        setupParamsString: String,
        callback: (String?) -> Unit,
    ) {
        if (!isLoaded()) {
            callback(loadFailureReason())
            return
        }
        configExecutor.execute {
            val setupElement = parseElement(setupParamsString)
            val gen = extractGeneration(setupElement)
            val staleBeforeInit = gen?.let(::checkGenerationRefusal)
            if (staleBeforeInit != null) {
                callback(staleBeforeInit)
                return@execute
            }
            val initParams = ConcordActionMapper.mapInitParams(parseElement(initParamsString))
            val initReq = ConcordActionMapper.buildRpc(
                client.nextId("quick-init"),
                "initClash",
                "core.init",
                initParams,
            )
            val initResp = client.sendRpcSync(initReq)
            if (initResp == null) {
                callback("core.init timed out")
                return@execute
            }
            val initError = ConcordActionMapper.extractRpcError(initResp)
            if (initError != null) {
                callback(initError)
                return@execute
            }
            initialized = true
            client.lastInitParams = initParams
            client.onCoreInitialized()

            val applyReq = ConcordActionMapper.buildRpc(
                client.nextId("quick-apply"),
                "setupConfig",
                "config.apply",
                ConcordActionMapper.mapSetupParams(setupElement),
            )
            val applyResp = client.sendRpcSync(applyReq)
            if (applyResp == null) {
                callback("config.apply timed out")
                return@execute
            }
            val applyError = ConcordActionMapper.extractRpcError(applyResp)
            if (applyError == null && gen != null) {
                advanceAppliedGeneration(gen)
            }
            callback(applyError.orEmpty())
        }
    }

    override fun startTun(
        fd: Int,
        bridge: CoreTunBridge,
        device: String,
        stack: String,
        address: String,
        dns: String,
        mtu: Int,
    ): String? {
        if (!isLoaded()) return loadFailureReason()
        val hostRc = installPlatformHost(bridge)
        if (hostRc != 0) {
            Logger.e("ConcordAdapter", "concord_set_platform_host returned $hostRc")
            if (fd >= 0) runCatching { android.os.ParcelFileDescriptor.adoptFd(fd).close() }
            return "concord_set_platform_host failed: $hostRc"
        }
        val handle = transport.adoptFd(fd)
        if (handle == 0L) {
            if (fd >= 0) runCatching { android.os.ParcelFileDescriptor.adoptFd(fd).close() }
            clearPlatformHost()
            return "concord_adopt_fd failed"
        }
        val req = ConcordActionMapper.buildRpc(
            id = client.nextId("tun-start"),
            actionMethod = "tunStart",
            rpcMethod = "tun.start",
            params = ConcordActionMapper.buildTunStartParams(handle, mtu, address, dns),
        )
        val raw = client.sendRpcSync(req)
        val err = if (raw == null) {
            Logger.e("ConcordAdapter", "tun.start timed out; sending tun.stop")
            sendTunStopBestEffort()
            "tun.start timed out"
        } else {
            ConcordActionMapper.extractRpcError(raw)
        }
        if (err != null) {
            Logger.e("ConcordAdapter", "tun.start failed: $err")
            clearPlatformHost()
        } else {
            Logger.i("ConcordAdapter", "TUN started via libconcord: handle=$handle mtu=$mtu address=$address")
        }
        return err
    }

    override fun stopTun() {
        try {
            if (isLoaded() && client.sessionId != 0L) {
                sendTunStopBestEffort()
            }
        } finally {
            clearPlatformHost()
        }
    }

    override fun setEventListener(listener: ((String?) -> Unit)?) {
        eventListener = listener
    }

    override fun updateDns(dns: String) {
        if (!isLoaded() || client.sessionId == 0L) return
        val req = ConcordActionMapper.buildRpc(
            client.nextId("dns-update"),
            "updateDns",
            "network.update",
            ConcordActionMapper.buildNetworkUpdateParams(dns),
        )
        client.sendRpc(req) {}
    }

    override fun forceGc() {
        if (!isLoaded() || client.sessionId == 0L) return
        val req = ConcordActionMapper.buildRpc(client.nextId("gc"), "forceGc", "core.releaseMemory", JsonObject())
        client.sendRpc(req) {}
    }

    override fun getTraffic(): String = client.lastTrafficJson

    private fun handleFenceConfig(id: String, rawData: JsonElement?, callback: (String?) -> Unit) {
        configExecutor.execute {
            extractGeneration(rawData)?.let { fencedGeneration.accumulateAndGet(it, ::maxOf) }
            val payload = JsonObject().apply { addProperty("applied", appliedGeneration.get()) }
            callback(ConcordActionMapper.actionOk(id, "fenceConfig", payload))
        }
    }

    private fun handleConfigMutation(
        id: String,
        method: String,
        data: String,
        rawData: JsonElement?,
        callback: (String?) -> Unit,
    ) {
        configExecutor.execute {
            val gen = extractGeneration(rawData)
            val staleRefusal = gen?.let(::checkGenerationRefusal)
            if (staleRefusal != null) {
                callback(ConcordActionMapper.actionOk(id, method, JsonPrimitive(staleRefusal)))
                return@execute
            }
            val request = ConcordActionMapper.toJsonRpc(data)
                ?: return@execute callback(ConcordActionMapper.actionError(id, method, "invalid $method"))
            val raw = client.sendRpcSync(request)
                ?: return@execute callback(ConcordActionMapper.actionError(id, method, "${request.rpcMethod} timed out"))
            if (ConcordActionMapper.extractRpcError(raw) == null && gen != null) {
                advanceAppliedGeneration(gen)
            }
            callback(ConcordActionMapper.fromJsonRpcResponse(request, raw))
        }
    }

    private fun dispatchMappedAction(
        id: String,
        method: String,
        data: String,
        rawData: JsonElement?,
        callback: (String?) -> Unit,
    ) {
        val request = ConcordActionMapper.toJsonRpc(data)
            ?: return callback(ConcordActionMapper.actionError(id, method, "unsupported by concord: $method"))
        client.sendRpc(request) { raw ->
            val err = ConcordActionMapper.extractRpcError(raw)
            if (err != null) {
                Logger.w("ConcordAdapter", "RPC $method failed: $err")
            }
            when (request.actionMethod) {
                "initClash" -> if (err == null) {
                    initialized = true
                    client.lastInitParams = ConcordActionMapper.mapInitParams(rawData)
                    client.runAsync { client.onCoreInitialized() }
                }
                "shutdown" -> {
                    initialized = false
                    clearPlatformHost()
                    client.runAsync { client.shutdownSession() }
                }
            }
            callback(
                ConcordActionMapper.fromJsonRpcResponse(request, raw) { order ->
                    lastGroupOrder = order
                },
            )
        }
    }

    private fun handleDelayRun(id: String, rawData: JsonElement?, callback: (String?) -> Unit) {
        val actionJson = JsonObject().apply {
            addProperty("id", id.ifEmpty { client.nextId("delay-run") })
            addProperty("method", "testGroups")
            if (rawData != null) add("data", rawData)
        }.toString()
        val req = ConcordActionMapper.toJsonRpc(actionJson)
            ?: return callback(ConcordActionMapper.actionOk(id, "testGroups", JsonPrimitive("[]")))
        client.runDelayStream(req, delayRunTimeoutSeconds) { out ->
            callback(ConcordActionMapper.actionOk(id, "testGroups", JsonPrimitive(out.toString())))
        }
    }

    private fun handleProbeCurrentProxyIp(
        id: String,
        rawData: JsonElement?,
        callback: (String?) -> Unit,
    ) {
        val modeHint = rawData
            ?.takeIf { it.isJsonPrimitive }
            ?.asString
            ?.trim()
            ?.lowercase()
            .orEmpty()
        when (modeHint) {
            "direct" -> sendOutboundIpProbe(id, "DIRECT", callback)
            "global" -> sendOutboundIpProbe(id, "GLOBAL", callback)
            "" -> resolveModeThenProbeAsync(id, callback)
            else -> resolveMatchTargetAsync(id, callback)
        }
    }

    private fun resolveModeThenProbeAsync(id: String, callback: (String?) -> Unit) {
        val req = ConcordActionMapper.buildRpc(
            client.nextId("general"),
            "probeCurrentProxyIp",
            "config.general",
            JsonObject(),
        )
        client.sendRpc(req) { raw ->
            val mode = raw
                .takeIf { ConcordActionMapper.extractRpcError(it) == null }
                ?.let(::parseObject)
                ?.getAsJsonObject("result")
                ?.get("mode")
                ?.takeIf { it.isJsonPrimitive }
                ?.asString
                ?.trim()
                ?.lowercase()
            when (mode) {
                "direct" -> sendOutboundIpProbe(id, "DIRECT", callback)
                "global" -> sendOutboundIpProbe(id, "GLOBAL", callback)
                "rule" -> resolveMatchTargetAsync(id, callback)
                else -> callback(ConcordActionMapper.actionOk(id, "probeCurrentProxyIp", JsonPrimitive("")))
            }
        }
    }

    /**
     * Intentionally resolves only the top-level `MATCH` rule target (mirroring
     * `probe.go` in `libmihomo-android`): this probes the exit route, bypassing
     * narrower domain/IP rules. When `rule.list` fails or cannot be parsed,
     * returns an empty body so Dart falls back cleanly instead of showing REJECT.
     */
    private fun resolveMatchTargetAsync(id: String, callback: (String?) -> Unit) {
        val req = ConcordActionMapper.buildRpc(
            client.nextId("rule-list"),
            "probeCurrentProxyIp",
            "rule.list",
            JsonObject(),
        )
        client.sendRpc(req) { raw ->
            val rules = raw
                .takeIf { ConcordActionMapper.extractRpcError(it) == null }
                ?.let(::parseObject)
                ?.get("result")
                ?.takeIf { it.isJsonObject }
                ?.asJsonObject
                ?.get("rules")
                ?.takeIf { it.isJsonArray }
                ?.asJsonArray
            if (rules == null) {
                callback(ConcordActionMapper.actionOk(id, "probeCurrentProxyIp", JsonPrimitive("")))
                return@sendRpc
            }
            val matchTarget = rules
                .asSequence()
                .mapNotNull { el -> el.takeIf { it.isJsonObject }?.asJsonObject }
                .firstOrNull { rule ->
                    rule.get("type")?.takeIf { it.isJsonPrimitive }?.asString.equals("MATCH", ignoreCase = true)
                }
                ?.get("target")
                ?.takeIf { it.isJsonPrimitive }
                ?.asString
                ?.takeIf { it.isNotBlank() }
            if (matchTarget == null || matchTarget.equals("REJECT", ignoreCase = true)) {
                callback(ConcordActionMapper.actionOk(id, "probeCurrentProxyIp", JsonPrimitive(REJECTED_PROBE_BODY)))
            } else {
                sendOutboundIpProbe(id, matchTarget, callback)
            }
        }
    }

    private fun sendOutboundIpProbe(
        id: String,
        target: String,
        callback: (String?) -> Unit,
    ) {
        val params = JsonObject().apply {
            addProperty("proxy", target)
            add("urls", JsonArray().apply { add(PROBE_URL) })
            addProperty("timeout", PROBE_TIMEOUT_MS)
        }
        val req = ConcordActionMapper.buildRpc(
            client.nextId("probe-ip"),
            "probeCurrentProxyIp",
            "probe.outboundIp",
            params,
        )
        client.sendRpc(req) { raw ->
            callback(ConcordActionMapper.actionOk(id, "probeCurrentProxyIp", JsonPrimitive(extractProbeBody(raw))))
        }
    }

    private fun extractProbeBody(raw: String): String {
        if (ConcordActionMapper.extractRpcError(raw) != null) return ""
        val result = parseObject(raw)?.getAsJsonObject("result") ?: return ""
        val err = result.get("error")?.takeIf { it.isJsonPrimitive }?.asString
        if (!err.isNullOrEmpty()) return ""
        return result.get("body")?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()
    }

    @Suppress("CyclomaticComplexMethod")
    private fun handleLocalAction(id: String, method: String): String? = when (method) {
        "getIsInit" -> ConcordActionMapper.actionOk(id, method, JsonPrimitive(initialized))
        "queryProxyGroupOrder" -> {
            val arr = JsonArray().apply { lastGroupOrder.forEach(::add) }
            ConcordActionMapper.actionOk(id, method, JsonPrimitive(arr.toString()))
        }
        "getTraffic" -> ConcordActionMapper.actionOk(id, method, JsonPrimitive(client.lastTrafficJson))
        "getTotalTraffic" -> ConcordActionMapper.actionOk(id, method, JsonPrimitive(client.lastTotalTrafficJson))
        "getConnections" -> ConcordActionMapper.actionOk(id, method, JsonPrimitive(client.lastConnectionsJson))
        "subscribeConnections" -> {
            client.subscribeConnections()
            ConcordActionMapper.actionOk(id, method, JsonPrimitive(true))
        }
        "unsubscribeConnections" -> {
            client.unsubscribeConnections()
            ConcordActionMapper.actionOk(id, method, JsonPrimitive(true))
        }
        "startLog" -> {
            client.subscribeLogs()
            ConcordActionMapper.actionOk(id, method, JsonPrimitive(""))
        }
        "stopLog" -> {
            client.unsubscribeLogs()
            ConcordActionMapper.actionOk(id, method, JsonPrimitive(""))
        }
        "getDnsQueries" -> ConcordActionMapper.actionOk(id, method, JsonPrimitive(client.getDnsQueriesJson()))
        "clearDnsQueries" -> {
            client.clearDnsQueries()
            ConcordActionMapper.actionOk(id, method, JsonPrimitive(true))
        }
        "setLogFilePath", "setLogcatLevel", "setFileLevel", "setFileEnabled" ->
            ConcordActionMapper.actionOk(id, method, JsonPrimitive(""))
        else -> null
    }

    private fun installPlatformHost(bridge: CoreTunBridge): Int =
        transport.setPlatformHost(object : PlatformHost {
            override fun protect(fd: Int): Boolean = bridge.protect(fd)

            override fun resolveUid(protocol: Int, source: String, target: String): Int {
                val resolved = bridge.resolverProcess(protocol, source, target, -1)
                val uid = resolved.substringBefore('\n').toIntOrNull() ?: -1
                val pkg = resolved.substringAfter('\n', "")
                if (uid >= 0) {
                    if (pkg.isNotEmpty()) uidPackages[uid] = pkg else uidPackages.remove(uid)
                }
                return uid
            }

            override fun resolvePackage(uid: Int): String = uidPackages[uid].orEmpty()
        })

    private fun sendTunStopBestEffort() {
        val req = ConcordActionMapper.buildRpc(client.nextId("tun-stop"), "tunStop", "tun.stop", JsonObject())
        client.sendRpcSync(req, timeoutSeconds = TUN_STOP_TIMEOUT_SECONDS)
    }

    private fun clearPlatformHost() {
        runCatching { transport.setPlatformHost(null) }
        uidPackages.clear()
    }

    private fun emitCoreEvent(type: String, data: JsonElement) {
        val listener = eventListener ?: return
        val coreEvent = JsonObject().apply {
            addProperty("type", type)
            add("data", data)
        }
        val payload = ConcordActionMapper.actionOk("", "message", coreEvent)
        runCatching { listener(payload) }
            .onFailure { err -> Logger.e("ConcordAdapter", "eventListener failed: ${err.javaClass.simpleName}") }
    }

    private fun checkGenerationRefusal(gen: Long): String? {
        val applied = appliedGeneration.get()
        if (gen <= applied) return "stale generation $gen ≤ $applied"
        val fenced = fencedGeneration.get()
        if (gen < fenced) return "stale generation $gen < $fenced (fenced)"
        return null
    }

    private fun advanceAppliedGeneration(gen: Long) {
        appliedGeneration.accumulateAndGet(gen, ::maxOf)
    }

    private fun handleDeleteFile(id: String, rawData: JsonElement?, callback: (String?) -> Unit) {
        val path = rawData?.takeIf { it.isJsonPrimitive }?.asString?.trim().orEmpty()
        if (path.isEmpty()) {
            callback(ConcordActionMapper.actionError(id, "deleteFile", "empty path"))
            return
        }
        val target = java.io.File(path)
        val err = runCatching {
            if (target.exists() && !target.delete()) "failed to delete $path" else ""
        }.getOrElse { it.message ?: it.javaClass.simpleName }
        if (err.isEmpty()) {
            callback(ConcordActionMapper.actionOk(id, "deleteFile", JsonPrimitive("")))
        } else {
            callback(ConcordActionMapper.actionError(id, "deleteFile", err))
        }
    }

    private fun handleForwardHostLog(rawData: JsonElement?) {
        val obj = when {
            rawData == null -> null
            rawData.isJsonObject -> rawData.asJsonObject
            rawData.isJsonPrimitive && rawData.asJsonPrimitive.isString -> parseObject(rawData.asString)
            else -> null
        } ?: return
        val tag = obj.get("tag")?.takeIf { it.isJsonPrimitive }?.asString?.takeIf { it.isNotBlank() } ?: "host"
        val payload = obj.get("payload")?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()
        // Matches Dart's LogLevel index (0=debug, 1=info, 2=warning, 3=error, 4=silent).
        // Write directly to android.util.Log: calling Logger.* here recurses back into forwardHostLog.
        val level = obj.get("level")?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isNumber }?.asInt ?: 1
        runCatching {
            when (level) {
                0 -> android.util.Log.d(tag, payload)
                2 -> android.util.Log.w(tag, payload)
                3 -> android.util.Log.e(tag, payload)
                4 -> Unit
                else -> android.util.Log.i(tag, payload)
            }
        }
    }

    private fun extractGeneration(rawData: JsonElement?): Long? {
        val obj = when {
            rawData == null -> null
            rawData.isJsonObject -> rawData.asJsonObject
            rawData.isJsonPrimitive && rawData.asJsonPrimitive.isString -> parseObject(rawData.asString)
            else -> null
        }
        return obj?.get("generation")?.takeIf { it.isJsonPrimitive }?.asLong
    }

    private fun parseElement(json: String) =
        runCatching { JsonParser.parseString(json) }.getOrNull()

    private fun parseObject(json: String): JsonObject? =
        parseElement(json)?.takeIf { it.isJsonObject }?.asJsonObject

    companion object {
        private const val TUN_STOP_TIMEOUT_SECONDS = 3L
        private const val PROBE_URL = "https://ipinfo.io/json"
        private const val PROBE_TIMEOUT_MS = 8_000L
        private const val REJECTED_PROBE_BODY = """{"status":"REJECT"}"""
    }
}
