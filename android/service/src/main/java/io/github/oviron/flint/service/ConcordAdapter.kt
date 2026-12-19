package io.github.oviron.flint.service

import com.google.gson.JsonArray
import com.google.gson.JsonObject
import com.google.gson.JsonParser
import com.google.gson.JsonPrimitive
import io.github.oviron.flint.common.ActiveLibs
import io.github.oviron.flint.common.Logger
import io.github.oviron.libconcord.Concord
import io.github.oviron.libconcord.PlatformHost
import io.github.oviron.libconcord.SessionCallback
import java.nio.charset.StandardCharsets
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicReference

/**
 * [CoreAdapter] implementation backed by `io.github.oviron.libconcord.Concord`
 * and its JSON-RPC 2.0 session ABI (`concord_open_callback`, `concord_send`,
 * `concord_close`, `concord_adopt_fd`).
 */
@Suppress("TooManyFunctions")
object ConcordAdapter : CoreAdapter {
    private const val SYNC_TIMEOUT_SECONDS = 10L
    private const val EMPTY_TRAFFIC = """{"up":0,"down":0}"""

    override val label: String = ActiveLibs.CONCORD
    override val coreSoName: String = "libconcord.so"
    override val requiredSo: List<String> = ActiveLibs.CONCORD_SO
    override val expectedBridgeAbi: Int
        get() = Concord.EXPECTED_BRIDGE_ABI

    @Volatile
    private var sessionId: Long = 0L

    @Volatile
    private var initialized: Boolean = false

    @Volatile
    private var eventListener: ((String?) -> Unit)? = null

    @Volatile
    private var lastGroupOrder: List<String> = emptyList()

    @Volatile
    private var lastTrafficJson: String = EMPTY_TRAFFIC

    @Volatile
    private var lastTotalTrafficJson: String = EMPTY_TRAFFIC

    @Volatile
    private var trafficSubId: Long? = null

    private val trafficSubscribed = AtomicBoolean(false)
    private val internalSeq = AtomicInteger(0)
    private val pending = ConcurrentHashMap<String, (String?) -> Unit>()
    private val pendingRaw = ConcurrentHashMap<String, (String) -> Unit>()
    private val pendingMeta = ConcurrentHashMap<String, ConcordActionMapper.RpcRequest>()
    private val uidPackages = ConcurrentHashMap<Int, String>()

    override fun load(dir: String) {
        Concord.load(dir)
        if (Concord.isLoaded()) {
            ensureSession()
        }
    }

    override fun isLoaded(): Boolean = Concord.isLoaded()

    override fun loadFailureReason(): String {
        val error = runCatching { Concord.assertReady() }.exceptionOrNull() ?: return "unknown"
        val cause = error.cause ?: error
        return cause.message ?: cause.javaClass.simpleName
    }

    override fun invokeAction(data: String, callback: (String?) -> Unit) {
        if (!Concord.isLoaded()) {
            callback(ConcordActionMapper.actionError("", "", "concord is not loaded"))
            return
        }
        val actionObj = parseObject(data)
        val id = actionObj?.get("id")?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()
        val method = actionObj?.get("method")?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()

        val localReply = handleLocalAction(id, method)
        if (localReply != null) {
            callback(localReply)
            return
        }

        val request = ConcordActionMapper.toJsonRpc(data)
        if (request == null) {
            callback(ConcordActionMapper.actionOk(id, method))
            return
        }

        sendRpc(request) { raw ->
            if (request.actionMethod == "initClash" && ConcordActionMapper.extractRpcError(raw) == null) {
                initialized = true
                subscribeTrafficWatch()
            }
            val translated = ConcordActionMapper.fromJsonRpcResponse(request, raw) { order ->
                lastGroupOrder = order
            }
            callback(translated)
        }
    }

