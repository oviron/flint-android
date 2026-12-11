package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File

// The power going at a step: nothing of it, or of any step after, is on disk.
class PowerLoss : RuntimeException()

// A disk whose power goes before its [at]th step (0 never). A write cut short
// leaves a half-written temporary file, as a real one would.
class CrashingDisk(private val at: Int = 0) : Disk {
    var steps = 0
        private set

    private fun step() {
        if (++steps == at) throw PowerLoss()
    }

    override fun write(target: File, fill: (File) -> Unit) {
        if (steps + 1 == at) File(target.parentFile, "${target.name}.tmp").writeText("half")
        step()
        SyncedDisk.write(target, fill)
    }

    override fun rename(from: File, to: File) {
        step()
        SyncedDisk.rename(from, to)
    }

    override fun delete(file: File) {
        step()
        SyncedDisk.delete(file)
    }
}

class PendingConfigTest {
    @get:Rule
    val folder = TemporaryFolder()

    private fun config(dir: File, disk: Disk = SyncedDisk) = PendingConfig(dir, disk)

    private fun files(dir: File) = dir.list()!!.filterNot { it.endsWith(".tmp") }.sorted()

    private fun snapshot(profileId: Long) = """{"profileId":$profileId,"profileName":"p$profileId"}"""

    // A home whose core runs "old", accepted as profile 3.
    private fun home(withConfig: String? = "old"): File = folder.newFolder().also { dir ->
        withConfig?.let {
            File(dir, "config.yaml").writeText(it)
            File(dir, "accepted.json").writeText(snapshot(3))
        }
    }

    // The config in place and the snapshot read with it, after a recovery and,
    // for an apply left in doubt, the core's word that it never ran.
    private fun recovered(dir: File): Pair<String?, Long?> {
        val config = config(dir)
        config.recover()
        if (config.openUnknown() != null) config.resolve(ran = false)
        assertNull(config.openId())
        return config.file.takeIf { it.exists() }?.readText() to PendingConfig.profileOf(config.readAccepted())
    }

    // Runs [steps] with the power going at each step in turn, and after each a
    // recovery: config and snapshot are always one pair, [old] or [new].
    private fun everyPowerLoss(old: Pair<String?, Long?>, new: Pair<String?, Long?>, steps: (PendingConfig) -> Unit) {
        val counter = CrashingDisk()
        steps(config(home(), counter))
        assertTrue(counter.steps > 0)
        val seen = mutableSetOf<Pair<String?, Long?>>()
        for (at in 1..counter.steps) {
            val dir = home()
            try {
                steps(config(dir, CrashingDisk(at)))
            } catch (_: PowerLoss) {
                // Cut short at step [at].
            }
            val pair = recovered(dir)
            assertTrue("power loss at step $at left $pair", pair == old || pair == new)
            assertEquals("step $at", listOf("accepted.json", "config.yaml"), files(dir) - "accepted.unknown")
            seen += pair
        }
        // The last step can still be lost: until then, the old pair stands.
        assertTrue(old in seen)
    }

    @Test
    fun `a config the core took stays with its snapshot`() {
        val dir = home()
        val config = config(dir)
        config.begin(1, snapshot(7)) { it.writeText("new") }
        assertEquals("new", config.file.readText())
        // Not accepted until the core took it.
        assertEquals(snapshot(3), config.readAccepted())
        assertEquals(3L, config.appliedProfileId())
        config.commit(1)
        assertEquals("new", config.file.readText())
        assertEquals(snapshot(7), config.readAccepted())
        assertEquals(7L, config.appliedProfileId())
        assertEquals(listOf("accepted.json", "config.yaml"), files(dir))
    }

    @Test
    fun `a power loss at any step of a commit leaves one pair`() =
        everyPowerLoss(old = "old" to 3L, new = "new" to 7L) { config ->
            config.begin(1, snapshot(7)) { it.writeText("new") }
            config.commit(1)
        }

    @Test
    fun `a power loss at any step of an apply left in doubt leaves what ran, once it never ran`() =
        everyPowerLoss(old = "old" to 3L, new = "old" to 3L) { config ->
            config.begin(1, snapshot(7)) { it.writeText("new") }
            config.leaveUnknown(1)
        }

    @Test
    fun `a power loss at any step of keeping an apply the core turned out to run leaves one pair`() =
        everyPowerLoss(old = "old" to 3L, new = "new" to 7L) { config ->
            config.begin(1, snapshot(7)) { it.writeText("new") }
            config.leaveUnknown(1)
            config.resolve(ran = true)
        }

