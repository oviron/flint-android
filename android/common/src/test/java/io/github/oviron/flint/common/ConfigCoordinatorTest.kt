package io.github.oviron.flint.common

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.async
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlin.coroutines.EmptyCoroutineContext
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File

// The core as libmihomo's generation contract has it: a numbered apply is
// refused at or below the generation it runs, or below the fence; the fence
// only rises and says which generation runs.
class FakeCore {
    var running = 0L
        private set
    private var fence = 0L
    var content: String? = null
        private set

    // Lands the apply numbered [generation] of [config]; false when refused.
    fun apply(generation: Long, config: String): Boolean {
        if (generation <= running || generation < fence) return false
        running = generation
        content = config
        return true
    }

    // The answer to an ask numbered [generation], as CoreConfigApplier reads
    // the core's reply: a refused one names the generation the core is at.
    fun answer(generation: Long, config: String): CoreAnswer =
        if (apply(generation, config)) CoreAnswer.Took else CoreAnswer.Behind(maxOf(running, fence))

    fun fence(generation: Long): Long {
        fence = maxOf(fence, generation)
        return running
    }
}

// The one owner of what the core runs: every transaction is a whole turn with
// one outcome, whoever submits it and whether or not it stays to hear it.
class ConfigCoordinatorTest {
    @get:Rule
    val folder = TemporaryFolder()

    private val dir: File by lazy { folder.newFolder() }

    // The core runs "old", accepted as profile 3.
    private val config by lazy {
        PendingConfig(dir).apply {
            file.writeText("old")
            writeAccepted(snapshot(3))
        }
    }

    private val core = FakeCore()

    // null: the fence goes unanswered too.
    private var fenceAnswers = true
    private val fenced = mutableListOf<Long>()

    // The port claims the coordinator recorded.
    private val recorded = mutableListOf<Set<Int>>()

    private fun snapshot(profileId: Long) = """{"profileId":$profileId}"""

    private fun TestScope.coordinator(scope: CoroutineScope = backgroundScope) = ConfigCoordinator(config, scope, record = { recorded += it }) { generation ->
        fenced += generation
        if (fenceAnswers) core.fence(generation) else null
    }

    private fun files() = dir.list()!!.filterNot { it.endsWith(".tmp") }.sorted()

    // The core takes the file in place as [generation] and answers.
    private fun takes(generation: Long): CoreAnswer =
        if (core.apply(generation, config.file.readText())) CoreAnswer.Took else CoreAnswer.Refused("stale")

    @Test
    fun `every apply is numbered, and a generation is never handed out twice, across restarts too`() = runTest {
        val first = coordinator().turn { tryCandidate(snapshot(7), { it.writeText("a") }) { takes(it) } }
        // A new process: its own coordinator on the same files.
        val second = ConfigCoordinator(PendingConfig(dir), backgroundScope) { core.fence(it) }
            .turn { tryCandidate(snapshot(8), { it.writeText("b") }) { takes(it) } }

        val a = (first as ConfigOutcome.Accepted).generation
        val b = (second as ConfigOutcome.Accepted).generation
        assertTrue(b > a)
        assertEquals(b, core.running)
        assertEquals(b, config.acceptedGeneration())
    }

    @Test
    fun `a late hot update cannot land over a newer full apply`() = runTest {
        val coordinator = coordinator()
        val base = coordinator.turn { generation }
        var late: (() -> Boolean)? = null
        // Hot update A: the core does not answer in time; it is still on its way.
        val a = coordinator.turn {
            changeOnTop(base, snapshot(3), { it.writeText("old+lan") }) { generation ->
                late = { core.apply(generation, "old+lan") }
                CoreAnswer.None
            }
        }
        assertTrue(a is ConfigOutcome.Unknown)

        // Full apply B: the next turn first fences A out, then applies.
        val b = coordinator.turn { tryCandidate(snapshot(9), { it.writeText("b") }) { takes(it) } }
        assertTrue(b is ConfigOutcome.Accepted)

        // A reaches the core now: refused.
        assertFalse(late!!())
        assertEquals("b", core.content)
        assertEquals("b", config.file.readText())
        assertEquals(9L, config.appliedProfileId())
    }

