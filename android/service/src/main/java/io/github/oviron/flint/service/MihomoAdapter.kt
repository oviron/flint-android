package io.github.oviron.flint.service

import io.github.oviron.flint.common.ActiveLibs
import io.github.oviron.libmihomo.Clash
import io.github.oviron.libmihomo.InvokeInterface
import io.github.oviron.libmihomo.TunInterface

/**
 * Thin [CoreAdapter] wrapper over `io.github.oviron.libmihomo.Clash`.
 * Preserves existing `libmihomo` behavior verbatim.
 */
object MihomoAdapter : CoreAdapter {
    override val label: String = ActiveLibs.MIHOMO
    override val coreSoName: String = "libclash.so"
    override val requiredSo: List<String> = ActiveLibs.MIHOMO_SO
    override val expectedBridgeAbi: Int
        get() = Clash.EXPECTED_BRIDGE_ABI

    override fun load(dir: String) {
        Clash.load(dir)
    }

    override fun isLoaded(): Boolean = Clash.isLoaded()

    override fun loadFailureReason(): String {
        val error = runCatching { Clash.assertReady() }.exceptionOrNull() ?: return "unknown"
        val cause = error.cause ?: error
        return cause.message ?: cause.javaClass.simpleName
    }

    override fun invokeAction(data: String, callback: (String?) -> Unit) {
        Clash.invokeAction(data, callback)
    }

    override fun quickSetup(
        initParamsString: String,
        setupParamsString: String,
        callback: (String?) -> Unit,
    ) {
        Clash.quickSetup(initParamsString, setupParamsString, callback)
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
        val tunBridge = object : TunInterface {
            override fun protect(fd: Int) {
                bridge.protect(fd)
            }
            override fun resolverProcess(
                protocol: Int,
                source: String,
                target: String,
                uid: Int,
            ): String = bridge.resolverProcess(protocol, source, target, uid)
        }
        return Clash.startTUN(
            fd = fd,
            cb = tunBridge,
            device = device,
            stack = stack,
            address = address,
            dns = dns,
            mtu = mtu,
        )
    }

    override fun stopTun() {
        Clash.stopTun()
    }

    override fun setEventListener(listener: ((String?) -> Unit)?) {
        if (listener == null) {
            Clash.setEventListener(null as InvokeInterface?)
        } else {
            Clash.setEventListener { event -> listener(event) }
        }
    }

    override fun updateDns(dns: String) {
        Clash.updateDNS(dns)
    }

    override fun forceGc() {
        Clash.forceGC()
    }

    override fun getTraffic(): String? = Clash.getTraffic()
}
