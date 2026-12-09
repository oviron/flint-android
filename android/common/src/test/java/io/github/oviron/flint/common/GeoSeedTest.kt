package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File
import java.io.IOException
import java.io.InputStream

class GeoSeedTest {
    @get:Rule
    val folder = TemporaryFolder()

    private fun asset(name: String): InputStream = "data of $name".byteInputStream()

    @Test
    fun `copies the bundled databases that are missing`() {
        val dir = folder.newFolder("home")
        val seeded = GeoSeed.seedMissing(dir, open = ::asset)
        assertEquals(GeoSeed.BUNDLED, seeded)
        for (name in GeoSeed.BUNDLED) {
            assertEquals("data of $name", File(dir, name).readText())
        }
        assertEquals(GeoSeed.BUNDLED.toSet(), dir.list()!!.toSet())
    }

    @Test
    fun `keeps a database already there, as an update left it`() {
        val dir = folder.newFolder("home")
        File(dir, "GEOSITE.dat").writeText("updated")
        val opened = mutableListOf<String>()
        val seeded = GeoSeed.seedMissing(dir) { opened += it; asset(it) }
        assertEquals(listOf("GEOIP.metadb"), seeded)
        assertEquals(listOf("GEOIP.metadb"), opened)
        assertEquals("updated", File(dir, "GEOSITE.dat").readText())
    }

    @Test
    fun `replaces an empty file`() {
        val dir = folder.newFolder("home")
        File(dir, "GEOSITE.dat").writeText("")
        GeoSeed.seedMissing(dir, listOf("GEOSITE.dat"), open = ::asset)
        assertEquals("data of GEOSITE.dat", File(dir, "GEOSITE.dat").readText())
    }

    @Test
    fun `a failed copy leaves nothing behind and the rest go on`() {
        val dir = folder.newFolder("home")
        val failures = mutableListOf<String>()
        val seeded = GeoSeed.seedMissing(
            dir,
            failed = { name, _ -> failures += name },
        ) { name ->
            if (name == "GEOIP.metadb") {
                object : InputStream() {
                    var sent = 0
                    override fun read(): Int = if (sent++ < 10) 1 else throw IOException("truncated")
                }
            } else {
                asset(name)
            }
        }
        assertEquals(listOf("GEOIP.metadb"), failures)
        assertEquals(listOf("GEOSITE.dat"), seeded)
        assertFalse(File(dir, "GEOIP.metadb").exists())
        assertFalse(File(dir, "GEOIP.metadb.seed").exists())
    }
}