    @Test
    fun `an unanswered apply the core did take is kept once the fence says so`() = runTest {
        val coordinator = coordinator()
        val outcome = coordinator.turn {
            tryCandidate(snapshot(7), { it.writeText("new") }) { generation ->
                core.apply(generation, "new")
                CoreAnswer.None
            }
        }
        val op = (outcome as ConfigOutcome.Unknown).op
        assertNull(config.appliedProfileId())

        coordinator.turn { }

        assertEquals(listOf(op + 1), fenced)
        assertEquals("new", config.file.readText())
        assertEquals(7L, config.appliedProfileId())
        assertEquals(op, config.acceptedGeneration())
        assertEquals(listOf("accepted.json", "config.yaml", "config.yaml.generation"), files())
    }

    @Test
    fun `an unanswered apply the core never took goes back once the fence says so`() = runTest {
        val coordinator = coordinator()
        coordinator.turn { tryCandidate(snapshot(7), { it.writeText("new") }) { CoreAnswer.None } }

        coordinator.turn { }

        assertEquals("old", config.file.readText())
        assertEquals(3L, config.appliedProfileId())
    }

    @Test
    fun `with the fence unanswered too, nothing more is asked and the doubt stays`() = runTest {
        val coordinator = coordinator()
        val unknown = coordinator.turn { tryCandidate(snapshot(7), { it.writeText("new") }) { CoreAnswer.None } }
        fenceAnswers = false

        var asked = false
        val outcome = coordinator.turn {
            tryCandidate(snapshot(8), { it.writeText("other") }) { asked = true; CoreAnswer.Took }
        }

        assertEquals(ConfigOutcome.Unresolved((unknown as ConfigOutcome.Unknown).op), outcome)
        assertFalse(asked)
        assertNull(config.appliedProfileId())
    }

    @Test
    fun `a process that died after the core took a config keeps it, settled by the fence`() = runTest {
        // Journaled and asked; the core took it; the process died before the commit.
        val generation = config.issueGeneration()
        config.begin(generation, snapshot(7)) { it.writeText("new") }
        core.apply(generation, "new")

        coordinator().turn { }

        assertEquals("new", config.file.readText())
        assertEquals(7L, config.appliedProfileId())
    }

    @Test
    fun `a process that died before the core took a config puts it back, settled by the fence`() = runTest {
        val generation = config.issueGeneration()
        config.begin(generation, snapshot(7)) { it.writeText("new") }

        coordinator().turn { }

        assertEquals("old", config.file.readText())
        assertEquals(3L, config.appliedProfileId())
        // And the core can no longer take it.
        assertFalse(core.apply(generation, "new"))
    }

    @Test
    fun `a hot update is journaled before the core is asked`() = runTest {
        val coordinator = coordinator()
        val base = coordinator.turn { generation }
        var journaled: Long? = null
        var inPlace: String? = null

        coordinator.turn {
            changeOnTop(base, snapshot(3), { it.writeText("old+lan") }) { generation ->
                journaled = config.openId()
                inPlace = config.file.readText()
                takes(generation)
            }
        }

        assertEquals(core.running, journaled)
        assertEquals("old+lan", inPlace)
        assertEquals("old+lan", config.file.readText())
        assertEquals(core.running, config.acceptedGeneration())
    }

    @Test
    fun `a turn that fails fails alone`() = runTest {
        val parent = Job()
        val coordinator = coordinator(CoroutineScope(coroutineContext + parent))

        val failed = runCatching { coordinator.turn { throw java.io.IOException("disk full") } }
        val next = coordinator.turn { tryCandidate(snapshot(7), { it.writeText("new") }) { takes(it) } }

        assertTrue(failed.exceptionOrNull() is java.io.IOException)
        assertTrue(next is ConfigOutcome.Accepted)
        assertTrue(parent.isActive)
        parent.cancel()
    }

