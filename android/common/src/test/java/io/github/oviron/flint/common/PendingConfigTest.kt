package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File

class PendingConfigTest {
    @get:Rule
    val folder = TemporaryFolder()

    private fun config(dir: File) = PendingConfig(dir)

    private fun files(dir: File) = dir.list()!!.sorted()

    private fun snapshot(profileId: Long) = """{"profileId":$profileId,"profileName":"p$profileId"}"""

    // A home whose core runs "old", accepted as profile 3.
    private fun home(withConfig: String? = "old"): File = folder.newFolder().also { dir ->
        withConfig?.let {
            File(dir, "config.yaml").writeText(it)
            File(dir, "accepted.json").writeText(snapshot(3))
        }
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
        config(dir).recover()
        assertEquals("old", File(dir, "config.yaml").readText())
        assertEquals(snapshot(3), config(dir).readAccepted())
        assertEquals(listOf("accepted.json", "config.yaml"), files(dir))

        File(dir, "config.yaml").delete()
        config(dir).begin(2, snapshot(7)) { it.writeText("new") }
        config(dir).recover()
        assertFalse(File(dir, "config.yaml").exists())
        assertNull(config(dir).openId())
    }

    @Test
    fun `a commit cut short is finished, snapshot and all`() {
        val dir = home()
        config(dir).begin(1, snapshot(9)) { it.writeText("new") }
        // The journal says committed; the process died before the rest.
        File(dir, "config.yaml.journal").writeText("""{"id":1,"state":"committed","hadBefore":true}""")
        config(dir).recover()
        assertEquals("new", File(dir, "config.yaml").readText())
        assertEquals(9L, config(dir).appliedProfileId())
        assertEquals(listOf("accepted.json", "config.yaml"), files(dir))
    }

    @Test
    fun `a commit that kept the snapshot before it died is finished again`() {
        val dir = home()
        config(dir).begin(1, snapshot(9)) { it.writeText("new") }
        File(dir, "config.yaml.journal").writeText("""{"id":1,"state":"committed","hadBefore":true}""")
        File(dir, "accepted.json.next").renameTo(File(dir, "accepted.json"))
        config(dir).recover()
        assertEquals(9L, config(dir).appliedProfileId())
        assertEquals(listOf("accepted.json", "config.yaml"), files(dir))
    }

    @Test
    fun `a rollback cut short after the restore keeps the restored file`() {
        val dir = home()
        config(dir).begin(1, snapshot(7)) { it.writeText("new") }
        File(dir, "config.yaml.before").renameTo(File(dir, "config.yaml"))
        config(dir).recover()
        assertEquals("old", File(dir, "config.yaml").readText())
        assertEquals(snapshot(3), config(dir).readAccepted())
        assertEquals(listOf("accepted.json", "config.yaml"), files(dir))
    }

    @Test
    fun `a copy or a candidate snapshot without its journal is left over and goes`() {
        val dir = home("current")
        File(dir, "config.yaml.before").writeText("stale")
        File(dir, "accepted.json.next").writeText(snapshot(7))
        config(dir).recover()
        assertEquals("current", File(dir, "config.yaml").readText())
        assertEquals(snapshot(3), config(dir).readAccepted())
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