    @Test
    fun `a power loss at any step of a hot change leaves one pair`() =
        everyPowerLoss(old = "old" to 3L, new = "mixed-port: 7891" to 3L) { config ->
            config.begin(1, snapshot(3)) { it.writeText("mixed-port: 7891") }
            config.commit(1)
        }

    @Test
    fun `a commit whose journal is on disk is finished with the journal's snapshot`() {
        val dir = home()
        // The power goes once the committed journal is written: the snapshot
        // file itself was never written.
        val steps = CrashingDisk()
        config(home(), steps).apply { begin(1, snapshot(9)) { it.writeText("new") } }
        val begun = steps.steps
        try {
            config(dir, CrashingDisk(begun + 2)).apply {
                begin(1, snapshot(9)) { it.writeText("new") }
                commit(1)
            }
        } catch (_: PowerLoss) {
            // After the committed journal, before the snapshot.
        }
        assertEquals(snapshot(3), File(dir, "accepted.json").readText())
        assertEquals("new" to 9L, recovered(dir))
    }

    @Test
    fun `a refused one gives way to the one before and keeps its snapshot`() {
        val dir = home()
        val config = config(dir)
        config.begin(1, snapshot(7)) { it.writeText("new") }
        config.rollback(1)
        assertEquals("old", config.file.readText())
        assertEquals(snapshot(3), config.readAccepted())
        assertEquals(3L, config.appliedProfileId())
        assertEquals(listOf("accepted.json", "config.yaml"), files(dir))
    }

    @Test
    fun `one never answered stays in doubt, candidate in place, until the core says whether it ran`() {
        val dir = home()
        val config = config(dir)
        config.begin(1, snapshot(7)) { it.writeText("new") }
        config.leaveUnknown(1)
        assertEquals("new", config.file.readText())
        assertNull(config.appliedProfileId())
        // Named by the apply that went unanswered, and kept through a later one.
        assertEquals(1L, config.unknownOp())
        assertEquals(1L, config.openUnknown())
        config.markUnknown(5)
        assertEquals(1L, config.unknownOp())

        config.resolve(ran = false)
        assertEquals("old", config.file.readText())
        assertEquals(3L, config.appliedProfileId())

        config.begin(2, snapshot(8)) { it.writeText("newer") }
        config.leaveUnknown(2)
        config.resolve(ran = true)
        assertEquals("newer", config.file.readText())
        assertEquals(8L, config.appliedProfileId())
        assertEquals(2L, config.acceptedGeneration())
        assertEquals(listOf("accepted.json", "config.yaml"), files(dir))
    }

    @Test
    fun `the unknown mark is on disk before the journal goes`() {
        val steps = CrashingDisk()
        config(home(), steps).apply { begin(1, snapshot(7)) { it.writeText("new") } }
        val begun = steps.steps
        val dir = home()
        try {
            config(dir, CrashingDisk(begun + 2)).apply {
                begin(1, snapshot(7)) { it.writeText("new") }
                leaveUnknown(1)
            }
        } catch (_: PowerLoss) {
            // After the mark, before the journal says unknown.
        }
        val config = config(dir)
        config.recover()
        assertEquals(1L, config.openUnknown())
        assertNull(config.appliedProfileId())
    }

    @Test
    fun `with none before, a refused one leaves none`() {
        val dir = home(withConfig = null)
        val config = config(dir)
        config.begin(1, snapshot(7)) { it.writeText("new") }
        config.rollback(1)
        assertEquals(emptyList<String>(), files(dir))
        assertNull(config.appliedProfileId())
    }

    @Test
    fun `a candidate left by a dead process is in doubt, as the core may have taken it`() {
        val dir = home()
        config(dir).begin(1, snapshot(7)) { it.writeText("new") }
        config(dir).recover()
        assertEquals(1L, config(dir).openUnknown())
        assertNull(config(dir).appliedProfileId())
        assertEquals("old" to 3L, recovered(dir))

        File(dir, "config.yaml").delete()
        config(dir).begin(2, snapshot(7)) { it.writeText("new") }
        config(dir).recover()
        config(dir).resolve(ran = false)
        assertFalse(File(dir, "config.yaml").exists())
        assertNull(config(dir).openId())
    }