    @Test
    fun `a transaction whose caller goes away still settles with the core's answer`() = runTest {
        val coordinator = coordinator()
        val reply = CompletableDeferred<CoreAnswer>()
        // The engine that asked detaches while the core decides.
        val caller = launch {
            coordinator.turn { tryCandidate(snapshot(7), { it.writeText("new") }) { reply.await() } }
        }
        runCurrent()
        caller.cancel()
        reply.complete(CoreAnswer.Took)
        // The next turn begins once this one has ended.
        coordinator.turn { }

        // Kept: the core runs it, and nothing put back what it runs.
        assertEquals("new", config.file.readText())
        assertEquals(7L, config.appliedProfileId())
    }

    @Test
    fun `turns of different callers wait for each other and hold nothing between calls`() = runTest {
        val coordinator = coordinator()
        val reply = CompletableDeferred<CoreAnswer>()
        val order = mutableListOf<String>()
        // The app's apply waits for the core; the mirror's prune and the app's
        // next call come meanwhile. Each gets its turn once the one before
        // ends; none needs a call of another to let go.
        val apply = async {
            coordinator.turn {
                tryCandidate(snapshot(7), { it.writeText("new") }) { reply.await() }.also { order += "apply" }
            }
        }
        val prune = async { coordinator.turn { order += "prune" } }
        val read = async { coordinator.turn { acceptedYaml() } }
        runCurrent()
        assertTrue(order.isEmpty())

        reply.complete(CoreAnswer.Took)
        assertTrue(apply.await() is ConfigOutcome.Accepted)
        prune.await()
        assertEquals("new", read.await())
        assertEquals(listOf("apply", "prune"), order)
    }

    @Test
    fun `a refusal or an ask that never reached the core changes nothing`() = runTest {
        val coordinator = coordinator()
        val refused = coordinator.turn {
            tryCandidate(snapshot(7), { it.writeText("new") }) { CoreAnswer.Refused("bad") }
        }
        val notSent = coordinator.turn { tryCandidate(snapshot(7), { it.writeText("new") }) { CoreAnswer.NotSent } }

        assertEquals(ConfigOutcome.Refused("bad"), refused)
        assertEquals(ConfigOutcome.NotSent, notSent)
        assertEquals("old", config.file.readText())
        assertEquals(3L, config.appliedProfileId())
        assertTrue(fenced.isEmpty())
    }

    @Test
    fun `a hot update built on a config replaced since asks nothing`() = runTest {
        val coordinator = coordinator()
        val base = coordinator.turn { generation }
        // A network rule's switch took another profile meanwhile.
        coordinator.turn { tryCandidate(snapshot(9), { it.writeText("switched") }) { takes(it) } }

        var askedCore = false
        val outcome = coordinator.turn {
            changeOnTop(base, snapshot(3), { it.writeText("old+lan") }) { askedCore = true; CoreAnswer.Took }
        }

        assertEquals(ConfigOutcome.Stale(core.running), outcome)
        assertFalse(askedCore)
        assertEquals("switched", config.file.readText())
    }

    @Test
    fun `new settings for a config replaced since are not written`() = runTest {
        val coordinator = coordinator()
        val base = coordinator.turn { generation }
        coordinator.turn { tryCandidate(snapshot(9), { it.writeText("switched") }) { takes(it) } }

        val outcome = coordinator.turn { writeAccepted(base, snapshot(3)) }

        assertTrue(outcome is ConfigOutcome.Stale)
        assertEquals(9L, config.appliedProfileId())
    }

    @Test
    fun `a seed is written only when nothing was accepted`() = runTest {
        coordinator().turn { writeAccepted(null, snapshot(5), onlyIfAbsent = true) }

        assertEquals(3L, config.appliedProfileId())
    }

    // The core runs a generation this side no longer knows of (its counter
    // and snapshot lost while the core ran on): it refuses the ask unread.
    private fun coreAhead() {
        core.apply(40, "lost")
    }

