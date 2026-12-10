package io.github.oviron.flint.common

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.TimeoutCancellationException
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.currentTime
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.withTimeout
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.nio.file.Files
import kotlin.coroutines.EmptyCoroutineContext

// The one way the UI process has the core apply config.yaml: a start without the
// app (quickSetup) and a network rule's hot switch (setupConfig) both go through it.
class CoreConfigApplierTest {
    private val lock = Mutex()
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

    private fun applier(scope: CoroutineScope, read: () -> String = { yaml }) =
        CoreConfigApplier(scope, read, ports, log = {}, lock = lock, io = EmptyCoroutineContext)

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
    fun `a late yes runs the config put back, not the candidate it was given`() = runTest {
        val dir = Files.createTempDirectory("apply").toFile()
        val config = PendingConfig(dir)
        config.file.writeText("mixed-port: 7890\n# A\n")
        val candidate = dir.resolve("b.yaml").apply { writeText("mixed-port: 7891\n# B\n") }
        var reply: ((String) -> Unit)? = null
        val ranAgain = mutableListOf<String>()
        val applier = applier(this) { config.file.readText() }

        // The caller's step: candidate in, ask, put back on no answer; the late yes
        // comes while the step still holds the lock.
        lock.withLock {
            config.begin(1, """{"profileId":2}""") { candidate.copyTo(it, overwrite = true) }
            val answer = applier.apply(ask(null, late = { reply = it }), applier.claim()) {
                ranAgain += config.file.readText()
            }
            assertEquals(CoreAnswer.None, answer)
            reply!!("")
            advanceUntilIdle()
            config.rollback(1)
        }
        advanceUntilIdle()

        assertEquals(listOf("mixed-port: 7890\n# A\n"), ranAgain)
        dir.deleteRecursively()
    }

    @Test
    fun `a late yes to a start that gave up finds the start settled and closes what it opened`() = runTest {
        var state = "PENDING"
        val closed = mutableListOf<String>()
        var reply: ((String) -> Unit)? = null
        // The repair runs as soon as the lock is free, on whatever thread frees it.
        val applier = applier(CoroutineScope(Dispatchers.Unconfined))

        val starting = settleUnder(lock, step = {
            val answer = applier.apply(ask(null, late = { reply = it }), applier.claim()) {
                // Only a start that is over leaves the port to close.
                if (state == "STOP") closed += "listeners"
            }
            // The yes comes just as the start gives up.
            reply!!("")
            answer == CoreAnswer.Took
        }) { state = "STOP" }

        assertFalse(starting)
        assertEquals(listOf("listeners"), closed)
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
    fun `an ask that never reached the core is not sent, and changes no claim`() = runTest {
        val applier = applier(this)
        val answer = applier.apply(ask(null, Delivery.NOT_SENT), applier.claim()) { error("no repair") }

        assertEquals(CoreAnswer.NotSent, answer)
        assertEquals(0L, currentTime)
        assertTrue(recorded.isEmpty())
    }

    @Test
    fun `an ask that may have reached the core is no answer at once, and a yes that still comes is repaired`() =
        runTest {
            var reply: ((String) -> Unit)? = null
            var repaired = false
            val applier = applier(this)

            val answer = applier.apply(ask(null, Delivery.UNKNOWN, late = { reply = it }), applier.claim()) {
                repaired = true
            }
            assertEquals(CoreAnswer.None, answer)
            assertEquals(0L, currentTime)

            reply!!("")
            advanceUntilIdle()
            assertTrue(repaired)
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
            CoreAsk("nr-1", { onReply -> onReply(reply); Delivery.SENT }, ::setupConfigRefusal)
        }
        assertEquals(CoreAnswer.Took, applier.apply(setupConfig("""{"code":0,"data":""}"""), null) {})
        val refused = """{"code":0,"data":"bad"}"""
        assertEquals(CoreAnswer.Refused(refused), applier.apply(setupConfig(refused), null) {})
        // No claim given: the port is left to the caller.
        assertTrue(recorded.isEmpty())
    }
}