    @Test
    fun `generations only rise, through a restart and past what was accepted`() {
        val dir = home()
        assertEquals(1L, config(dir).issueGeneration())
        assertEquals(2L, config(dir).issueGeneration())
        config(dir).apply {
            begin(9, snapshot(7)) { it.writeText("new") }
            commit(9)
        }
        assertEquals(9L, config(dir).acceptedGeneration())
        assertEquals(10L, config(dir).issueGeneration())
        // New settings for the config in place keep its generation.
        config(dir).writeAccepted(snapshot(7))
        assertEquals(9L, config(dir).acceptedGeneration())
        assertEquals(snapshot(7), config(dir).readAccepted())
    }

    @Test
    fun `a generation past one the core holds is handed out above it, and never below the last`() {
        val dir = home()
        assertEquals(1L, config(dir).issueGeneration())
        assertEquals(41L, config(dir).issueGeneration(after = 40))
        // Kept on disk: a restart goes on above it.
        assertEquals(42L, config(dir).issueGeneration())
        assertEquals(43L, config(dir).issueGeneration(after = 5))
    }

    @Test
    fun `an apply in doubt keeps the ports it leaves ours if it ran, and an older mark names none`() {
        val dir = home()
        config(dir).markUnknown(12, setOf(7890))
        assertEquals(12L, config(dir).unknownOp())
        assertEquals(setOf(7890), config(dir).unknownPorts())
        config(dir).resolve(ran = true)
        assertNull(config(dir).unknownPorts())

        config(dir).markUnknown(13, emptySet())
        assertEquals(emptySet<Int>(), config(dir).unknownPorts())
        config(dir).resolve(ran = false)

        config(dir).markUnknown(14)
        assertEquals(14L, config(dir).unknownOp())
        assertNull(config(dir).unknownPorts())
        config(dir).resolve(ran = false)

        // An older build's mark: the generation alone.
        File(dir, SharedFiles.ACCEPTED_UNKNOWN).writeText("15")
        assertEquals(15L, config(dir).unknownOp())
        assertNull(config(dir).unknownPorts())
    }

    @Test
    fun `a process that died while the core decided leaves the doubt with the claim its apply leaves`() {
        val dir = home()
        config(dir).apply {
            begin(9, snapshot(7)) { it.writeText("new") }
            asking(9, setOf(7891))
        }

        config(dir).recover()

        assertEquals(9L, config(dir).unknownOp())
        assertEquals(setOf(7891), config(dir).unknownPorts())
    }

    @Test
    fun `a copy without its journal is left over and goes`() {
        val dir = home("current")
        File(dir, "config.yaml.before").writeText("stale")
        assertEquals("current" to 3L, recovered(dir))
        assertEquals(listOf("accepted.json", "config.yaml"), files(dir))
    }

    @Test
    fun `steps of another transaction change nothing`() {
        val dir = home()
        val config = config(dir)
        config.begin(2, snapshot(7)) { it.writeText("new") }
        config.rollback(1)
        assertEquals("new", config.file.readText())
        assertEquals(2L, config.openId())
    }

    @Test
    fun `a hot change and its snapshot are kept as one`() {
        val dir = home()
        val config = config(dir)
        config.begin(1, """{"profileId":3,"port":7891}""") { it.writeText("mixed-port: 7891") }
        config.commit(1)
        assertEquals("mixed-port: 7891", config.file.readText())
        assertEquals("""{"profileId":3,"port":7891}""", config.readAccepted())
        assertEquals(listOf("accepted.json", "config.yaml"), files(dir))
    }

    @Test
    fun `a new snapshot for the config in place leaves the config`() {
        val dir = home()
        val config = config(dir)
        config.writeAccepted("""{"profileId":3,"ipv6":true}""")
        assertEquals("old", config.file.readText())
        assertEquals("""{"profileId":3,"ipv6":true}""", config.readAccepted())
        // A first snapshot does not replace one accepted already.
        config.writeAccepted(snapshot(5), onlyIfAbsent = true)
        assertEquals("""{"profileId":3,"ipv6":true}""", config.readAccepted())
        assertEquals(listOf("accepted.json", "config.yaml"), files(dir))
    }

    @Test
    fun `a snapshot that does not read names no profile`() {
        assertNull(PendingConfig.profileOf("{not json"))
        assertNull(PendingConfig.profileOf("""{"profileId":null}"""))
        assertEquals(333283346308141056L, PendingConfig.profileOf("""{"profileId":333283346308141056}"""))
    }
}
