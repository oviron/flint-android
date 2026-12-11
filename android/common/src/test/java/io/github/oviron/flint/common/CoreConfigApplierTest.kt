package io.github.oviron.flint.common

import kotlinx.coroutines.TimeoutCancellationException
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.currentTime
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.withTimeout
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import kotlin.coroutines.EmptyCoroutineContext

// The one way the UI process has the core apply config.yaml: a start without the
// app (quickSetup) and a network rule's hot switch (setupConfig) both go through it.
class CoreConfigApplierTest {
    private val recorded = mutableListOf<Set<Int>>()
    private var yaml = "mixed-port: 7890\nallow-lan: false\n"
    private var owned = emptySet<Int>()
    private var free = true
    private var probes = 0

    private val ports = object : CorePorts {
        override fun owned() = owned

        override fun record(ports: Set<Int>) {
            recorded += ports
        }

        override suspend fun free(port: Int, lan: Boolean, bindAddress: String, tries: Int): Boolean {
            probes++
            return free
        }
    }

    private fun applier(read: () -> String = { yaml }) =
        CoreConfigApplier(read, ports, log = {}, io = EmptyCoroutineContext)

    // A core that answers [reply] at once, or never when null; quickSetup's reply shape.
    private fun ask(
        reply: String?,
        delivery: Delivery = Delivery.SENT,
        late: ((String) -> Unit) -> Unit = {},
    ) = CoreAsk(
        name = "test",
        send = { onReply ->
            late(onReply)
            reply?.let(onReply)
            delivery
        },
        refusal = ::quickSetupRefusal,
    )

    @Test
    fun `a yes keeps the port the config opens as ours`() = runTest {
        val applier = applier()
        val claim = applier.claim()
        assertEquals(PortClaim(CorePortAt(7890, false, "*"), free = true), claim)

        assertEquals(CoreAnswer.Took, applier.apply(ask(""), claim))
        assertEquals(listOf(setOf(7890)), recorded)
    }

    @Test
    fun `a yes on a port another program holds leaves nothing ours`() = runTest {
        free = false
        val applier = applier()
        val claim = applier.claim()
        assertFalse(claim.free)

        assertEquals(CoreAnswer.Took, applier.apply(ask(""), claim))
        assertEquals(listOf(emptySet<Int>()), recorded)
    }

    @Test
    fun `a refusal says why and leaves the claim as it is`() = runTest {
        // The core runs the config it ran, on the port it held.
        owned = setOf(7890)
        yaml = "mixed-port: 7891\n"
        val applier = applier()
        val answer = applier.apply(ask("proxy group missing"), applier.claim())

        assertEquals(CoreAnswer.Refused("proxy group missing"), answer)
        assertTrue(recorded.isEmpty())
    }

    @Test
    fun `no answer in five minutes leaves the claim as it is`() = runTest {
        val applier = applier()
        val answer = applier.apply(ask(null), applier.claim())

        assertEquals(CoreAnswer.None, answer)
        assertEquals(CoreConfigApplier.REPLY_TIMEOUT_MS, currentTime)
        assertTrue(recorded.isEmpty())
    }

    @Test
    fun `an answer after it was given up on changes no claim and runs nothing`() = runTest {
        var reply: ((String) -> Unit)? = null
        val applier = applier()
        val answer = applier.apply(ask(null, late = { reply = it }), applier.claim())
        assertEquals(CoreAnswer.None, answer)

        reply!!("")
        advanceUntilIdle()
        assertTrue(recorded.isEmpty())
    }

    @Test
    fun `an ask that never reached the core is not sent, and changes no claim`() = runTest {
        val applier = applier()
        val answer = applier.apply(ask(null, Delivery.NOT_SENT), applier.claim())

        assertEquals(CoreAnswer.NotSent, answer)
        assertEquals(0L, currentTime)
        assertTrue(recorded.isEmpty())
    }

    @Test
    fun `an ask that may have reached the core is no answer at once`() = runTest {
        val applier = applier()

        val answer = applier.apply(ask(null, Delivery.UNKNOWN), applier.claim())

        assertEquals(CoreAnswer.None, answer)
        assertEquals(0L, currentTime)
    }

    @Test
    fun `a call that timed out on its way to the core may have reached it`() = runTest {
        val timeout = runCatching { withTimeout(1) { kotlinx.coroutines.delay(10) } }
        assertTrue(timeout.exceptionOrNull() is TimeoutCancellationException)
        assertEquals(Delivery.SENT, deliveryOf(Result.success(Unit), entered = true))
        // No binder took it.
        assertEquals(Delivery.NOT_SENT, deliveryOf(timeout, entered = false))
        assertEquals(Delivery.NOT_SENT, deliveryOf(Result.failure<Unit>(IllegalStateException("unbound")), entered = false))
        // The binder call itself failed: :remote did not take it.
        assertEquals(Delivery.NOT_SENT, deliveryOf(Result.failure<Unit>(IllegalStateException("dead")), entered = true))
        // Timed out while the call was under way.
        assertEquals(Delivery.UNKNOWN, deliveryOf(timeout, entered = true))
    }

    @Test
    fun `the port is tried unless ours, and a config without one tries none`() = runTest {
        val applier = applier()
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
        val applier = applier()
        val setupConfig = { reply: String ->
            CoreAsk("nr-1", { onReply -> onReply(reply); Delivery.SENT }, ::setupConfigRefusal)
        }
        assertEquals(CoreAnswer.Took, applier.apply(setupConfig("""{"code":0,"data":""}"""), null))
        val refused = """{"code":0,"data":"bad"}"""
        assertEquals(CoreAnswer.Refused(refused), applier.apply(setupConfig(refused), null))
        // No claim given: the port is left to the caller.
        assertTrue(recorded.isEmpty())
    }

    @Test
    fun `a generation the core is past is no refusal and leaves the claim as it is`() = runTest {
        val applier = applier()

        val answer = applier.apply(ask("stale generation 3 ≤ 7"), applier.claim())

        // The core read nothing and changed nothing: its port is still ours.
        assertEquals(CoreAnswer.Behind(7), answer)
        assertTrue(recorded.isEmpty())
    }

    @Test
    fun `the turn hears the claim the config leaves if it runs before the core gets it`() = runTest {
        val applier = applier()
        val heard = mutableListOf<Set<Int>?>()
        var sentAfter = -1
        val turn = Asking { heard += it }
        val noted = CoreAsk("test", { onReply -> sentAfter = heard.size; onReply(""); Delivery.SENT }, ::quickSetupRefusal)

        applier.apply(noted, applier.claim(), turn)
        free = false
        applier.apply(ask(null, Delivery.UNKNOWN), applier.claim(), turn)
        // Without a claim the caller tells the turn itself.
        applier.apply(ask(""), null, turn)

        assertEquals(1, sentAfter)
        assertEquals(listOf(setOf(7890), emptySet<Int>()), heard)
    }
}
