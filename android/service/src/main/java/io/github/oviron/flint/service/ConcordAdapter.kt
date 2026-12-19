package io.github.oviron.flint.service

import com.google.gson.JsonObject
import com.google.gson.JsonParser
import io.github.oviron.flint.common.ActiveLibs
import io.github.oviron.libconcord.Concord
import io.github.oviron.libconcord.PlatformHost
import io.github.oviron.libconcord.SessionCallback
import java.nio.charset.StandardCharsets
import java.util.concurrent.ConcurrentHashMap

/**
 * [CoreAdapter] implementation backed by `io.github.oviron.libconcord.Concord`
 * and its JSON-RPC 2.0 session ABI (`concord_open_callback`, `concord_send`,
 * `concord_close`, `concord_adopt_fd`).
 */
object ConcordAdapter : CoreAdapter {
    override val label: String = ActiveLibs.CONCORD
    override val coreSoName: String = "libconcord.so"
    override val requiredSo: List<String> = ActiveLibs.CONCORD_SO
    override val expectedBridgeAbi: Int
        get() = Concord.EXPECTED_BRIDGE_ABI

    @Volatile
    private var sessionId: Long = 0L

    @Volatile
    private var eventListener: ((String?) -> Unit)? = null

    private val pending = ConcurrentHashMap<String, (String?) -> Unit>()
    private val pendingMeta = ConcurrentHashMap<String, ConcordActionMapper.RpcRequest>()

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
        val request = ConcordActionMapper.toJsonRpc(data)
        if (request == null) {
            // Keep unsupported actions non-fatal so UI calls without a Concord
            // RPC target do not crash :remote.
            callback(ConcordActionMapper.actionOk("", ""))
            return
        }
        val session = ensureSession()
        if (session == 0L) {
            callback(
                ConcordActionMapper.actionError(
                    request.id,
                    request.actionMethod,
                    "failed to open concord session",
                ),
            )
            return
        }
        if (request.id.isNotEmpty()) {
            pending[request.id] = callback
            pendingMeta[request.id] = request
        }
        val bytes = request.jsonRpc.toByteArray(StandardCharsets.UTF_8)
        if (Concord.send(session, bytes) == 0) {
            pending.remove(request.id)
            pendingMeta.remove(request.id)
            callback(
                ConcordActionMapper.actionError(
                    request.id,
                    request.actionMethod,
                    "concord_send failed",
                ),
            )
        } else if (request.id.isEmpty()) {
            callback(ConcordActionMapper.actionOk("", request.actionMethod))
        }
    }

    override fun quickSetup(
        initParamsString: String,
        setupParamsString: String,
        callback: (String?) -> Unit,
    ) {
        val initAction = JsonObject().apply {
            addProperty("id", "quick-init")
            addProperty("method", "initClash")
            addProperty("data", initParamsString)
        }.toString()
        invokeAction(initAction) {
            val setupAction = JsonObject().apply {
                addProperty("id", "quick-setup")
                addProperty("method", "setupConfig")
                addProperty("data", setupParamsString)
            }.toString()
            invokeAction(setupAction, callback)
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
        Concord.setPlatformHost(object : PlatformHost {
            override fun protect(fd: Int): Boolean {
                bridge.protect(fd)
                return true
            }

            override fun resolveUid(protocol: Int, source: String, target: String): Int {
                val resolved = bridge.resolverProcess(protocol, source, target, -1)
                return resolved.substringBefore('\n').toIntOrNull() ?: -1
            }

            override fun resolvePackage(uid: Int): String = ""
        })
        val handle = Concord.adoptFd(fd)
        if (handle == 0L) return "concord_adopt_fd failed"
        val session = ensureSession()
        if (session == 0L) return "failed to open concord session"
        val params = JsonObject().apply {
            add("tun", JsonObject().apply {
                addProperty("kind", "inherited")
                addProperty("handle", handle)
            })
            addProperty("device", device)
            addProperty("stack", stack)
            addProperty("address", address)
            addProperty("dns", dns)
            addProperty("mtu", mtu)
        }
        val rpc = JsonObject().apply {
            addProperty("jsonrpc", "2.0")
            addProperty("id", "tun-start")
            addProperty("method", "tun.start")
            add("params", params)
        }.toString()
        return if (Concord.send(session, rpc.toByteArray(StandardCharsets.UTF_8)) == 0) {
            "concord_send(tun.start) failed"
        } else {
            null
        }
    }

    override fun stopTun() {
        val session = sessionId
        if (!Concord.isLoaded() || session == 0L) return
        val rpc = JsonObject().apply {
            addProperty("jsonrpc", "2.0")
            addProperty("id", "tun-stop")
            addProperty("method", "tun.stop")
            add("params", JsonObject())
        }.toString()
        Concord.send(session, rpc.toByteArray(StandardCharsets.UTF_8))
    }

    override fun setEventListener(listener: ((String?) -> Unit)?) {
        eventListener = listener
    }

    override fun updateDns(dns: String) {
        val session = sessionId
        if (!Concord.isLoaded() || session == 0L) return
        val rpc = JsonObject().apply {
            addProperty("jsonrpc", "2.0")
            addProperty("id", "dns-update")
            addProperty("method", "network.update")
            add("params", JsonObject().apply { addProperty("dns", dns) })
        }.toString()
        Concord.send(session, rpc.toByteArray(StandardCharsets.UTF_8))
    }

    override fun forceGc() {
        val session = sessionId
        if (!Concord.isLoaded() || session == 0L) return
        val rpc = JsonObject().apply {
            addProperty("jsonrpc", "2.0")
            addProperty("id", "gc")
            addProperty("method", "core.releaseMemory")
            add("params", JsonObject())
        }.toString()
        Concord.send(session, rpc.toByteArray(StandardCharsets.UTF_8))
    }

    override fun getTraffic(): String? = null

    @Synchronized
    private fun ensureSession(): Long {
        if (sessionId != 0L) return sessionId
        sessionId = Concord.openCallback(object : SessionCallback {
            override fun onMessage(bytes: ByteArray): Boolean {
                val text = String(bytes, StandardCharsets.UTF_8)
                dispatchMessage(text)
                return true
            }
        })
        return sessionId
    }

    private fun dispatchMessage(raw: String) {
        val parsed = runCatching { JsonParser.parseString(raw) }
            .getOrNull()
            ?.takeIf { it.isJsonObject }
            ?.asJsonObject
        val id = parsed?.get("id")?.takeIf { it.isJsonPrimitive }?.asString
        if (id != null) {
            val cb = pending.remove(id)
            val meta = pendingMeta.remove(id)
            if (cb != null && meta != null) {
                cb(ConcordActionMapper.fromJsonRpcResponse(meta, raw))
                return
            }
        }
        eventListener?.invoke(raw)
    }
}
