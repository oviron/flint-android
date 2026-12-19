package io.github.oviron.flint.service

import io.github.oviron.flint.service.models.getSpeedTrafficText
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Test
import java.io.File
import java.util.Locale

class CoreAdapterTest {
    private class FakeCoreAdapter(
        override val label: String = "fake",
        override val coreSoName: String = "libfake.so",
        override val requiredSo: List<String> = listOf("libfake.so"),
        override val expectedBridgeAbi: Int = 99,
        private val trafficJson: String? = """{"up":1024,"down":2048}""",
    ) : CoreAdapter {
        var lastDns: String? = null
        var loaded: Boolean = false
        var stopped: Boolean = false

        override fun load(dir: String) {
            loaded = true
        }

        override fun isLoaded(): Boolean = loaded
        override fun loadFailureReason(): String = "fake-error"
        override fun invokeAction(data: String, callback: (String?) -> Unit) = callback("""{"ok":true}""")
        override fun quickSetup(initParamsString: String, setupParamsString: String, callback: (String?) -> Unit) =
            callback("")

        override fun startTun(
            fd: Int,
            bridge: CoreTunBridge,
            device: String,
            stack: String,
            address: String,
            dns: String,
            mtu: Int,
        ): String? = null

        override fun stopTun() {
            stopped = true
        }

        override fun setEventListener(listener: ((String?) -> Unit)?) = Unit
        override fun updateDns(dns: String) {
            lastDns = dns
        }

        override fun forceGc() = Unit
        override fun getTraffic(): String? = trafficJson
    }

    @After
    fun tearDown() {
        CoreRegistry.resetForTest()
    }

    @Test
    fun `registry defaults to ConcordAdapter and resolves both cores by label`() {
        assertSame(ConcordAdapter, CoreRegistry.current)
        assertSame(MihomoAdapter, CoreRegistry.forLabel("mihomo"))
        assertSame(ConcordAdapter, CoreRegistry.forLabel("concord"))

        val fake = FakeCoreAdapter()
        CoreRegistry.use(fake)
        assertSame(fake, CoreRegistry.current)
    }

    @Test
    fun `getSpeedTrafficText formats traffic from CoreAdapter`() {
        val fake = FakeCoreAdapter(trafficJson = """{"up":1024,"down":2048}""")
        val text = fake.getSpeedTrafficText(Locale.US)
        assertEquals(true, text.isNotEmpty())
    }

    @Test
    fun `mappedCoreDirs matches configured coreSoName only`() {
        val maps = File.createTempFile("maps", ".txt")
        try {
            maps.writeText(
                """
                7f00000000-7f00001000 r-xp 00000000 fd:01 123 /data/app/lib/arm64/libclash.so
                7f00002000-7f00003000 r-xp 00000000 fd:01 124 /data/user/0/app/files/libs/concord-v1/libconcord.so (deleted)
                7f00004000-7f00005000 r-xp 00000000 fd:01 125 /system/lib64/libc.so
                """.trimIndent(),
            )
            assertEquals(listOf("/data/app/lib/arm64"), LoadedCore.mappedCoreDirs("libclash.so", maps))
            assertEquals(
                listOf("/data/user/0/app/files/libs/concord-v1"),
                LoadedCore.mappedCoreDirs("libconcord.so", maps),
            )
        } finally {
            maps.delete()
        }
    }
}
