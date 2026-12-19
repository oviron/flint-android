package io.github.oviron.flint.service

/**
 * Callback interface handed to [CoreAdapter.startTun] for platform socket
 * protection and connection-owner lookup.
 */
interface CoreTunBridge {
    fun protect(fd: Int): Boolean
    fun resolverProcess(
        protocol: Int,
        source: String,
        target: String,
        uid: Int,
    ): String
}

/**
 * Uniform seam between Flint's Android `:service` layer and a native proxy core
 * (`libmihomo`, `libconcord`, ...). Only one implementation is loaded per
 * `:remote` process lifetime.
 */
@Suppress("LongParameterList", "TooManyFunctions")
interface CoreAdapter {
    val label: String
    val coreSoName: String
    val requiredSo: List<String>
    val expectedBridgeAbi: Int

    fun load(dir: String)
    fun isLoaded(): Boolean
    fun loadFailureReason(): String
    fun invokeAction(data: String, callback: (String?) -> Unit)
    fun quickSetup(
        initParamsString: String,
        setupParamsString: String,
        callback: (String?) -> Unit,
    )
    fun startTun(
        fd: Int,
        bridge: CoreTunBridge,
        device: String,
        stack: String,
        address: String,
        dns: String,
        mtu: Int,
    ): String?
    fun stopTun()
    fun setEventListener(listener: ((String?) -> Unit)?)
    fun updateDns(dns: String)
    fun forceGc()
    fun getTraffic(): String?
}

val ConcordAdapter: CoreAdapter = ConcordCoreAdapter(JniConcordTransport)

/**
 * Holds the single [CoreAdapter] selected for this process. This canary branch
 * defaults to [ConcordAdapter] with automatic fallback to [MihomoAdapter] if
 * `libconcord.so` fails to load.
 */
object CoreRegistry {
    @Volatile
    private var active: CoreAdapter = ConcordAdapter

    val current: CoreAdapter
        get() = active

    fun use(adapter: CoreAdapter) {
        active = adapter
    }

    fun forLabel(label: String): CoreAdapter = when (label) {
        io.github.oviron.flint.common.ActiveLibs.CONCORD -> ConcordAdapter
        io.github.oviron.flint.common.ActiveLibs.MIHOMO -> MihomoAdapter
        else -> throw IllegalArgumentException("Unknown core label: $label")
    }

    fun resetForTest() {
        active = ConcordAdapter
    }
}
