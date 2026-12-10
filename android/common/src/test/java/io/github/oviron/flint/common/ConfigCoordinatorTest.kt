package io.github.oviron.flint.common

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.async
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File
import kotlin.coroutines.EmptyCoroutineContext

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

    private fun snapshot(profileId: Long) = """{"profileId":$profileId}"""

    private fun TestScope.coordinator() = ConfigCoordinator(config, this, clock = { 1_000L })

    private fun files() = dir.list()!!.filterNot { it.endsWith(".tmp") }.sorted()

    // A core that answers [reply] at once ({"code":0,"data":""} is a yes), or
    // never when null; [late] gets the callback for an answer that comes later.
    private val asked = mutableListOf<String>()

    private fun ask(name: String, reply: String?, late: ((String) -> Unit) -> Unit = {}) = CoreAsk(name, { onReply ->
        asked += name
        late(onReply)
        reply?.let(onReply)
        Delivery.SENT
    }, ::setupConfigRefusal)

    private val yes = """{"code":0,"data":""}"""

    private val applier = CoreConfigApplier(
        readConfig = { config.file.readText() },
        ports = object : CorePorts {
            override fun owned() = emptySet<Int>()

            override fun record(ports: Set<Int>) = Unit

            override suspend fun free(port: Int, lan: Boolean, bindAddress: String, tries: Int) = true
        },
        log = {},
        io = EmptyCoroutineContext,
    )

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
        advanceUntilIdle()

        // Kept: the core runs it, and nothing put back what it runs.
        assertEquals("new", config.file.readText())
        assertEquals(7L, config.appliedProfileId())
        assertEquals(listOf("accepted.json", "config.yaml"), files())
    }

    @Test
    fun `a caller gone before an answer that never comes leaves what runs unknown`() = runTest {
        val coordinator = coordinator()
        val caller = launch {
            coordinator.turn {
                tryCandidate(snapshot(7), { it.writeText("new") }) { applier.apply(ask("setup", null), null) }
            }
        }
        runCurrent()
        caller.cancel()
        advanceUntilIdle()

        // Put back, and marked: the core may run the candidate.
        assertEquals("old", config.file.readText())
        assertNull(config.appliedProfileId())
        assertEquals(1_000L, config.unknownOp())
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
    fun `a late yes after no answer changes nothing and asks nothing more`() = runTest {
        val coordinator = coordinator()
        var late: ((String) -> Unit)? = null

        val outcome = coordinator.turn {
            tryCandidate(snapshot(7), { it.writeText("new") }) {
                applier.apply(ask("setup", null) { late = it }, null)
            }
        }
        assertEquals(ConfigOutcome.Unknown(1_000L), outcome)

        late!!(yes)
        advanceUntilIdle()

        assertEquals(listOf("setup"), asked)
        assertEquals("old", config.file.readText())
        assertEquals(1_000L, config.unknownOp())
    }

    @Test
    fun `only an apply the core takes makes what runs known again`() = runTest {
        val coordinator = coordinator()
        coordinator.turn { tryCandidate(snapshot(7), { it.writeText("new") }) { CoreAnswer.None } }
        val unknown = config.unknownOp()

        // A refusal says nothing of what the unanswered apply left running.
        val refused = coordinator.turn {
            tryCandidate(snapshot(8), { it.writeText("other") }) { CoreAnswer.Refused("bad") }
        }
        assertEquals(ConfigOutcome.Refused("bad"), refused)
        assertEquals(unknown, config.unknownOp())

        val taken = coordinator.turn { tryCandidate(snapshot(8), { it.writeText("other") }) { CoreAnswer.Took } }
        assertTrue(taken is ConfigOutcome.Accepted)
        assertNull(config.unknownOp())
        assertEquals(8L, config.appliedProfileId())
    }

    @Test
    fun `an ask that never reached the core changes nothing`() = runTest {
        val coordinator = coordinator()
        val outcome = coordinator.turn { tryCandidate(snapshot(7), { it.writeText("new") }) { CoreAnswer.NotSent } }

        assertEquals(ConfigOutcome.NotSent, outcome)
        assertEquals("old", config.file.readText())
        assertEquals(3L, config.appliedProfileId())
    }

    @Test
    fun `a hot update the core takes is kept as the next generation, whatever the app had cached`() = runTest {
        val coordinator = coordinator()
        val base = coordinator.turn { generation }

        val outcome = coordinator.turn {
            changeOnTop(base, snapshot(3), { it.writeText("old+lan") }) { CoreAnswer.Took }
        }

        assertEquals(ConfigOutcome.Accepted(base + 1), outcome)
        assertEquals("old+lan", config.file.readText())
        assertEquals(listOf("accepted.json", "config.yaml"), files())
    }

    @Test
    fun `a hot update built on a config replaced since asks nothing`() = runTest {
        val coordinator = coordinator()
        val base = coordinator.turn { generation }
        // A network rule's switch took another profile meanwhile.
        coordinator.turn { tryCandidate(snapshot(9), { it.writeText("switched") }) { CoreAnswer.Took } }

        var askedCore = false
        val outcome = coordinator.turn {
            changeOnTop(base, snapshot(3), { it.writeText("old+lan") }) { CoreAnswer.Took.also { askedCore = true } }
        }

        assertEquals(ConfigOutcome.Stale(base + 1), outcome)
        assertEquals(false, askedCore)
        assertEquals("switched", config.file.readText())
    }

    @Test
    fun `a hot update while what runs is unknown asks nothing`() = runTest {
        val coordinator = coordinator()
        coordinator.turn { tryCandidate(snapshot(7), { it.writeText("new") }) { CoreAnswer.None } }
        val base = coordinator.turn { generation }

        val outcome = coordinator.turn { changeOnTop(base, null, null) { error("not asked") } }

        assertEquals(ConfigOutcome.Unresolved(1_000L), outcome)
    }

    @Test
    fun `a hot update never answered leaves the file as it was and what runs unknown`() = runTest {
        val coordinator = coordinator()
        val base = coordinator.turn { generation }

        val outcome = coordinator.turn {
            changeOnTop(base, snapshot(3), { it.writeText("old+lan") }) { CoreAnswer.None }
        }

        assertTrue(outcome is ConfigOutcome.Unknown)
        assertEquals("old", config.file.readText())
        assertNull(config.appliedProfileId())
    }

    @Test
    fun `new settings for a config replaced since are not written`() = runTest {
        val coordinator = coordinator()
        val base = coordinator.turn { generation }
        coordinator.turn { tryCandidate(snapshot(9), { it.writeText("switched") }) { CoreAnswer.Took } }

        val outcome = coordinator.turn { writeAccepted(base, snapshot(3)) }

        assertTrue(outcome is ConfigOutcome.Stale)
        assertEquals(9L, config.appliedProfileId())
    }

    @Test
    fun `a seed is written only when nothing was accepted`() = runTest {
        val coordinator = coordinator()
        coordinator.turn { writeAccepted(null, snapshot(5), onlyIfAbsent = true) }

        assertEquals(3L, config.appliedProfileId())
    }

    @Test
    fun `a turn first settles what a dead process left, and the generation moves`() = runTest {
        // The process died while the core decided on a candidate.
        config.begin(1, snapshot(7)) { it.writeText("new") }
        val coordinator = coordinator()

        val generation = coordinator.turn { generation }

        // It goes back, and a change built on the pair before the turn is stale.
        assertEquals("old", config.file.readText())
        assertEquals(3L, config.appliedProfileId())
        assertEquals(1_001L, generation)
    }
}