    @Test
    fun `an ask the core is past already goes again numbered past it, never as a refusal`() = runTest {
        coreAhead()
        val asked = mutableListOf<Long>()

        val outcome = coordinator().turn {
            tryCandidate(snapshot(7), { it.writeText("new") }) { generation ->
                asked += generation
                core.answer(generation, config.file.readText())
            }
        }

        assertEquals(ConfigOutcome.Accepted(41), outcome)
        assertEquals(listOf(1L, 41L), asked)
        assertEquals("new", core.content)
        assertEquals("new", config.file.readText())
        assertEquals(7L, config.appliedProfileId())
        assertEquals(listOf("accepted.json", "config.yaml", "config.yaml.generation"), files())
    }

    @Test
    fun `a config applied in place again goes past a generation the core holds too`() = runTest {
        coreAhead()

        val outcome = coordinator().turn { applyInPlace { core.answer(it, config.file.readText()) } }

        assertEquals(ConfigOutcome.Accepted(41), outcome)
        assertEquals("old", core.content)
        assertEquals(41L, config.acceptedGeneration())
    }

    @Test
    fun `a core still past the second ask is asked no more, and nothing changed`() = runTest {
        var asks = 0

        val outcome = coordinator().turn {
            tryCandidate(snapshot(7), { it.writeText("new") }) { asks++; CoreAnswer.Behind(1_000L * asks) }
        }

        assertEquals(ConfigOutcome.NotSent, outcome)
        assertEquals(2, asks)
        assertEquals("old", config.file.readText())
        assertEquals(3L, config.appliedProfileId())
        assertNull(config.unknownOp())
    }

    @Test
    fun `a start in doubt the core did run leaves its port ours once the fence says so`() = runTest {
        val coordinator = coordinator()
        coordinator.turn {
            applyInPlace { generation ->
                sending(setOf(7890))
                core.apply(generation, "old")
                CoreAnswer.None
            }
        }
        assertTrue(recorded.isEmpty())

        coordinator.turn { }

        assertEquals(listOf(setOf(7890)), recorded)
    }

    @Test
    fun `an apply in doubt the core never ran leaves the claim as it is`() = runTest {
        val coordinator = coordinator()
        coordinator.turn { tryCandidate(snapshot(7), { it.writeText("new") }) { sending(setOf(7891)); CoreAnswer.None } }

        coordinator.turn { }

        assertTrue(recorded.isEmpty())
    }

    @Test
    fun `a second start in «Port only» takes the port a late quickSetup opened for ours`() = runTest {
        // The claim as the tile reads it, and the port: busy once our core holds it.
        val owned = mutableSetOf<Int>()
        var busy = false
        val ports = object : CorePorts {
            override fun owned() = owned.toSet()

            override fun record(ports: Set<Int>) {
                owned.clear()
                owned += ports
            }

            override suspend fun free(port: Int, lan: Boolean, bindAddress: String, tries: Int) = !busy
        }
        val applier = CoreConfigApplier({ config.file.readText() }, ports, log = {}, io = EmptyCoroutineContext)
        val coordinator = ConfigCoordinator(config, backgroundScope, record = ports::record) { core.fence(it) }
        config.file.writeText("mixed-port: 7890\n")
        var late: (() -> Unit)? = null

        // The first start: quickSetup answers only after the start gave up on it.
        val first = coordinator.turn {
            applyInPlace { generation ->
                val quick = CoreAsk("quick setup $generation", { onReply ->
                    late = {
                        core.apply(generation, "mixed-port: 7890")
                        busy = true
                        onReply("")
                    }
                    Delivery.SENT
                }, ::quickSetupRefusal)
                applier.apply(quick, applier.claim(), this)
            }
        }
        assertTrue(first is ConfigOutcome.Unknown)
        late!!()

        // The second start: its turn fences the first, which ran.
        val claim = coordinator.turn { applier.claim() }

        assertTrue(claim.free)
        assertEquals(PortStart(7890, ours = true, at = claim.at, verify = true), portStartOf(claim.at, claim.free, vpn = false))
    }

    @Test
    fun `a process that died while the core took a candidate leaves its port ours, settled by the fence`() = runTest {
        val generation = config.issueGeneration()
        config.begin(generation, snapshot(7)) { it.writeText("new") }
        config.asking(generation, setOf(7891))
        core.apply(generation, "new")

        coordinator().turn { }

        assertEquals(7L, config.appliedProfileId())
        assertEquals(listOf(setOf(7891)), recorded)
    }

