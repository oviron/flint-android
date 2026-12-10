package io.github.oviron.flint.common

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.currentTime
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

// The one way the UI process has the core apply config.yaml: a start without the
// app (quickSetup) and a network rule's hot switch (setupConfig) both go through it.
class CoreConfigApplierTest {
    private val lock = Mutex()
    private val recorded = mutableListOf<Set<Int>>()
    private var yaml = "mixed-port: 7890\nallow-lan: false\n"
    private var owned = emptySet<Int>()
    private var free = true
    private var probes = 0

    private fun applier(scope: CoroutineScope) = CoreConfigApplier(
        scope = scope,
        readConfig = { yaml },
        ownedPorts = { owned },
        recordPorts = { recorded += it },
        portFree = { _, _, _, _ -> probes++; free },
        log = {},
        lock = lock,
    )

    // A core that answers [reply] at once, or never when null; quickSetup's reply shape.
    private fun ask(reply: String?, sent: Boolean = true, late: ((String) -> Unit) -> Unit = {}) = CoreAsk(
        name = "test",
        send = { onReply ->
            late(onReply)
            reply?.let(onReply)
            if (sent) Result.success(Unit) else Result.failure(IllegalStateException("no binder"))
        },
        refusal = ::quickSetupRefusal,
    )

    @Test
    fun `a yes keeps the port the config opens as ours`() = runTest {
        val applier = applier(this)
        val claim = applier.claim()
        assertEquals(PortClaim(CorePortAt(7890, false, "*"), free = true), claim)

        assertEquals(CoreAnswer.Took, applier.apply(ask(""), claim) { error("no repair") })
        assertEquals(listOf(setOf(7890)), recorded)
    }

    @Test
    fun `a yes on a port another program holds leaves nothing ours`() = runTest {
        free = false
        val applier = applier(this)
        val claim = applier.claim()
        assertFalse(claim.free)

        assertEquals(CoreAnswer.Took, applier.apply(ask(""), claim) { error("no repair") })
        assertEquals(listOf(emptySet<Int>()), recorded)
    }

    @Test
    fun `a refusal says why and leaves no port ours`() = runTest {
        val applier = applier(this)
        val answer = applier.apply(ask("proxy group missing"), applier.claim()) { error("no repair") }

        assertEquals(CoreAnswer.Refused("proxy group missing"), answer)
        assertEquals(listOf(emptySet<Int>()), recorded)
    }

    @Test
    fun `no answer in five minutes leaves the claim as it is`() = runTest {
        val applier = applier(this)
        val answer = applier.apply(ask(null), applier.claim()) { error("no repair") }

        assertEquals(CoreAnswer.None, answer)
        assertEquals(CoreConfigApplier.REPLY_TIMEOUT_MS, currentTime)
        assertTrue(recorded.isEmpty())
    }

    @Test
    fun `a yes after it was given up on is repaired under the lock`() = runTest {
        var reply: ((String) -> Unit)? = null
        var repairedUnderLock: Boolean? = null
        val applier = applier(this)

        val answer = applier.apply(ask(null, late = { reply = it }), applier.claim()) {
            repairedUnderLock = lock.isLocked
        }
        assertEquals(CoreAnswer.None, answer)
        assertNull(repairedUnderLock)

        reply!!("")
        advanceUntilIdle()
        assertEquals(true, repairedUnderLock)
        // The repair says what runs; the late answer changes no claim by itself.
        assertTrue(recorded.isEmpty())
    }

    @Test
    fun `a no after it was given up on needs no repair`() = runTest {
        var reply: ((String) -> Unit)? = null
        val applier = applier(this)
        applier.apply(ask(null, late = { reply = it }), applier.claim()) { error("no repair") }

        reply!!("refused late")
        advanceUntilIdle()
    }

    @Test
    fun `an ask that does not go through is no answer at once, and a yes that still comes is repaired`() = runTest {
        var reply: ((String) -> Unit)? = null
        var repaired = false
        val applier = applier(this)

        val answer = applier.apply(ask(null, sent = false, late = { reply = it }), applier.claim()) { repaired = true }
        assertEquals(CoreAnswer.None, answer)
        assertEquals(0L, currentTime)

        reply!!("")
        advanceUntilIdle()
        assertTrue(repaired)
    }

    @Test
    fun `the port is tried unless ours, and a config without one tries none`() = runTest {
        val applier = applier(this)
        owned = setOf(7890)
        free = false
        assertTrue(applier.claim().free)
        assertEquals(0, probes)

        yaml = "proxies: []\n"
        assertEquals(PortClaim(CorePortAt(0, false, "*"), free = true), applier.claim())
        assertEquals(0, probes)
        // A start without the app falls back to its port setting.
        assertEquals(PortClaim(CorePortAt(7891, false, "*"), free = false), applier.claim(fallbackPort = 7891))
        assertEquals(1, probes)
    }

    @Test
    fun `setupConfig's reply shape reads the same way`() = runTest {
        val applier = applier(this)
        val setupConfig = { reply: String ->
            CoreAsk("nr-1", { onReply -> onReply(reply); Result.success(Unit) }, ::setupConfigRefusal)
        }
        assertEquals(CoreAnswer.Took, applier.apply(setupConfig("""{"code":0,"data":""}"""), null) {})
        val refused = """{"code":0,"data":"bad"}"""
        assertEquals(CoreAnswer.Refused(refused), applier.apply(setupConfig(refused), null) {})
        // No claim given: the port is left to the caller.
        assertTrue(recorded.isEmpty())
    }
}
