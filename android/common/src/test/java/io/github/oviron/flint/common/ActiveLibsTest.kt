package io.github.oviron.flint.common

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.io.IOException
import java.nio.file.Files

// :remote loads a downloaded core only as Flint installed it: from its libs
// folder, each .so with the hash it had when its signature was checked.
class ActiveLibsTest {
    private lateinit var filesDir: File
    private lateinit var libs: ActiveLibsFile
    private val so = ActiveLibs.MIHOMO_SO

    @Before
    fun setUp() {
        filesDir = Files.createTempDirectory("active-libs").toFile()
        libs = ActiveLibsFile(filesDir)
    }

    @After
    fun tearDown() {
        filesDir.deleteRecursively()
    }

    private fun core(dir: File): File = dir.apply {
        mkdirs()
        so.forEach { File(this, it).writeText("core $it") }
    }

    private fun installed(name: String = "mihomo-v1"): File =
        core(File(libs.root, name)).also { libs.recordVerified(it, so) }

    @Test
    fun `a core Flint installed loads`() {
        val dir = installed()
        libs.setActive(ActiveLibs.MIHOMO, dir.path)
        assertNull(libs.rejection(dir.path, so))
        assertEquals(dir.path, libs.dirFor(ActiveLibs.MIHOMO, so))
    }

    @Test
    fun `a core changed after its install is refused`() {
        val dir = installed()
        File(dir, so.first()).writeText("something else")
        assertTrue(libs.rejection(dir.path, so)!!.contains(so.first()))
    }

    @Test
    fun `a core never recorded at install is refused`() {
        val dir = core(File(libs.root, "mihomo-v1"))
        assertNotNull(libs.rejection(dir.path, so))
        libs.setActive(ActiveLibs.MIHOMO, dir.path)
        assertNull(libs.dirFor(ActiveLibs.MIHOMO, so))
    }

    @Test
    fun `a folder outside the libs folder is refused, even recorded`() {
        val elsewhere = core(File(filesDir, "profiles/mihomo-v1"))
        assertThrows(IOException::class.java) { libs.recordVerified(elsewhere, so) }
        assertNotNull(libs.rejection(elsewhere.path, so))
        assertNotNull(libs.rejection(File(libs.root, "../profiles/mihomo-v1").path, so))
    }

    @Test
    fun `a missing file is named`() {
        val dir = installed()
        File(dir, so.last()).delete()
        assertEquals("missing ${so.last()}", libs.rejection(dir.path, so))
        libs.setActive(ActiveLibs.MIHOMO, dir.path)
        assertNull(libs.dirFor(ActiveLibs.MIHOMO, so))
    }

    @Test
    fun `a failed load drops the pointer and says why`() {
        val dir = installed()
        libs.setActive(ActiveLibs.MIHOMO, dir.path)
        libs.markFailed(ActiveLibs.MIHOMO, dir.path, "boom")
        assertNull(libs.pointerFor(ActiveLibs.MIHOMO))
        assertEquals("boom", libs.failure(ActiveLibs.MIHOMO)!!.reason)
    }

    @Test
    fun `a pointer file that does not read is no pointer`() {
        File(filesDir, "active-libs.json").writeText("{not json")
        assertNull(libs.pointerFor(ActiveLibs.MIHOMO))
    }
}
