package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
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
        val result = GeoSeed.seedMissing(dir, open = ::asset)
        assertEquals(listOf("GEOIP.metadb", "GEOSITE.dat"), result.seeded)
        assertTrue(result.failed.isEmpty())
        assertEquals("data of GEOSITE.dat", File(dir, "GEOSITE.dat").readText())
        assertEquals(setOf("GEOIP.metadb", "GEOSITE.dat"), dir.list()!!.toSet())
    }

    @Test
    fun `keeps a database the core downloaded under another of its names`() {
        val dir = folder.newFolder("home")
        File(dir, "GeoSite.dat").writeText("updated")
        File(dir, "Country.mmdb").writeText("downloaded")
        val opened = mutableListOf<String>()
        val result = GeoSeed.seedMissing(dir) { opened += it; asset(it) }
        assertTrue(result.seeded.isEmpty())
        assertTrue(opened.isEmpty())
    }

    @Test
    fun `replaces an empty file`() {
        val dir = folder.newFolder("home")
        File(dir, "GEOSITE.dat").writeText("")
        GeoSeed.seedMissing(dir, mapOf(GeoKind.GEOSITE to "GEOSITE.dat"), ::asset)
        assertEquals("data of GEOSITE.dat", File(dir, "GEOSITE.dat").readText())
    }

    @Test
    fun `a failed copy leaves nothing behind and is reported`() {
        val dir = folder.newFolder("home")
        val result = GeoSeed.seedMissing(dir) { name ->
            if (name == "GEOIP.metadb") {
                object : InputStream() {
                    var sent = 0
                    override fun read(): Int = if (sent++ < 10) 1 else throw IOException("No space left on device")
                }
            } else {
                asset(name)
            }
        }
        assertEquals(mapOf("GEOIP.metadb" to "No space left on device"), result.failed)
        assertEquals(listOf("GEOSITE.dat"), result.seeded)
        assertFalse(File(dir, "GEOIP.metadb").exists())
        assertFalse(File(dir, "GEOIP.metadb.seed").exists())
    }

    @Test
    fun `the core's names are found in any case, first by name`() {
        val dir = folder.newFolder("home")
        assertEquals("geoip.metadb", GeoKind.MMDB.file(dir).name)
        assertEquals("GeoIP.dat", GeoKind.GEOIP.file(dir).name)
        File(dir, "GEOIP.DAT").writeText("x")
        File(dir, "country.mmdb").writeText("x")
        File(dir, "geoip.db").writeText("x")
        assertEquals("GEOIP.DAT", GeoKind.GEOIP.file(dir).name)
        assertEquals("country.mmdb", GeoKind.MMDB.file(dir).name)
        assertEquals(GeoKind.ASN, GeoKind.of("asn.MMDB"))
    }
}
