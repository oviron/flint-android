package io.github.oviron.flint.service

import com.google.gson.JsonArray
import com.google.gson.JsonElement
import com.google.gson.JsonObject
import io.github.oviron.flint.common.Logger
import io.github.oviron.libconcord.SessionCallback
import java.nio.charset.StandardCharsets
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.ScheduledFuture
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicReference

/**
 * Manages the JSON-RPC 2.0 session over [ConcordTransport]:
 * mandatory synchronous `core.hello` handshake, per-session isolation,
 * bounded pending callbacks with single-shot completion, automatic reopen
 * with cached `core.init`, and flow-controlled `$/event` streams using
 * Concord's wire format (`params.data`, `$/cancel` by request `id`).
 */
@Suppress("TooManyFunctions", "LargeClass")
internal class ConcordSessionClient(
    private val transport: ConcordTransport,
    private val syncTimeoutSeconds: Long = 10L,
    private val clientVersion: String = "1.0.2",
    private val onCoreEvent: (type: String, data: JsonElement) -> Unit,
    private val wantBackgroundLogs: () -> Boolean = { false },
    private val onBackgroundLog: (level: String, payload: String) -> Unit = { _, _ -> },
) {
    private class PendingCall(
        val callback: (String) -> Unit,
        val timeout: ScheduledFuture<*>? = null,
    )

    private class DelayStreamState(
        val reqId: String,
        val onComplete: (JsonArray) -> Unit,
        val items: CopyOnWriteArrayList<JsonObject> = CopyOnWriteArrayList(),
        val completed: AtomicBoolean = AtomicBoolean(false),
    ) {
        @Volatile
        var timeout: ScheduledFuture<*>? = null
    }

    private class SessionState(val id: Long) {
        val closed = AtomicBoolean(false)
        val pendingRaw = ConcurrentHashMap<String, PendingCall>()
        val delayStreams = ConcurrentHashMap<Long, DelayStreamState>()
        val activeConnections = ConcurrentHashMap<String, JsonObject>()

        @Volatile
        var trafficSubId: Long? = null

        @Volatile
        var trafficReqId: String? = null

        @Volatile
        var connectionsSubId: Long? = null

        @Volatile
        var connectionsReqId: String? = null

        @Volatile
        var logSubId: Long? = null

        @Volatile
        var logReqId: String? = null

        @Volatile
        var dnsSubId: Long? = null

        @Volatile
        var dnsReqId: String? = null
    }

    private val sessionLock = Any()
    private val scheduler = Executors.newSingleThreadScheduledExecutor { runnable ->
        Thread(runnable, "concord-rpc-timeout").apply { isDaemon = true }
    }

    @Volatile
    private var activeSession: SessionState? = null

    val sessionId: Long
        get() = activeSession?.id ?: 0L

    @Volatile
    var lastSessionError: String? = null
        private set

    @Volatile
    var lastInitParams: JsonObject? = null

    @Volatile
    var lastTrafficJson: String = EMPTY_TRAFFIC
        private set

    @Volatile
    var lastTotalTrafficJson: String = EMPTY_TRAFFIC
        private set

    @Volatile
    var lastConnectionsJson: String = EMPTY_CONNECTIONS
        private set

    private val wantTraffic = AtomicBoolean(false)
    private val wantConnections = AtomicBoolean(false)
    private val wantLogs = AtomicBoolean(false)
    private val wantDns = AtomicBoolean(false)
    private val dnsBuffer = ConcordDnsBuffer()
    private val internalSeq = AtomicInteger(0)

    fun nextId(prefix: String): String = "$prefix-${internalSeq.incrementAndGet()}"

    fun runAsync(block: () -> Unit) {
        scheduler.execute(block)
    }

    fun ensureSession(): Long {
        activeSession?.takeIf { !it.closed.get() }?.let { return it.id }
        synchronized(sessionLock) {
            activeSession?.takeIf { !it.closed.get() }?.let { return it.id }
            val state = openAndHandshake() ?: return 0L
            activeSession = state
            lastSessionError = null
            restoreSubscriptions(state)
            return state.id
        }
    }

    fun sendRpc(request: ConcordActionMapper.RpcRequest, onRawResponse: (String) -> Unit) {
        val state = acquireSession()
        if (state == null) {
            onRawResponse(rpcErrorJson(request.id, lastSessionError ?: "failed to open concord session"))
            return
        }
        sendOnSession(state, request, onRawResponse, closeOnFailure = true)
    }

    fun sendRpcSync(request: ConcordActionMapper.RpcRequest, timeoutSeconds: Long = syncTimeoutSeconds): String? {
        val latch = CountDownLatch(1)
        val answer = AtomicReference<String?>(null)
        sendRpc(request) { raw ->
            answer.set(raw)
            latch.countDown()
        }
        val completed = latch.await(timeoutSeconds, TimeUnit.SECONDS)
        if (!completed) {
            activeSession?.pendingRaw?.remove(request.id)?.timeout?.cancel(false)
            return null
        }
        return answer.get()
    }

    fun runDelayStream(
        request: ConcordActionMapper.RpcRequest,
        timeoutSeconds: Long,
        onComplete: (JsonArray) -> Unit,
    ) {
        val state = acquireSession()
        if (state == null) {
            onComplete(JsonArray())
            return
        }
        val streamState = DelayStreamState(reqId = request.id, onComplete = onComplete)
        val subRef = AtomicReference<Long?>(null)
        streamState.timeout = scheduler.schedule(
            { finishDelayStream(state, subRef.get(), streamState, timedOut = true) },
            timeoutSeconds,
            TimeUnit.SECONDS,
        )
        sendOnSession(
            state = state,
            request = request,
            onRawResponse = { raw ->
                val result = parseObject(raw)?.getAsJsonObject("result")
                val sub = result?.get("sub")?.takeIf { it.isJsonPrimitive }?.asLong
                if (sub == null || state.closed.get() || streamState.completed.get()) {
                    finishDelayStream(state, sub, streamState, timedOut = false)
                    return@sendOnSession
                }
                var sawDone = false
                val registered = synchronized(streamState) {
                    if (state.closed.get() || streamState.completed.get()) {
                        false
                    } else {
                        subRef.set(sub)
                        state.delayStreams[sub] = streamState
                        true
                    }
                }
                if (!registered) {
                    finishDelayStream(state, sub, streamState, timedOut = false)
                    return@sendOnSession
                }
                result.get("snapshot")?.takeIf { it.isJsonArray }?.asJsonArray?.forEach { el ->
                    if (isDoneMarker(el)) {
                        sawDone = true
                    } else {
                        el.takeIf { it.isJsonObject }?.asJsonObject?.let { item ->
                            streamState.items.add(normalizeDelayItem(item))
                        }
                    }
                }
                if (sawDone) {
                    finishDelayStream(state, sub, streamState, timedOut = false)
                }
            },
            closeOnFailure = true,
            timeoutSeconds = timeoutSeconds,
        )
    }

    private fun finishDelayStream(
        state: SessionState,
        sub: Long?,
        streamState: DelayStreamState,
        timedOut: Boolean,
    ) {
        val won = synchronized(streamState) {
            streamState.completed.compareAndSet(false, true)
        }
        if (!won) return
        streamState.timeout?.cancel(false)
        if (sub != null) {
            state.delayStreams.remove(sub, streamState)
        }
        if (timedOut) {
            state.pendingRaw.remove(streamState.reqId)?.timeout?.cancel(false)
            sendCancel(state, streamState.reqId)
        }
        runCatching { streamState.onComplete(JsonArray().apply { streamState.items.forEach(::add) }) }
    }

    fun onCoreInitialized() {
        wantTraffic.set(true)
        wantDns.set(true)
        val state = acquireSession() ?: return
        restoreSubscriptions(state)
    }

    fun getDnsQueriesJson(): String = dnsBuffer.toJsonArrayString()

    fun clearDnsQueries() {
        dnsBuffer.clear()
    }

    fun subscribeConnections() {
        wantConnections.set(true)
        val state = acquireSession() ?: return
        subscribeConnectionsOn(state)
    }

    fun unsubscribeConnections() {
        wantConnections.set(false)
        val state = activeSession ?: return
        val reqId = synchronized(state) {
            state.connectionsSubId = null
            state.activeConnections.clear()
            lastConnectionsJson = EMPTY_CONNECTIONS
            state.connectionsReqId.also { state.connectionsReqId = null }
        }
        sendCancel(state, reqId)
    }

    fun subscribeLogs() {
        wantLogs.set(true)
        refreshLogSubscription()
    }

    fun unsubscribeLogs() {
        wantLogs.set(false)
        refreshLogSubscription()
    }

    fun refreshLogSubscription() {
        if (needsLogStream()) {
            val state = acquireSession() ?: return
            subscribeLogsOn(state)
        } else {
            val state = activeSession ?: return
            val reqId = synchronized(state) {
                if (needsLogStream()) return@synchronized null
                state.logSubId = null
                state.logReqId.also { state.logReqId = null }
            }
            sendCancel(state, reqId)
        }
    }

    private fun needsLogStream(): Boolean = wantLogs.get() || wantBackgroundLogs()

    fun shutdownSession() {
        wantTraffic.set(false)
        wantConnections.set(false)
        wantLogs.set(false)
        wantDns.set(false)
        lastInitParams = null
        val state = synchronized(sessionLock) {
            activeSession.also { activeSession = null }
        }
        clearDnsQueries()
        lastTrafficJson = EMPTY_TRAFFIC
        lastTotalTrafficJson = EMPTY_TRAFFIC
        lastConnectionsJson = EMPTY_CONNECTIONS
        if (state != null) {
            closeSession(state)
        }
    }

    private fun acquireSession(): SessionState? {
        activeSession?.takeIf { !it.closed.get() }?.let { return it }
        return if (ensureSession() != 0L) activeSession else null
    }

    private fun openAndHandshake(): SessionState? {
        val stateRef = AtomicReference<SessionState?>(null)
        val opened = transport.openCallback(object : SessionCallback {
            override fun onMessage(bytes: ByteArray): Boolean {
                val state = stateRef.get() ?: return true
                if (state.closed.get()) return true
                runCatching {
                    dispatchMessage(state, String(bytes, StandardCharsets.UTF_8))
                }.onFailure { err ->
                    Logger.e("ConcordAdapter", "dispatchMessage failed: ${err.javaClass.simpleName}")
                }
                return true
            }
        })
        if (opened == 0L) {
            lastSessionError = "concord_open_callback failed"
            Logger.e("ConcordAdapter", lastSessionError!!)
            return null
        }
        val state = SessionState(opened)
        stateRef.set(state)

        val helloErr = sendHandshakeRequest(state, buildHelloRequest())
        if (helloErr != null) {
            lastSessionError = "core.hello failed: $helloErr"
            Logger.e("ConcordAdapter", lastSessionError!!)
            closeSession(state)
            return null
        }
        Logger.i("ConcordAdapter", "core.hello accepted on session $opened")

        val initParams = lastInitParams
        if (initParams != null) {
            val reinitReq = ConcordActionMapper.buildRpc(nextId("reinit"), "initClash", "core.init", initParams)
            val initErr = sendHandshakeRequest(state, reinitReq)
            if (initErr != null) {
                lastSessionError = "reinit core.init failed: $initErr"
                Logger.e("ConcordAdapter", lastSessionError!!)
                closeSession(state)
                return null
            }
        }
        return state
    }

    private fun buildHelloRequest(): ConcordActionMapper.RpcRequest {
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
                    addProperty("version", clientVersion)
                },
            )
        }
        return ConcordActionMapper.buildRpc(nextId("hello"), "hello", "core.hello", helloParams)
    }

    private fun sendHandshakeRequest(state: SessionState, request: ConcordActionMapper.RpcRequest): String? {
        val latch = CountDownLatch(1)
        val rawRef = AtomicReference<String?>(null)
        sendOnSession(
            state = state,
            request = request,
            onRawResponse = { raw ->
                rawRef.set(raw)
                latch.countDown()
            },
            closeOnFailure = false,
            timeoutSeconds = minOf(syncTimeoutSeconds, HANDSHAKE_TIMEOUT_SECONDS),
        )
        if (!latch.await(minOf(syncTimeoutSeconds, HANDSHAKE_TIMEOUT_SECONDS), TimeUnit.SECONDS)) {
            state.pendingRaw.remove(request.id)?.timeout?.cancel(false)
            return "timed out"
        }
        val raw = rawRef.get() ?: return "empty response"
        return ConcordActionMapper.extractRpcError(raw)
    }

    private fun sendOnSession(
        state: SessionState,
        request: ConcordActionMapper.RpcRequest,
        onRawResponse: (String) -> Unit,
        closeOnFailure: Boolean,
        timeoutSeconds: Long = syncTimeoutSeconds + PENDING_GRACE_SECONDS,
    ) {
        if (state.closed.get()) {
            onRawResponse(rpcErrorJson(request.id, "concord session closed"))
            return
        }
        val key = request.id
        if (key.isEmpty()) {
            if (transport.send(state.id, request.jsonRpc.toByteArray(StandardCharsets.UTF_8)) == 0) {
                if (closeOnFailure) closeSession(state)
                onRawResponse(rpcErrorJson(key, "concord_send failed"))
            } else {
                onRawResponse("""{"jsonrpc":"2.0","id":"","result":{}}""")
            }
            return
        }
        val timeoutTask = scheduler.schedule(
            {
                state.pendingRaw.remove(key)?.callback?.invoke(rpcErrorJson(key, "concord request timed out"))
            },
            timeoutSeconds,
            TimeUnit.SECONDS,
        )
        val call = PendingCall(onRawResponse, timeoutTask)
        state.pendingRaw[key] = call
        if (state.closed.get()) {
            val removed = state.pendingRaw.remove(key)
            if (removed === call) {
                removed.timeout?.cancel(false)
                removed.callback(rpcErrorJson(key, "concord session closed"))
            }
            return
        }
        if (transport.send(state.id, request.jsonRpc.toByteArray(StandardCharsets.UTF_8)) == 0) {
            val removed = state.pendingRaw.remove(key)
            if (removed === call) {
                removed.timeout?.cancel(false)
                removed.callback(rpcErrorJson(key, "concord_send failed"))
            }
            if (closeOnFailure) {
                closeSession(state)
            }
        }
    }

    private fun closeSession(state: SessionState) {
        if (!state.closed.compareAndSet(false, true)) return
        synchronized(sessionLock) {
            if (activeSession === state) {
                activeSession = null
            }
        }
        scheduler.execute { runCatching { transport.close(state.id) } }
        for (id in state.pendingRaw.keys.toList()) {
            val call = state.pendingRaw.remove(id) ?: continue
            call.timeout?.cancel(false)
            runCatching { call.callback(rpcErrorJson(id, "concord session closed")) }
        }
        for (sub in state.delayStreams.keys.toList()) {
            val stream = state.delayStreams.remove(sub) ?: continue
            finishDelayStream(state, sub, stream, timedOut = false)
        }
    }

    private fun restoreSubscriptions(state: SessionState) {
        if (wantTraffic.get()) subscribeTrafficOn(state)
        if (wantConnections.get()) subscribeConnectionsOn(state)
        if (needsLogStream()) subscribeLogsOn(state)
        if (wantDns.get()) subscribeDnsOn(state)
    }

    private fun subscribeTrafficOn(state: SessionState) {
        synchronized(state) {
            if (state.trafficReqId != null || !wantTraffic.get() || state.closed.get()) return
            val req = ConcordActionMapper.buildRpc(
                id = nextId("traffic-watch"),
                actionMethod = "trafficWatch",
                rpcMethod = "traffic.watch",
                params = ConcordActionMapper.buildTrafficWatchParams(),
            )
            state.trafficReqId = req.id
            sendOnSession(
                state = state,
                request = req,
                onRawResponse = { raw ->
                    synchronized(state) {
                        if (state.closed.get() || state.trafficReqId != req.id) return@synchronized
                        val result = parseObject(raw)?.getAsJsonObject("result") ?: run {
                            Logger.w(
                                "ConcordAdapter",
                                "traffic.watch failed: ${ConcordActionMapper.extractRpcError(raw)}",
                            )
                            state.trafficReqId = null
                            return@synchronized
                        }
                        if (!wantTraffic.get()) {
                            sendCancel(state, req.id)
                            state.trafficReqId = null
                            return@synchronized
                        }
                        result.get("sub")?.takeIf { it.isJsonPrimitive }?.asLong?.let { state.trafficSubId = it }
                        result.getAsJsonObject("snapshot")?.let(::updateTrafficCache)
                    }
                },
                closeOnFailure = true,
            )
        }
    }

    private fun subscribeConnectionsOn(state: SessionState) {
        synchronized(state) {
            if (state.connectionsReqId != null || !wantConnections.get() || state.closed.get()) return
            val req = ConcordActionMapper.buildRpc(
                id = nextId("conn-watch"),
                actionMethod = "connectionWatch",
                rpcMethod = "connection.watch",
                params = JsonObject().apply { addProperty("counters", true) },
            )
            state.connectionsReqId = req.id
            sendOnSession(
                state = state,
                request = req,
                onRawResponse = { raw ->
                    synchronized(state) {
                        if (state.closed.get() || state.connectionsReqId != req.id) return@synchronized
                        val result = parseObject(raw)?.getAsJsonObject("result") ?: run {
                            Logger.w(
                                "ConcordAdapter",
                                "connection.watch failed: ${ConcordActionMapper.extractRpcError(raw)}",
                            )
                            state.connectionsReqId = null
                            return@synchronized
                        }
                        if (!wantConnections.get()) {
                            sendCancel(state, req.id)
                            state.connectionsReqId = null
                            return@synchronized
                        }
                        result.get("sub")?.takeIf { it.isJsonPrimitive }?.asLong?.let { state.connectionsSubId = it }
                        result.getAsJsonObject("snapshot")?.let { snap -> applyConnectionsSnapshot(state, snap) }
                    }
                },
                closeOnFailure = true,
            )
        }
    }

    private fun applyConnectionsSnapshot(state: SessionState, snap: JsonObject) {
        state.activeConnections.clear()
        snap.getAsJsonArray("connections")?.forEach { el ->
            el.takeIf { it.isJsonObject }?.asJsonObject?.let { conn ->
                val id = conn.get("id")?.takeIf { it.isJsonPrimitive }?.asString ?: return@forEach
                state.activeConnections[id] = toTrackerInfo(conn)
            }
        }
        publishConnectionsSnapshot(state)
    }

    private fun subscribeLogsOn(state: SessionState) {
        synchronized(state) {
            if (state.logReqId != null || !needsLogStream() || state.closed.get()) return
            val req = ConcordActionMapper.buildRpc(
                id = nextId("log-watch"),
                actionMethod = "logWatch",
                rpcMethod = "log.watch",
                params = JsonObject().apply {
                    addProperty("level", "debug")
                    addProperty("ignoreLogLevel", true)
                },
            )
            state.logReqId = req.id
            sendOnSession(
                state = state,
                request = req,
                onRawResponse = { raw ->
                    synchronized(state) {
                        if (state.closed.get() || state.logReqId != req.id) return@synchronized
                        val result = parseObject(raw)?.getAsJsonObject("result") ?: run {
                            Logger.w(
                                "ConcordAdapter",
                                "log.watch failed: ${ConcordActionMapper.extractRpcError(raw)}",
                            )
                            state.logReqId = null
                            return@synchronized
                        }
                        if (!needsLogStream()) {
                            sendCancel(state, req.id)
                            state.logReqId = null
                            return@synchronized
                        }
                        result.get("sub")?.takeIf { it.isJsonPrimitive }?.asLong?.let { sub ->
                            state.logSubId = sub
                            Logger.i("ConcordAdapter", "log.watch subscribed sub=$sub")
                        }
                    }
                },
                closeOnFailure = true,
            )
        }
    }

    private fun subscribeDnsOn(state: SessionState) {
        synchronized(state) {
            if (state.dnsReqId != null || !wantDns.get() || state.closed.get()) return
            val req = ConcordActionMapper.buildRpc(
                id = nextId("dns-watch"),
                actionMethod = "dnsWatch",
                rpcMethod = "dns.watch",
                params = JsonObject(),
            )
            state.dnsReqId = req.id
            sendOnSession(
                state = state,
                request = req,
                onRawResponse = { raw ->
                    synchronized(state) {
                        if (state.closed.get() || state.dnsReqId != req.id) return@synchronized
                        val result = parseObject(raw)?.getAsJsonObject("result") ?: run {
                            Logger.w(
                                "ConcordAdapter",
                                "dns.watch failed: ${ConcordActionMapper.extractRpcError(raw)}",
                            )
                            state.dnsReqId = null
                            return@synchronized
                        }
                        if (!wantDns.get()) {
                            sendCancel(state, req.id)
                            state.dnsReqId = null
                            return@synchronized
                        }
                        result.get("sub")?.takeIf { it.isJsonPrimitive }?.asLong?.let { sub ->
                            state.dnsSubId = sub
                            Logger.i("ConcordAdapter", "dns.watch subscribed sub=$sub")
                        }
                    }
                },
                closeOnFailure = true,
            )
        }
    }

    private fun dispatchMessage(state: SessionState, raw: String) {
        if (state.closed.get()) return
        val parsed = parseObject(raw) ?: return
        val id = parsed.get("id")?.takeIf { it.isJsonPrimitive }?.asString
        if (id != null) {
            val call = state.pendingRaw.remove(id)
            if (call != null) {
                call.timeout?.cancel(false)
                call.callback(raw)
            }
            return
        }
        if (parsed.get("method")?.takeIf { it.isJsonPrimitive }?.asString == "\$/event") {
            dispatchStreamEvent(state, parsed.getAsJsonObject("params") ?: return)
        }
    }

    private fun dispatchStreamEvent(state: SessionState, params: JsonObject) {
        if (state !== activeSession || state.closed.get()) return
        val sub = params.get("sub")?.takeIf { it.isJsonPrimitive }?.asLong ?: return
        val resync = params.get("resync")?.takeIf { it.isJsonPrimitive }?.asBoolean == true
        if (resync) {
            handleResync(state, sub)
            return
        }
        val data = params.get("data")?.takeIf { it.isJsonArray }?.asJsonArray
        when {
            sub == state.trafficSubId -> {
                try {
                    data?.lastOrNull()?.takeIf { it.isJsonObject }?.asJsonObject?.let(::updateTrafficCache)
                } finally {
                    replenishCredit(state, sub)
                }
            }
            sub == state.connectionsSubId -> {
                try {
                    applyConnectionsBatch(state, data)
                } finally {
                    replenishCredit(state, sub)
                }
            }
            sub == state.logSubId -> {
                try {
                    dispatchLogBatch(data)
                } finally {
                    replenishCredit(state, sub)
                }
            }
            sub == state.dnsSubId -> {
                try {
                    recordDnsBatch(state, data)
                } finally {
                    replenishCredit(state, sub)
                }
            }
            state.delayStreams.containsKey(sub) -> dispatchDelayBatch(state, sub, data)
            else -> {
                // An event may arrive before `onRawResponse` records its `sub` id (or during resync).
                // Return credit so the server window cannot drain to zero and stall the stream.
                replenishCredit(state, sub)
            }
        }
    }

    private fun applyConnectionsBatch(state: SessionState, data: JsonArray?) {
        var changed = false
        data?.forEach { el ->
            el.takeIf { it.isJsonObject }?.asJsonObject?.let { delta ->
                applyConnectionDelta(state, delta)
                changed = true
            }
        }
        if (changed) publishConnectionsSnapshot(state)
    }

    private fun dispatchDelayBatch(state: SessionState, sub: Long, data: JsonArray?) {
        val stream = state.delayStreams[sub] ?: return
        var sawDone = false
        try {
            data?.forEach { el ->
                if (isDoneMarker(el)) {
                    sawDone = true
                } else {
                    el.takeIf { it.isJsonObject }?.asJsonObject?.let { item ->
                        stream.items.add(normalizeDelayItem(item))
                    }
                }
            }
        } finally {
            if (sawDone) finishDelayStream(state, sub, stream, timedOut = false) else replenishCredit(state, sub)
        }
    }

    private fun dispatchLogBatch(data: JsonArray?) {
        data?.forEach { el ->
            el.takeIf { it.isJsonObject }?.asJsonObject?.let { entry ->
                val dartLog = toDartLog(entry)
                val level = dartLog.get("LogLevel")?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()
                val payload = dartLog.get("Payload")?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()
                if (wantBackgroundLogs()) {
                    onBackgroundLog(level, payload)
                }
                if (wantLogs.get()) {
                    onCoreEvent("log", dartLog)
                }
            }
        }
    }

    private fun recordDnsBatch(state: SessionState, data: JsonArray?) {
        if (data == null || data.size() == 0) return
        val mappedItems = buildList {
            data.forEach { el ->
                el.takeIf { it.isJsonObject }?.asJsonObject?.let { entry ->
                    add(toDartDnsQuery(entry))
                }
            }
        }
        dnsBuffer.appendIf(mappedItems) {
            state === activeSession && !state.closed.get() && wantDns.get()
        }
    }

    private fun handleResync(state: SessionState, sub: Long) {
        synchronized(state) {
            when (sub) {
                state.trafficSubId -> {
                    state.trafficSubId = null
                    state.trafficReqId = null
                    subscribeTrafficOn(state)
                }
                state.connectionsSubId -> {
                    state.connectionsSubId = null
                    state.connectionsReqId = null
                    state.activeConnections.clear()
                    subscribeConnectionsOn(state)
                }
                state.logSubId -> {
                    state.logSubId = null
                    state.logReqId = null
                    subscribeLogsOn(state)
                }
                state.dnsSubId -> {
                    state.dnsSubId = null
                    state.dnsReqId = null
                    subscribeDnsOn(state)
                }
            }
        }
    }

    private fun applyConnectionDelta(state: SessionState, delta: JsonObject) {
        // Per Concord's ConnectionDelta schema: apply opened first, then counters, then closed.
        delta.getAsJsonArray("opened")?.forEach { el ->
            el.takeIf { it.isJsonObject }?.asJsonObject?.let { conn ->
                val id = conn.get("id")?.takeIf { it.isJsonPrimitive }?.asString ?: return@forEach
                state.activeConnections[id] = toTrackerInfo(conn)
            }
        }
        delta.getAsJsonArray("counters")?.forEach { el ->
            el.takeIf { it.isJsonObject }?.asJsonObject?.let { counter ->
                val id = counter.get("id")?.takeIf { it.isJsonPrimitive }?.asString ?: return@forEach
                val existing = state.activeConnections[id] ?: return@forEach
                counter.get("upload")?.takeIf { it.isJsonPrimitive }?.asLong?.let { existing.addProperty("upload", it) }
                counter.get("download")?.takeIf { it.isJsonPrimitive }?.asLong?.let {
                    existing.addProperty("download", it)
                }
            }
        }
        delta.getAsJsonArray("closed")?.forEach { el ->
            val id = el.takeIf { it.isJsonPrimitive }?.asString ?: return@forEach
            state.activeConnections.remove(id)
        }
    }

    private fun publishConnectionsSnapshot(state: SessionState) {
        if (state !== activeSession || !wantConnections.get()) return
        val list = JsonArray().apply { state.activeConnections.values.forEach(::add) }
        val wrapper = JsonObject().apply { add("connections", list) }
        lastConnectionsJson = wrapper.toString()
        onCoreEvent("connections", wrapper)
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

    private fun replenishCredit(state: SessionState, sub: Long) {
        sendNotification(
            state,
            "\$/credit",
            JsonObject().apply {
                addProperty("sub", sub)
                addProperty("n", 1)
            },
        )
    }

    private fun sendCancel(state: SessionState, reqId: String?) {
        if (reqId.isNullOrEmpty()) return
        sendNotification(state, "\$/cancel", JsonObject().apply { addProperty("id", reqId) })
    }

    private fun sendNotification(state: SessionState, method: String, params: JsonObject) {
        if (state.closed.get() || !transport.isLoaded()) return
        val msg = JsonObject().apply {
            addProperty("jsonrpc", "2.0")
            addProperty("method", method)
            add("params", params)
        }.toString()
        if (transport.send(state.id, msg.toByteArray(StandardCharsets.UTF_8)) == 0) {
            closeSession(state)
        }
    }

    companion object {
        private const val EMPTY_TRAFFIC = """{"up":0,"down":0}"""
        private const val EMPTY_CONNECTIONS = """{"connections":[]}"""
        private const val HANDSHAKE_TIMEOUT_SECONDS = 2L
        private const val PENDING_GRACE_SECONDS = 5L

        private fun isDoneMarker(el: JsonElement): Boolean = ConcordEventMapper.isDoneMarker(el)
        private fun normalizeDelayItem(raw: JsonObject): JsonObject = ConcordEventMapper.normalizeDelayItem(raw)
        private fun toDartDnsQuery(entry: JsonObject): JsonObject = ConcordEventMapper.toDartDnsQuery(entry)
        private fun toDartLog(entry: JsonObject): JsonObject = ConcordEventMapper.toDartLog(entry)
        private fun toTrackerInfo(conn: JsonObject): JsonObject = ConcordEventMapper.toTrackerInfo(conn)
        private fun rpcErrorJson(id: String, message: String): String = ConcordEventMapper.rpcErrorJson(id, message)
        private fun parseObject(json: String): JsonObject? = ConcordEventMapper.parseObject(json)
    }
}
