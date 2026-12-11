package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.ConfigCoordinator
import io.github.oviron.flint.common.ConfigOutcome
import io.github.oviron.flint.common.CoreAsk
import io.github.oviron.flint.common.CoreConfigApplier
import io.github.oviron.flint.common.CorePorts
import io.github.oviron.flint.common.Delivery
import io.github.oviron.flint.common.FakeCore
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.common.setupConfigRefusal
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.nio.file.Files
import kotlin.coroutines.EmptyCoroutineContext

// A network rule's switch of the running core to another profile, without the
// app: each candidate in place of config.yaml while the core decides, in one
// turn of the coordinator.
class HotSwitchFlowTest {
    private val dir: File = Files.createTempDirectory("hot").toFile()

    // The core runs A as accepted; the applied profile is the snapshot's.
    private val config = PendingConfig(dir).apply { writeAccepted(snapshot(A)) }
    private val ports = mutableListOf<Set<Int>>()

    // What each ask the core gets is answered with, in order; null never answers.
    private val script = ArrayDeque<Pair<Delivery, String?>>()
    private val asked = mutableListOf<Pair<String, Map<String, String>>>()
    private val generations = mutableListOf<Long>()

    // The generation the core runs, as its fence answers; null: no answer.
    private var running: Long? = 0L
    private var lateReply: ((String) -> Unit)? = null

    private val yes = """{"code":0,"data":""}"""

    private fun setupConfig(id: String, picks: Map<String, String>, generation: Long) = CoreAsk(id, { onReply ->
        generations += generation
        asked += id to picks
        val (delivery, reply) = script.removeFirstOrNull() ?: (Delivery.SENT to yes)
        if (reply == null) lateReply = onReply else onReply(reply)
        delivery
    }, ::setupConfigRefusal)

    private val applier = CoreConfigApplier(
        readConfig = { config.file.readText() },
        ports = object : CorePorts {
            override fun owned() = emptySet<Int>()

            override fun record(ports: Set<Int>) {
                this@HotSwitchFlowTest.ports += ports
            }

            override suspend fun free(port: Int, lan: Boolean, bindAddress: String, tries: Int) = true
        },
        log = {},
        io = EmptyCoroutineContext,
    )

    private var coordinator: ConfigCoordinator? = null

    private suspend fun TestScope.switch(profileId: Long, vararg candidates: File): HotSwitchResult<File> {
        val turns = coordinator ?: ConfigCoordinator(config, backgroundScope) { running }.also { coordinator = it }
        return turns.turn {
            HotSwitch(applier, this, ::setupConfig) {}
                .switch(profileId, candidates.toList(), mapOf("proxy" to "p$profileId"), snapshot(profileId))
        }
    }

    private fun file(name: String, port: Int) = File(dir, name).apply { writeText("mixed-port: $port\n# $name\n") }

    @After
    fun cleanUp() {
        dir.deleteRecursively()
    }

    @Test
    fun `the baked profile is taken when the core accepts it`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        val baked = file("b", 7891)

        val result = switch(B, baked, file("b.previous", 7891))

