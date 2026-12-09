package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File

class PendingConfigTest {
    @get:Rule
    val folder = TemporaryFolder()

    private fun files(dir: File) = dir.list()!!.sorted()

    @Test
    fun `a config the core took stays`() {
        val dir = folder.newFolder("home")
        File(dir, "config.yaml").writeText("old")
        val config = PendingConfig(dir)
        config.begin { it.writeText("new") }
        assertEquals("new", config.file.readText())
        config.commit()
        assertEquals("new", config.file.readText())
        assertEquals(listOf("config.yaml"), files(dir))
    }

    @Test
    fun `a refused one gives way to the one before`() {
        val dir = folder.newFolder("home")
        File(dir, "config.yaml").writeText("old")
        val config = PendingConfig(dir)
        config.begin { it.writeText("new") }
        config.rollback()
        assertEquals("old", config.file.readText())
        assertEquals(listOf("config.yaml"), files(dir))
    }

    @Test
    fun `with none before, a refused one leaves none`() {
        val dir = folder.newFolder("home")
        val config = PendingConfig(dir)
        config.begin { it.writeText("new") }
        config.rollback()
        assertEquals(emptyList<String>(), files(dir))
    }

    @Test
    fun `a candidate left by a dead process goes at the next start`() {
        val dir = folder.newFolder("home")
        File(dir, "config.yaml").writeText("old")
        PendingConfig(dir).begin { it.writeText("new") }
        PendingConfig(dir).recover()
        assertEquals("old", File(dir, "config.yaml").readText())
        assertEquals(listOf("config.yaml"), files(dir))

        PendingConfig(dir).file.delete()
        PendingConfig(dir).begin { it.writeText("new") }
        PendingConfig(dir).recover()
        assertFalse(File(dir, "config.yaml").exists())
    }

    @Test
    fun `a copy without its mark is left over and goes`() {
        val dir = folder.newFolder("home")
        File(dir, "config.yaml").writeText("current")
        File(dir, "config.yaml.before").writeText("stale")
        PendingConfig(dir).recover()
        assertEquals("current", File(dir, "config.yaml").readText())
        assertEquals(listOf("config.yaml"), files(dir))
    }
}
