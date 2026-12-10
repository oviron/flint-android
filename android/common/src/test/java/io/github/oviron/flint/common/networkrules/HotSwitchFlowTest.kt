package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.CoreAsk
import io.github.oviron.flint.common.CoreConfigApplier
import io.github.oviron.flint.common.CorePorts
import io.github.oviron.flint.common.Delivery
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.common.setupConfigRefusal
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import java.io.File
import java.nio.file.Files
import kotlin.coroutines.EmptyCoroutineContext

// A network rule's switch of the running core to another profile, without the
// app: each candidate in place of config.yaml while the core decides.
class HotSwitchFlowTest {
    private val dir: File = Files.createTempDirectory("hot").toFile()
    private val lock = Mutex()

    // The core runs A as accepted; the applied profile is the snapshot's.
    private val config = PendingConfig(dir).apply { writeAccepted(snapshot(A)) }
    private val picks = mapOf(A to mapOf("proxy" to "a"), B to mapOf("proxy" to "b"), C to mapOf("proxy" to "c"))
    private val ports = mutableListOf<Set<Int>>()

    // What each ask the core gets is answered with, in order; null never answers.
    private val script = ArrayDeque<Pair<Delivery, String?>>()
    private val asked = mutableListOf<Pair<String, Map<String, String>>>()
    private var lateReply: ((String) -> Unit)? = null

    private val yes = """{"code":0,"data":""}"""

    private val host = object : HotSwitchHost {
        override fun appliedProfileId() = config.appliedProfileId()

        override fun saveAppliedProfileId(id: Long?) {
            config.saveAppliedProfileId(id)
        }

        // The accepted snapshot's picks, as the app reads them.
        override fun picksOf(profileId: Long?) =
            picks[profileId].takeIf { PendingConfig.profileOf(config.readAccepted()) == profileId }.orEmpty()

        override fun setupConfig(id: String, picks: Map<String, String>) = CoreAsk(id, { onReply ->
            asked += id to picks
            val (delivery, reply) = script.removeFirstOrNull() ?: (Delivery.SENT to yes)
            if (reply == null) lateReply = onReply else onReply(reply)
            delivery
        }, ::setupConfigRefusal)

        override fun log(text: String) = Unit
    }

    private var ids = 0L

    private fun TestScope.hotSwitch() = HotSwitch(
        CoreConfigApplier(
            scope = this,
            readConfig = { config.file.readText() },
            ports = object : CorePorts {
                override fun owned() = emptySet<Int>()

                override fun record(ports: Set<Int>) {
                    this@HotSwitchFlowTest.ports += ports
                }

                override suspend fun free(port: Int, lan: Boolean, bindAddress: String, tries: Int) = true
            },
            log = {},
            lock = lock,
            io = EmptyCoroutineContext,
        ),
        config,
        host,
    ) { ++ids }

    private fun file(name: String, port: Int) = File(dir, name).apply { writeText("mixed-port: $port\n# $name\n") }

    @After
    fun cleanUp() {
        dir.deleteRecursively()
    }

    @Test
    fun `a first try that never reached the core goes on to the scripts before their refresh`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        val baked = file("b", 7891)
        val previous = file("b.previous", 7891)
        script += Delivery.NOT_SENT to null

        val result = lock.withLock { hotSwitch().switch(B, listOf(baked, previous), mapOf("proxy" to "b"), snapshot(B)) }

        assertEquals(previous, result.switchedTo)
        assertEquals(B, config.appliedProfileId())
        assertEquals(previous.readText(), config.file.readText())
        // A start without the app runs B's config with B's settings.
        assertEquals(snapshot(B), config.readAccepted())
    }

    @Test
    fun `an outcome the core may have seen stops the switch`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.UNKNOWN to null

        val result = lock.withLock {
            hotSwitch().switch(B, listOf(file("b", 7891), file("b.previous", 7891)), mapOf("proxy" to "b"), snapshot(B))
        }

        assertEquals(true, result.unanswered)
        assertEquals(1, asked.size)
        assertNull(config.appliedProfileId())
        // A's config is back in place, and with it A's settings.
        assertEquals(snapshot(A), config.readAccepted())
    }

    @Test
    fun `a late yes puts back what ran, with its picks, its port and its profile`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null

        val result = lock.withLock { hotSwitch().switch(B, listOf(file("b", 7891)), mapOf("proxy" to "b"), snapshot(B)) }
        assertEquals(true, result.unanswered)
        assertNull(config.appliedProfileId())

        lateReply!!(yes)
        advanceUntilIdle()

        assertEquals("nr-$B-reconcile" to mapOf("proxy" to "a"), asked.last())
        assertEquals(setOf(7890), ports.last())
        assertEquals(A, config.appliedProfileId())
    }

    @Test
    fun `a late yes after a newer profile ran puts that one back`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null
        lock.withLock { hotSwitch().switch(B, listOf(file("b", 7891)), mapOf("proxy" to "b"), snapshot(B)) }

        // Meanwhile C was switched to, and the core took it.
        lock.withLock { hotSwitch().switch(C, listOf(file("c", 7892)), mapOf("proxy" to "c"), snapshot(C)) }
        assertEquals(C, config.appliedProfileId())

        lateReply!!(yes)
        advanceUntilIdle()

        assertEquals("nr-$B-reconcile" to mapOf("proxy" to "c"), asked.last())
        assertEquals(setOf(7892), ports.last())
        assertEquals(C, config.appliedProfileId())
    }

    private companion object {
        const val A = 6L
        const val B = 9L
        const val C = 11L

        fun snapshot(profileId: Long) = """{"profileId":$profileId}"""
    }
}
