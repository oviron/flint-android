package io.github.oviron.flint.common

import java.io.File

// The geo databases by the names the core finds them under: it takes any of a
// kind's names in any case (mihomo constant/path.go) and creates the first when
// it downloads one. The app looks them up the same way.
enum class GeoKind(val names: List<String>) {
    MMDB(listOf("geoip.metadb", "Country.mmdb", "geoip.db")),
    ASN(listOf("ASN.mmdb")),
    GEOIP(listOf("GeoIP.dat")),
    GEOSITE(listOf("GeoSite.dat"));

    fun matches(name: String) = names.any { it.equals(name, ignoreCase = true) }

    // The file the core reads in [dir]: the first match by name, as the core
    // walks the directory, else where it would create one.
    fun file(dir: File): File {
        val found = dir.list()?.sorted()?.firstOrNull { name -> matches(name) && File(dir, name).isFile }
        return File(dir, found ?: names.first())
    }

    companion object {
        fun of(name: String): GeoKind? = entries.firstOrNull { it.matches(name) }
    }
}