    @Test
    fun `a «Port only» start after the app's apply that ran late takes its port for ours`() = runTest {
        val owned = mutableSetOf<Int>()
        var busy = false
        val ports = object : CorePorts {
            override fun owned() = owned.toSet()

            override fun record(ports: Set<Int>) {
                owned.clear()
                owned += ports
            }

            override suspend fun free(port: Int, lan: Boolean, bindAddress: String, tries: Int) = !busy
        }
        val applier = CoreConfigApplier({ config.file.readText() }, ports, log = {}, io = EmptyCoroutineContext)
        val coordinator = ConfigCoordinator(config, backgroundScope, record = ports::record) { core.fence(it) }
        var late: (() -> Unit)? = null

        // The app's apply, as ConfigCalls hands it on: the app keeps the claim
        // and says what it would be; the core answers after the turn gave up.
        val first = coordinator.turn {
            tryCandidate(snapshot(7), { it.writeText("mixed-port: 7890\n") }) { generation ->
                sending(setOf(7890))
                val setup = CoreAsk("setupConfig app-$generation", { onReply ->
                    late = {
                        core.apply(generation, "mixed-port: 7890\n")
                        busy = true
                        onReply("""{"code":0,"data":""}""")
                    }
                    Delivery.SENT
                }, ::setupConfigRefusal)
                applier.apply(setup, claim = null)
            }
        }
        assertTrue(first is ConfigOutcome.Unknown)
        late!!()

        val claim = coordinator.turn { applier.claim() }

        assertEquals(7L, config.appliedProfileId())
        assertTrue(claim.free)
        assertEquals(PortStart(7890, ours = true, at = claim.at, verify = true), portStartOf(claim.at, claim.free, vpn = false))
    }

    @Test
    fun `an apply retried after one that ran late keeps the port its core holds, and «Port only» starts on it`() =
        runTest {
            val owned = mutableSetOf<Int>()
            var busy = false
            val ports = object : CorePorts {
                override fun owned() = owned.toSet()

                override fun record(ports: Set<Int>) {
                    owned.clear()
                    owned += ports
                }

                override suspend fun free(port: Int, lan: Boolean, bindAddress: String, tries: Int) = !busy
            }
            val applier = CoreConfigApplier({ config.file.readText() }, ports, log = {}, io = EmptyCoroutineContext)
            val coordinator = ConfigCoordinator(config, backgroundScope, record = ports::record) { core.fence(it) }
            val yes = """{"code":0,"data":""}"""
            var late: (() -> Unit)? = null

            // The app's apply as ConfigCalls asks it: the port tried within the
            // turn, after a doubt is settled, with the candidate in place.
            suspend fun appApply(reply: (generation: Long, onReply: (String) -> Unit) -> Unit) = coordinator.turn {
                tryCandidate(snapshot(7), { it.writeText("mixed-port: 7891\n") }) { generation ->
                    val claim = applier.claim(tries = 1)
                    val setup = CoreAsk("setupConfig app-$generation", { onReply ->
                        reply(generation, onReply)
                        Delivery.SENT
                    }, ::setupConfigRefusal)
                    applier.apply(setup, claim, this)
                }
            }

            // Answered only after the turn gave up on it: the core opens 7891.
            val first = appApply { generation, onReply ->
                late = {
                    core.apply(generation, "mixed-port: 7891\n")
                    busy = true
                    onReply(yes)
                }
            }
            assertTrue(first is ConfigOutcome.Unknown)
            late!!()

            // Applied again: its turn settles the first, so 7891 is our core's.
            val retried = appApply { generation, onReply ->
                core.apply(generation, "mixed-port: 7891\n")
                onReply(yes)
            }
            val claim = coordinator.turn { applier.claim() }

            assertTrue(retried is ConfigOutcome.Accepted)
            assertEquals(setOf(7891), owned)
            assertTrue(claim.free)
            assertEquals(PortStart(7891, ours = true, at = claim.at, verify = true), portStartOf(claim.at, claim.free, vpn = false))
        }
}
