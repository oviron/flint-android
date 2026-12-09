package io.github.oviron.flint.common

import java.io.File
import java.io.IOException
import java.io.InputStream

// The geo databases the APK carries, put where the core reads them before it
// starts: the app's start and one without the app (the tile, a boot) both do it.
// The core downloads the others when a profile needs them.
object GeoSeed {
    // Under flutter_assets/assets/geo in the APK, named as the core expects.
    val BUNDLED = listOf("GEOIP.metadb", "GEOSITE.dat")

    // Copies each of [names] missing or empty in [dir] from [open], streamed into
    // a temporary file renamed over it, so the core never reads a partial one.
    // Returns the names copied. One that fails goes to [failed] and the rest go on;
    // the core then downloads it when a profile needs it.
    @Synchronized
    fun seedMissing(
        dir: File,
        names: List<String> = BUNDLED,
        failed: (String, IOException) -> Unit = { _, _ -> },
        open: (String) -> InputStream,
    ): List<String> {
        dir.mkdirs()
        val seeded = mutableListOf<String>()
        for (name in names) {
            val target = File(dir, name)
            if (target.isFile && target.length() > 0) continue
            val tmp = File(dir, "$name.seed")
            try {
                open(name).use { input -> tmp.outputStream().use { input.copyTo(it) } }
                if (!tmp.renameTo(target)) throw IOException("cannot rename $tmp")
                seeded += name
            } catch (e: IOException) {
                tmp.delete()
                failed(name, e)
            }
        }
        return seeded
    }
}
