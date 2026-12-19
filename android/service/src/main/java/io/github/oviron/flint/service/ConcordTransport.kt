package io.github.oviron.flint.service

import io.github.oviron.libconcord.Concord
import io.github.oviron.libconcord.PlatformHost
import io.github.oviron.libconcord.SessionCallback

/**
 * Seam over `io.github.oviron.libconcord.Concord` so [ConcordAdapter] session
 * lifecycle, `core.hello`, generations, stream credit and error recovery are
 * unit-tested directly on the JVM without loading native `.so` libraries.
 */
interface ConcordTransport {
    val expectedBridgeAbi: Int
    fun load(dir: String)
    fun isLoaded(): Boolean
    fun loadFailureReason(): String
    fun setPlatformHost(host: PlatformHost?): Int
    fun openCallback(callback: SessionCallback): Long
    fun send(session: Long, payload: ByteArray): Int
    fun close(session: Long)
    fun adoptFd(fd: Int): Long
}

internal object JniConcordTransport : ConcordTransport {
    override val expectedBridgeAbi: Int
        get() = Concord.EXPECTED_BRIDGE_ABI

    override fun load(dir: String) {
        Concord.load(dir)
    }

    override fun isLoaded(): Boolean = Concord.isLoaded()

    override fun loadFailureReason(): String {
        val error = runCatching { Concord.assertReady() }.exceptionOrNull() ?: return "unknown"
        val cause = error.cause ?: error
        return cause.message ?: cause.javaClass.simpleName
    }

    override fun setPlatformHost(host: PlatformHost?): Int = Concord.setPlatformHost(host)

    override fun openCallback(callback: SessionCallback): Long = Concord.openCallback(callback)

    override fun send(session: Long, payload: ByteArray): Int = Concord.send(session, payload)

    override fun close(session: Long) {
        Concord.close(session)
    }

    override fun adoptFd(fd: Int): Long = Concord.adoptFd(fd)
}
