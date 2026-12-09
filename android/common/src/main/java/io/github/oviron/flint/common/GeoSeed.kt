package io.github.oviron.flint.common

import java.io.File
import java.io.IOException
import java.io.InputStream

// The geo databases the APK carries, put where the core reads them before it
// starts: the app's start and one without the app (the tile, a boot) both do it.
// The core downloads the others when a profile needs them.
object GeoSeed {
    // Under flutter_assets/assets/geo in the APK, by the name the copy gets.
    val BUNDLED = mapOf(GeoKind.MMDB to "GEOIP.metadb", GeoKind.GEOSITE to "GEOSITE.dat")

    // What a seed did: the files copied and, by name, why one could not be.
    data class Result(val seeded: List<String>, val failed: Map<String, String>)

    // Copies each of [bundled] the core finds nothing (or an empty file) for in
    // [dir] from [open], streamed into a temporary file renamed over it, so the
    // core never reads a partial one. A copy that fails (a full storage) leaves
    // nothing behind and is in the result; the start then says so.
    @Synchronized
    fun seedMissing(
        dir: File,
        bundled: Map<GeoKind, String> = BUNDLED,
        open: (String) -> InputStream,
    ): Result {
        dir.mkdirs()
        val seeded = mutableListOf<String>()
        val failed = mutableMapOf<String, String>()
        for ((kind, name) in bundled) {
            val present = kind.file(dir)
            if (present.isFile && present.length() > 0) continue
            present.delete()
            val tmp = File(dir, "$name.seed")
            try {
                open(name).use { input -> tmp.outputStream().use { input.copyTo(it) } }
                if (!tmp.renameTo(File(dir, name))) throw IOException("cannot rename $tmp")
                seeded += name
            } catch (e: IOException) {
                tmp.delete()
                failed[name] = e.message ?: e.javaClass.simpleName
            }
        }
        return Result(seeded, failed)
    }
}
