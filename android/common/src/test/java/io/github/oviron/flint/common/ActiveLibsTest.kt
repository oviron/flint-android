package io.github.oviron.flint.common

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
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
    fun `concord label resolves libconcord shared libraries`() {
        assertEquals(listOf("libconcord.so", "libconcord-jni.so"), ActiveLibs.requiredSoFor(ActiveLibs.CONCORD))
        assertEquals(listOf("libclash.so", "libmihomo-jni.so"), ActiveLibs.requiredSoFor(ActiveLibs.MIHOMO))
        val concordSo = ActiveLibs.CONCORD_SO
        val dir = File(libs.root, "concord-v0.1.0-oviron.2").apply {
            mkdirs()
            concordSo.forEach { File(this, it).writeText("core $it") }
            libs.recordVerified(this, concordSo)
        }
        libs.setActive(ActiveLibs.CONCORD, dir.path)
        assertNull(libs.rejection(dir.path, concordSo))
        assertEquals(dir.path, libs.dirFor(ActiveLibs.CONCORD, concordSo))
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

    // One answer for "installed and usable": the settings list shows these
    // only, so a core without a record offers its download again.
    @Test
    fun `installed lists recorded cores only and removes the rest`() {
        val good = installed("mihomo-v2")
        val leftover = core(File(libs.root, "mihomo-v1"))
        val unpacking = core(File(libs.root, "mihomo-v3.tmp"))
        assertEquals(listOf(good.canonicalFile), libs.installed().map { it.canonicalFile })
        assertFalse(leftover.exists())
        assertTrue(unpacking.exists())
    }

    // The installer records before it renames the folder into place, so a
    // listing in between never finds the final folder without its record.
    @Test
    fun `a record can be made from the unpacked files before they move`() {
        val unpacked = core(File(libs.root, "mihomo-v1.tmp"))
        val final = File(libs.root, "mihomo-v1")
        libs.recordVerified(final, so, filesIn = unpacked)
        assertTrue(unpacked.renameTo(final))
        assertNull(libs.rejection(final.path, so))
    }

    @Test
    fun `a linked library is refused`() {
        val dir = installed()
        val elsewhere = File(filesDir, "elsewhere.so").apply { writeText("core ${so.first()}") }
        File(dir, so.first()).delete()
        Files.createSymbolicLink(File(dir, so.first()).toPath(), elsewhere.toPath())
        assertTrue(libs.rejection(dir.path, so)!!.contains("link"))
    }

    // The loader opens what was checked: the folder as resolved, not the path it was given.
    @Test
    fun `the folder to load from is the one checked`() {
        val dir = installed()
        val alias = File(filesDir, "alias")
        Files.createSymbolicLink(alias.toPath(), libs.root.toPath())
        val check = libs.check(File(alias, dir.name).path, so)
        assertNull(check.rejection)
        assertEquals(dir.canonicalFile, check.folder)
    }

    @Test
    fun `a write that cannot replace the file fails`() {
        File(filesDir, "active-libs.json").apply {
            mkdirs()
            File(this, "keep").writeText("x")
        }
        assertThrows(IOException::class.java) { libs.setActive(ActiveLibs.MIHOMO, "x") }
    }

    // The main process and :remote write the same file: no write may lose another's.
    @Test
    fun `writes from two processes all land`() {
        val other = ProcessBuilder(
            File(System.getProperty("java.home"), "bin/java").path,
            "-cp",
            System.getProperty("java.class.path"),
            ActiveLibsWriter::class.java.name,
            filesDir.path,
            "remote",
        ).redirectErrorStream(true).start()
        val records = (1..ActiveLibsWriter.WRITES).map { installed("mihomo-v$it") }
        ActiveLibsWriter.write(libs, "main")
        val output = other.inputStream.bufferedReader().readText()
        assertEquals(output, 0, other.waitFor())
        assertTrue(records.all { libs.rejection(it.path, so) == null })
        for (process in listOf("main", "remote")) {
            for (i in 1..ActiveLibsWriter.WRITES) {
                assertEquals("$process $i", libs.failure("$process-$i")?.reason)
            }
        }
    }
}

// Writes failure records under its own labels, as :remote's markFailed does.
object ActiveLibsWriter {
    const val WRITES = 40

    fun write(libs: ActiveLibsFile, process: String) {
        for (i in 1..WRITES) libs.markFailed("$process-$i", "/nowhere", "$process $i")
    }

    @JvmStatic
    fun main(args: Array<String>) = write(ActiveLibsFile(File(args[0])), args[1])
}
