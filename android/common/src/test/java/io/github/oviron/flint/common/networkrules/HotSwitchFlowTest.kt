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
    private var applied: Long? = A
    private val config = PendingConfig(dir) { applied = it }
    private val picks = mutableMapOf(A to mapOf("proxy" to "a"), C to mapOf("proxy" to "c"))
    private val ports = mutableListOf<Set<Int>>()

    // What each ask the core gets is answered with, in order; null never answers.
    private val script = ArrayDeque<Pair<Delivery, String?>>()
    private val asked = mutableListOf<Pair<String, Map<String, String>>>()
    private var lateReply: ((String) -> Unit)? = null

    private val yes = """{"code":0,"data":""}"""

    private val host = object : HotSwitchHost {
        override fun appliedProfileId() = applied

        override fun saveAppliedProfileId(id: Long?) {
            applied = id
        }

        override fun picksOf(profileId: Long?) = picks[profileId].orEmpty()

        override fun setupConfig(id: String, picks: Map<String, String>) = CoreAsk(id, { onReply ->
            asked += id to picks
            val (delivery, reply) = script.removeFirstOrNull() ?: (Delivery.SENT to yes)
            if (reply == null) lateReply = onReply else onReply(reply)
            delivery
        }, ::setupConfigRefusal)

        override fun ranWith(profileId: Long, picks: Map<String, String>) {
            this@HotSwitchFlowTest.picks[profileId] = picks
        }

        override fun log(text: String) = Unit

        override var putBack: PutBack? = null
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

        val result = lock.withLock { hotSwitch().switch(B, listOf(baked, previous), mapOf("proxy" to "b")) }

        assertEquals(previous, result.switchedTo)
        assertEquals(B, applied)
        assertEquals(previous.readText(), config.file.readText())
    }

    @Test
    fun `an outcome the core may have seen stops the switch`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.UNKNOWN to null

        val result = lock.withLock {
            hotSwitch().switch(B, listOf(file("b", 7891), file("b.previous", 7891)), mapOf("proxy" to "b"))
        }

        assertEquals(true, result.unanswered)
        assertEquals(1, asked.size)
        assertNull(applied)
    }

    @Test
    fun `a late yes puts back what ran, with its picks, its port and its profile`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null

        val result = lock.withLock { hotSwitch().switch(B, listOf(file("b", 7891)), mapOf("proxy" to "b")) }
        assertEquals(true, result.unanswered)
        assertNull(applied)

        lateReply!!(yes)
        advanceUntilIdle()

        assertEquals("nr-$B-reconcile" to mapOf("proxy" to "a"), asked.last())
        assertEquals(setOf(7890), ports.last())
        assertEquals(A, applied)
    }

    @Test
    fun `a late yes after a newer profile ran puts that one back`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null
        lock.withLock { hotSwitch().switch(B, listOf(file("b", 7891)), mapOf("proxy" to "b")) }

        // Meanwhile C was switched to, and the core took it.
        lock.withLock { hotSwitch().switch(C, listOf(file("c", 7892)), mapOf("proxy" to "c")) }
        assertEquals(C, applied)

        lateReply!!(yes)
        advanceUntilIdle()

        assertEquals("nr-$B-reconcile" to mapOf("proxy" to "c"), asked.last())
        assertEquals(setOf(7892), ports.last())
        assertEquals(C, applied)
    }

    @Test
    fun `a late yes after two switches went unanswered puts back the profile config yaml holds`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null
        lock.withLock { hotSwitch().switch(B, listOf(file("b", 7891)), mapOf("proxy" to "b")) }
        script += Delivery.SENT to null
        lock.withLock { hotSwitch().switch(C, listOf(file("c", 7892)), mapOf("proxy" to "c")) }
        assertNull(applied)

        // C's yes comes late; B never answers.
        lateReply!!(yes)
        advanceUntilIdle()

        assertEquals("nr-$C-reconcile" to mapOf("proxy" to "a"), asked.last())
        assertEquals(setOf(7890), ports.last())
        assertEquals(A, applied)
    }

    @Test
    fun `a late yes after config yaml was replaced does not take it for the profile put back`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null
        lock.withLock { hotSwitch().switch(B, listOf(file("b", 7891)), mapOf("proxy" to "b")) }
        // The app applied another config, and its answer did not come either.
        config.file.writeText("mixed-port: 7893\n# D\n")

        lateReply!!(yes)
        advanceUntilIdle()

        assertEquals("nr-$B-reconcile" to emptyMap<String, String>(), asked.last())
        assertNull(applied)
    }

    @Test
    fun `config yaml written since a switch went unanswered is no longer known as its profile`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null
        lock.withLock { hotSwitch().switch(B, listOf(file("b", 7891)), mapOf("proxy" to "b")) }
        // The app applied another config and its answer did not come either.
        config.file.writeText("mixed-port: 7893\n# D\n")
        script += Delivery.SENT to null
        lock.withLock { hotSwitch().switch(C, listOf(file("c", 7892)), mapOf("proxy" to "c")) }

        lateReply!!(yes)
        advanceUntilIdle()

        assertEquals("nr-$C-reconcile" to emptyMap<String, String>(), asked.last())
        assertNull(applied)
    }

    private companion object {
        const val A = 6L
        const val B = 9L
        const val C = 11L
    }
}