        assertEquals(baked, result.switchedTo)
        assertEquals(1, asked.size)
        assertEquals(B, config.appliedProfileId())
        assertEquals(baked.readText(), config.file.readText())
        assertEquals(setOf(7891), ports.last())
    }

    @Test
    fun `a refused baked profile gives way to its build on the scripts before their refresh`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        val previous = file("b.previous", 7891)
        script += Delivery.SENT to """{"code":0,"data":"bad script"}"""

        val result = switch(B, file("b", 7891), previous)

        assertEquals(previous, result.switchedTo)
        assertEquals(2, asked.size)
        assertEquals(previous.readText(), config.file.readText())
    }

    @Test
    fun `a first try that never reached the core goes on to the scripts before their refresh`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        val previous = file("b.previous", 7891)
        script += Delivery.NOT_SENT to null

        val result = switch(B, file("b", 7891), previous)

        assertEquals(previous, result.switchedTo)
        assertEquals(B, config.appliedProfileId())
        assertEquals(previous.readText(), config.file.readText())
        // A start without the app runs B's config with B's settings.
        assertEquals(snapshot(B), config.readAccepted())
    }

    @Test
    fun `when nothing is taken the file holds what runs`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to """{"code":0,"data":"no"}"""
        script += Delivery.SENT to """{"code":0,"data":"no"}"""

        val result = switch(B, file("b", 7891), file("b.previous", 7891))

        assertNull(result.switchedTo)
        assertEquals("mixed-port: 7890\n# A\n", config.file.readText())
        assertEquals(A, config.appliedProfileId())
    }

    @Test
    fun `an outcome the core may have seen stops the switch`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.UNKNOWN to null

        val result = switch(B, file("b", 7891), file("b.previous", 7891))

        assertEquals(true, result.unanswered)
        assertEquals(1, asked.size)
        assertNull(config.appliedProfileId())
        // A's config is back in place, and with it A's settings.
        assertEquals(snapshot(A), config.readAccepted())
    }

    @Test
    fun `a late yes changes nothing and asks nothing more`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null

        val result = switch(B, file("b", 7891))
        assertEquals(true, result.unanswered)
        val op = config.unknownOp()

        lateReply!!(yes)
        advanceUntilIdle()

        // No repair re-applies anything: what runs stays in doubt, named by
        // the switch that went unanswered, until the next turn asks the core.
        assertEquals(1, asked.size)
        assertEquals(op, config.unknownOp())
        assertNull(config.appliedProfileId())
    }

    @Test
    fun `a switch in doubt that the core did take is kept, settled by the fence`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null
        val b = file("b", 7891)
        switch(B, b)
        // The core took it after all: its fence says it runs that generation.
        running = generations.last()

        val c = file("c", 7892)
        script += Delivery.SENT to """{"code":0,"data":"no"}"""
        switch(C, c)

        assertEquals(B, config.appliedProfileId())
        assertEquals(b.readText(), config.file.readText())
    }

    @Test
    fun `with the core silent to the fence too, the next switch asks nothing`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null
        switch(B, file("b", 7891))
        running = null

        val result = switch(C, file("c", 7892))

        assertEquals(true, result.unanswered)
        assertEquals(1, asked.size)
    }

    @Test
    fun `the next switch the core takes makes what runs known again`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        script += Delivery.SENT to null
        switch(B, file("b", 7891))
        assertNull(config.appliedProfileId())

        val c = file("c", 7892)
        assertEquals(c, switch(C, c).switchedTo)

        assertNull(config.unknownOp())
        assertEquals(C, config.appliedProfileId())
        // Each ask carried a newer generation.
        assertEquals(generations.sorted().distinct(), generations)
    }

    @Test
    fun `a candidate that cannot be put in place gives way to the next`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        val previous = file("b.previous", 7891)

        val result = switch(B, File(dir, "missing"), previous)

        assertEquals(previous, result.switchedTo)
        assertEquals(1, asked.size)
    }

    @Test
    fun `a switch the core is past already goes again past it, not on to the next candidate`() = runTest {
        config.file.writeText("mixed-port: 7890\n# A\n")
        val baked = file("b", 7891)
        script += Delivery.SENT to """{"code":0,"data":"stale generation 1 ≤ 40"}"""

        val result = switch(B, baked, file("b.previous", 7891))

        assertEquals(baked, result.switchedTo)
        assertEquals(2, asked.size)
        assertEquals(41L, generations.last())
        assertEquals(B, config.appliedProfileId())
        // The refusal changed nothing in the core: no claim was dropped.
        assertEquals(listOf(setOf(7891)), ports)
    }

    @Test
    fun `a switch that lands late cannot undo the app's apply that came after it`() = runTest {
        val core = FakeCore()
        coordinator = ConfigCoordinator(config, backgroundScope) { core.fence(it) }
        config.file.writeText("mixed-port: 7890\n# A\n")
        val b = file("b", 7891)
        script += Delivery.SENT to null
        assertEquals(true, switch(B, b).unanswered)
        val lost = generations.last()

        // The app applies C; its turn first fences the switch out.
        val app = coordinator!!.turn {
            tryCandidate(snapshot(C), { it.writeText("app") }) { core.answer(it, "app") }
        }
        assertTrue(app is ConfigOutcome.Accepted)

        // The switch reaches the core only now: refused, and its yes is never heard.
        assertFalse(core.apply(lost, b.readText()))
        lateReply!!(yes)
        advanceUntilIdle()

        assertEquals("app", core.content)
        assertEquals("app", config.file.readText())
        assertEquals(C, config.appliedProfileId())
    }

    private companion object {
        const val A = 6L
        const val B = 9L
        const val C = 11L

        fun snapshot(profileId: Long) = """{"profileId":$profileId}"""
    }
}
