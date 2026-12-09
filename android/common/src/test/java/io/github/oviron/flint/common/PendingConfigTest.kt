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

    // The applied profile as saved; "unset" until a step saves it.
    private var applied: Any? = "unset"

    private fun config(dir: File) = PendingConfig(dir) { applied = it }

    private fun files(dir: File) = dir.list()!!.sorted()

    private fun home(withConfig: String? = "old"): File =
        folder.newFolder().also { dir -> withConfig?.let { File(dir, "config.yaml").writeText(it) } }

    @Test
    fun `a config the core took stays with its profile`() {
        val dir = home()
        val config = config(dir)
        config.begin(1) { it.writeText("new") }
        assertEquals("new", config.file.readText())
        config.commit(1, setApplied = true, applied = 7)
        assertEquals("new", config.file.readText())
        assertEquals(7L, applied)
        assertEquals(listOf("config.yaml"), files(dir))
    }

    @Test
    fun `a refused one gives way to the one before and keeps the profile`() {
        val dir = home()
        val config = config(dir)
        config.begin(1) { it.writeText("new") }
        config.rollback(1)
        assertEquals("old", config.file.readText())
        assertEquals("unset", applied)
        assertEquals(listOf("config.yaml"), files(dir))
    }

    @Test
    fun `with none before, a refused one leaves none`() {
        val dir = home(withConfig = null)
        val config = config(dir)
        config.begin(1) { it.writeText("new") }
        config.rollback(1)
        assertEquals(emptyList<String>(), files(dir))
    }

    @Test
    fun `a candidate left by a dead process goes at the next start`() {
        val dir = home()
        config(dir).begin(1) { it.writeText("new") }
        config(dir).recover()
        assertEquals("old", File(dir, "config.yaml").readText())
        assertEquals(listOf("config.yaml"), files(dir))

        File(dir, "config.yaml").delete()
        config(dir).begin(2) { it.writeText("new") }
        config(dir).recover()
        assertFalse(File(dir, "config.yaml").exists())
        assertNull(config(dir).openId())
    }

    @Test
    fun `a commit cut short is finished, profile and all`() {
        val dir = home()
        config(dir).begin(1) { it.writeText("new") }
        // The journal says committed; the process died before the rest.
        File(dir, "config.yaml.journal").writeText(
            """{"id":1,"state":"committed","hadBefore":true,"setApplied":true,"applied":9}""",
        )
        config(dir).recover()
        assertEquals("new", File(dir, "config.yaml").readText())
        assertEquals(9L, applied)
        assertEquals(listOf("config.yaml"), files(dir))
    }

    @Test
    fun `a rollback cut short after the restore keeps the restored file`() {
        val dir = home()
        config(dir).begin(1) { it.writeText("new") }
        File(dir, "config.yaml.before").renameTo(File(dir, "config.yaml"))
        config(dir).recover()
        assertEquals("old", File(dir, "config.yaml").readText())
        assertEquals(listOf("config.yaml"), files(dir))
    }

    @Test
    fun `a copy without its journal is left over and goes`() {
        val dir = home("current")
        File(dir, "config.yaml.before").writeText("stale")
        config(dir).recover()
        assertEquals("current", File(dir, "config.yaml").readText())
        assertEquals(listOf("config.yaml"), files(dir))
    }

    @Test
    fun `steps of another transaction change nothing`() {
        val dir = home()
        val config = config(dir)
        config.begin(2) { it.writeText("new") }
        config.rollback(1)
        assertEquals("new", config.file.readText())
        assertEquals(2L, config.openId())
    }

    @Test
    fun `only the protocol's files are held back from other writers`() {
        assertEquals(true, PendingConfig.isProtocolFile("config.yaml"))
        assertEquals(true, PendingConfig.isProtocolFile("config.yaml.journal"))
        assertEquals(false, PendingConfig.isProtocolFile("profiles/1.yaml"))
    }

    @Test
    fun `the journal stays until the profile is on disk`() {
        val dir = home()
        val failing = PendingConfig(dir) { throw java.io.IOException("disk full") }
        failing.begin(1) { it.writeText("new") }
        runCatching { failing.commit(1, setApplied = true, applied = 5) }
        assertEquals(1L, config(dir).openId())
        config(dir).recover()
        assertEquals(5L, applied)
        assertEquals("new", File(dir, "config.yaml").readText())
        assertEquals(listOf("config.yaml"), files(dir))
    }
}
