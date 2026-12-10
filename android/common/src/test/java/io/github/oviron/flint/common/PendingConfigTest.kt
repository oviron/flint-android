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

    // The config in place and the snapshot read with it, after a recovery.
    private fun recovered(dir: File): Pair<String?, Long?> {
        val config = config(dir)
        config.recover()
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
    fun `a power loss at any step of a rollback leaves what ran`() =
        everyPowerLoss(old = "old" to 3L, new = "old" to 3L) { config ->
            config.begin(1, snapshot(7)) { it.writeText("new") }
            config.rollback(1, unknown = true)
        }

    @Test
    fun `a power loss at any step of a hot change leaves one pair`() =
        everyPowerLoss(old = "old" to 3L, new = "mixed-port: 7891" to 3L) { config ->
            config.write(1, snapshot(3)) { it.writeText("mixed-port: 7891") }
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
    fun `one never answered leaves no profile known until the core takes one`() {
        val dir = home()
        val config = config(dir)
        config.begin(1, snapshot(7)) { it.writeText("new") }
        config.rollback(1, unknown = true)
        assertEquals("old", config.file.readText())
        assertNull(config.appliedProfileId())

        // A late repair ran the config in place again: its profile is known.
        config.saveAppliedProfileId(3)
        assertEquals(3L, config.appliedProfileId())

        config.saveAppliedProfileId(null)
        config.begin(2, snapshot(8)) { it.writeText("newer") }
        config.commit(2)
        assertEquals(8L, config.appliedProfileId())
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
                rollback(1, unknown = true)
            }
        } catch (_: PowerLoss) {
            // After the mark, before the restore.
        }
        assertEquals("old" to 3L, recovered(dir))
        assertNull(config(dir).appliedProfileId())
    }

    @Test
    fun `a profile that is not the snapshot's is not taken as running`() {
        val config = config(home())
        config.saveAppliedProfileId(9)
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
    fun `a candidate left by a dead process goes at the next start`() {
        val dir = home()
        config(dir).begin(1, snapshot(7)) { it.writeText("new") }
        assertEquals("old" to 3L, recovered(dir))

        File(dir, "config.yaml").delete()
        config(dir).begin(2, snapshot(7)) { it.writeText("new") }
        config(dir).recover()
        assertFalse(File(dir, "config.yaml").exists())
        assertNull(config(dir).openId())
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
        config.write(1, """{"profileId":3,"port":7891}""") { it.writeText("mixed-port: 7891") }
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
    fun `only the protocol's files are held back from other writers`() {
        assertEquals(true, PendingConfig.isProtocolFile("config.yaml"))
        assertEquals(true, PendingConfig.isProtocolFile("config.yaml.journal"))
        assertEquals(true, PendingConfig.isProtocolFile("accepted.json"))
        assertEquals(true, PendingConfig.isProtocolFile("accepted.unknown"))
        assertEquals(false, PendingConfig.isProtocolFile("profiles/1.yaml"))
    }

    @Test
    fun `a snapshot that does not read names no profile`() {
        assertNull(PendingConfig.profileOf("{not json"))
        assertNull(PendingConfig.profileOf("""{"profileId":null}"""))
        assertEquals(333283346308141056L, PendingConfig.profileOf("""{"profileId":333283346308141056}"""))
    }
}