    override fun quickSetup(
        initParamsString: String,
        setupParamsString: String,
        callback: (String?) -> Unit,
    ) {
        if (!Concord.isLoaded()) {
            callback("concord is not loaded")
            return
        }
        val initId = nextInternalId("quick-init")
        val initReq = ConcordActionMapper.buildRpc(
            id = initId,
            actionMethod = "initClash",
            rpcMethod = "core.init",
            params = ConcordActionMapper.mapInitParams(parseElement(initParamsString)),
        )
        sendRpc(initReq) { initResp ->
            val initError = ConcordActionMapper.extractRpcError(initResp)
            if (initError != null) {
                callback(initError)
                return@sendRpc
            }
            initialized = true
            subscribeTrafficWatch()
            val applyId = nextInternalId("quick-apply")
            val applyReq = ConcordActionMapper.buildRpc(
                id = applyId,
                actionMethod = "setupConfig",
                rpcMethod = "config.apply",
                params = ConcordActionMapper.mapSetupParams(parseElement(setupParamsString)),
            )
            sendRpc(applyReq) { applyResp ->
                callback(ConcordActionMapper.extractRpcError(applyResp).orEmpty())
            }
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
        if (!Concord.isLoaded()) return "concord is not loaded"
        installPlatformHost(bridge)
        val handle = Concord.adoptFd(fd)
        if (handle == 0L) return "concord_adopt_fd failed"
        val req = ConcordActionMapper.buildRpc(
            id = nextInternalId("tun-start"),
            actionMethod = "tunStart",
            rpcMethod = "tun.start",
            params = ConcordActionMapper.buildTunStartParams(
                handle = handle,
                mtu = mtu,
                address = address,
                dns = dns,
            ),
        )
        val raw = sendRpcSync(req) ?: return "tun.start timed out"
        val err = ConcordActionMapper.extractRpcError(raw)
        if (err != null) {
            Logger.e("ConcordAdapter", "tun.start failed: $err")
        } else {
            Logger.i("ConcordAdapter", "TUN started via libconcord: handle=$handle mtu=$mtu address=$address")
        }
        return err
    }

    private fun installPlatformHost(bridge: CoreTunBridge) {
        val rc = Concord.setPlatformHost(object : PlatformHost {
            override fun protect(fd: Int): Boolean = bridge.protect(fd)

            override fun resolveUid(protocol: Int, source: String, target: String): Int {
                val resolved = bridge.resolverProcess(protocol, source, target, -1)
                val uid = resolved.substringBefore('\n').toIntOrNull() ?: -1
                val pkg = resolved.substringAfter('\n', "")
                if (uid >= 0 && pkg.isNotEmpty()) {
                    uidPackages[uid] = pkg
                }
                return uid
            }

            override fun resolvePackage(uid: Int): String = uidPackages[uid].orEmpty()
        })
        if (rc != 0) {
            Logger.e("ConcordAdapter", "concord_set_platform_host returned $rc")
        }
    }

    override fun stopTun() {
        if (!Concord.isLoaded() || sessionId == 0L) return
        val req = ConcordActionMapper.buildRpc(
            id = nextInternalId("tun-stop"),
            actionMethod = "tunStop",
            rpcMethod = "tun.stop",
            params = JsonObject(),
        )
        sendRpc(req) {}
    }

    override fun setEventListener(listener: ((String?) -> Unit)?) {
        eventListener = listener
    }

    override fun updateDns(dns: String) {
        if (!Concord.isLoaded() || sessionId == 0L) return
        val req = ConcordActionMapper.buildRpc(
            id = nextInternalId("dns-update"),
            actionMethod = "updateDns",
            rpcMethod = "network.update",
            params = ConcordActionMapper.buildNetworkUpdateParams(dns),
        )
        sendRpc(req) {}
    }

    override fun forceGc() {
        if (!Concord.isLoaded() || sessionId == 0L) return
        val req = ConcordActionMapper.buildRpc(
            id = nextInternalId("gc"),
            actionMethod = "forceGc",
            rpcMethod = "core.releaseMemory",
            params = JsonObject(),
        )
        sendRpc(req) {}
    }

    override fun getTraffic(): String = lastTrafficJson

    @Suppress("CyclomaticComplexMethod")
    private fun handleLocalAction(id: String, method: String): String? = when (method) {
        "getIsInit" -> ConcordActionMapper.actionOk(id, method, JsonPrimitive(initialized))
        "queryProxyGroupOrder" -> {
            val arr = JsonArray().apply { lastGroupOrder.forEach(::add) }
            ConcordActionMapper.actionOk(id, method, JsonPrimitive(arr.toString()))
        }
        "getTraffic" -> ConcordActionMapper.actionOk(id, method, JsonPrimitive(lastTrafficJson))
        "getTotalTraffic" -> ConcordActionMapper.actionOk(id, method, JsonPrimitive(lastTotalTrafficJson))
        "getDnsQueries" -> ConcordActionMapper.actionOk(id, method, JsonPrimitive("[]"))
        "clearDnsQueries" -> ConcordActionMapper.actionOk(id, method, JsonPrimitive(true))
        "subscribeConnections", "unsubscribeConnections" ->
            ConcordActionMapper.actionOk(id, method, JsonPrimitive(true))
        "setLogFilePath", "setLogcatLevel", "setFileLevel", "setFileEnabled",
        "forwardHostLog", "startLog", "stopLog",
        -> ConcordActionMapper.actionOk(id, method, JsonPrimitive(""))
        else -> null
    }

    private fun subscribeTrafficWatch() {
        if (!trafficSubscribed.compareAndSet(false, true)) return
        val req = ConcordActionMapper.buildRpc(
            id = nextInternalId("traffic-watch"),
            actionMethod = "trafficWatch",
            rpcMethod = "traffic.watch",
            params = ConcordActionMapper.buildTrafficWatchParams(),
        )
        sendRpc(req) { raw ->
            val result = parseObject(raw)?.getAsJsonObject("result") ?: run {
                trafficSubscribed.set(false)
                return@sendRpc
            }
            result.get("sub")?.takeIf { it.isJsonPrimitive }?.asLong?.let { trafficSubId = it }
            val snap = result.getAsJsonObject("snapshot") ?: return@sendRpc
            updateTrafficCache(snap)
        }
    }

    private fun replenishCredit(sub: Long) {
        val session = sessionId
        if (session == 0L || !Concord.isLoaded()) return
        val credit = JsonObject().apply {
            addProperty("jsonrpc", "2.0")
            addProperty("method", "\$/credit")
            add(
                "params",
                JsonObject().apply {
                    addProperty("sub", sub)
                    addProperty("n", 1)
                },
            )
        }.toString()
        Concord.send(session, credit.toByteArray(StandardCharsets.UTF_8))
    }

    private fun updateTrafficCache(sample: JsonObject) {
        val up = sample.get("up")?.takeIf { it.isJsonPrimitive }?.asLong ?: 0L
        val down = sample.get("down")?.takeIf { it.isJsonPrimitive }?.asLong ?: 0L
        val totalUp = sample.get("totalUp")?.takeIf { it.isJsonPrimitive }?.asLong ?: up
        val totalDown = sample.get("totalDown")?.takeIf { it.isJsonPrimitive }?.asLong ?: down
        lastTrafficJson = JsonObject().apply {
            addProperty("up", up)
            addProperty("down", down)
        }.toString()
        lastTotalTrafficJson = JsonObject().apply {
            addProperty("up", totalUp)
            addProperty("down", totalDown)
        }.toString()
    }

    private fun sendRpc(request: ConcordActionMapper.RpcRequest, onRawResponse: (String) -> Unit) {
        val session = ensureSession()
        if (session == 0L) {
            onRawResponse("""{"jsonrpc":"2.0","id":"${request.id}","error":{"code":-1,"message":"failed to open concord session"}}""")
            return
        }
        val key = request.id
        if (key.isNotEmpty()) {
            pendingRaw[key] = onRawResponse
            pendingMeta[key] = request
        }
        val bytes = request.jsonRpc.toByteArray(StandardCharsets.UTF_8)
        if (Concord.send(session, bytes) == 0) {
            pendingRaw.remove(key)
            pendingMeta.remove(key)
            onRawResponse("""{"jsonrpc":"2.0","id":"$key","error":{"code":-1,"message":"concord_send failed"}}""")
        } else if (key.isEmpty()) {
            onRawResponse("""{"jsonrpc":"2.0","id":"","result":{}}""")
        }
    }

    private fun sendRpcSync(request: ConcordActionMapper.RpcRequest): String? {
        val latch = CountDownLatch(1)
        val answer = AtomicReference<String?>(null)
        sendRpc(request) { raw ->
            answer.set(raw)
            latch.countDown()
        }
        val completed = latch.await(SYNC_TIMEOUT_SECONDS, TimeUnit.SECONDS)
        if (!completed) {
            pendingRaw.remove(request.id)
            pendingMeta.remove(request.id)
            return null
        }
        return answer.get()
    }

    @Synchronized
    private fun ensureSession(): Long {
        if (sessionId != 0L) return sessionId
        val opened = Concord.openCallback(object : SessionCallback {
            override fun onMessage(bytes: ByteArray): Boolean {
                runCatching {
                    dispatchMessage(String(bytes, StandardCharsets.UTF_8))
                }.onFailure { err ->
                    Logger.e("ConcordAdapter", "dispatchMessage failed: ${err.javaClass.simpleName}")
                }
                return true
            }
        })
        if (opened == 0L) return 0L
        sessionId = opened
        val helloParams = JsonObject().apply {
            add(
                "protocol",
                JsonObject().apply {
                    addProperty("min", 1)
                    addProperty("max", 1)
                },
            )
            add(
                "client",
                JsonObject().apply {
                    addProperty("name", "flint-android")
                    addProperty("version", "1.0.2")
                },
            )
        }
        val helloReq = ConcordActionMapper.buildRpc(
            id = nextInternalId("hello"),
            actionMethod = "hello",
            rpcMethod = "core.hello",
            params = helloParams,
        )
        pendingRaw[helloReq.id] = { raw ->
            val err = ConcordActionMapper.extractRpcError(raw)
            if (err != null) {
                Logger.e("ConcordAdapter", "core.hello failed: $err")
            } else {
                Logger.i("ConcordAdapter", "core.hello accepted on session $opened")
            }
        }
        pendingMeta[helloReq.id] = helloReq
        if (Concord.send(opened, helloReq.jsonRpc.toByteArray(StandardCharsets.UTF_8)) == 0) {
            pendingRaw.remove(helloReq.id)
            pendingMeta.remove(helloReq.id)
            Concord.close(opened)
            sessionId = 0L
            return 0L
        }
        return sessionId
    }

    private fun dispatchMessage(raw: String) {
        val parsed = parseObject(raw)
        val id = parsed?.get("id")?.takeIf { it.isJsonPrimitive }?.asString
        if (id != null) {
            val rawCb = pendingRaw.remove(id)
            val meta = pendingMeta.remove(id)
            if (rawCb != null) {
                rawCb(raw)
                return
            }
            val cb = pending.remove(id)
            if (cb != null && meta != null) {
                cb(ConcordActionMapper.fromJsonRpcResponse(meta, raw))
                return
            }
            return
        }
        val notifMethod = parsed?.get("method")?.takeIf { it.isJsonPrimitive }?.asString
        if (notifMethod == "\$/event") {
            val params = parsed.getAsJsonObject("params")
            val sub = params?.get("sub")?.takeIf { it.isJsonPrimitive }?.asLong
            if (sub != null && sub == trafficSubId) {
                params.getAsJsonArray("events")?.lastOrNull()
                    ?.takeIf { it.isJsonObject }?.asJsonObject
                    ?.let(::updateTrafficCache)
                replenishCredit(sub)
                return
            }
            eventListener?.invoke(raw)
        }
    }

    private fun nextInternalId(prefix: String): String = "$prefix-${internalSeq.incrementAndGet()}"

    private fun parseElement(json: String) =
        runCatching { JsonParser.parseString(json) }.getOrNull()

    private fun parseObject(json: String): JsonObject? =
        parseElement(json)?.takeIf { it.isJsonObject }?.asJsonObject
}
