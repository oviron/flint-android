package io.github.oviron.flint.service

import android.content.Context
import io.github.oviron.flint.common.ActiveLibs
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

// Which libclash.so copies this process has mapped, for the UI to tell the selected core from
// the one that runs. A selected libclash.so without DT_SONAME loads but stays unused:
// libmihomo-jni.so's DT_NEEDED then resolves to the APK copy, so both show up in the maps.
object LoadedCore {
    // {"selected": dir the loader used or null for the APK copy,
    //  "cores": "selected" | "bundled" | other dir, per mapped core .so,
    //  "failed": {"dir", "reason", "at"} of a selection that failed to load, or null}
    fun describe(context: Context): String {
        val adapter = CoreRegistry.current
        val selected = LibraryLoader.loadedFrom
        val roles = buildMap {
            put(canonical(context.applicationInfo.nativeLibraryDir), "bundled")
            selected?.let { put(canonical(it), "selected") }
        }
        val cores = mappedCoreDirs(adapter.coreSoName).map { roles[it] ?: it }
        return JSONObject()
            .put("label", adapter.label)
            .put("selected", selected ?: JSONObject.NULL)
            .put("cores", JSONArray(cores))
            .put("failed", failed(context, adapter.label) ?: JSONObject.NULL)
            .toString()
    }

    private fun failed(context: Context, label: String): JSONObject? =
        ActiveLibs.failure(context, label)?.let {
            JSONObject().put("dir", it.dir).put("reason", it.reason).put("at", it.at)
        }

    internal fun mappedCoreDirs(coreSoName: String, mapsFile: File = File("/proc/self/maps")): List<String> =
        runCatching {
            mapsFile.useLines { lines ->
                lines.mapNotNull { line -> line.indexOf('/').takeIf { it >= 0 }?.let(line::substring) }
                    .map { it.removeSuffix(" (deleted)") }
                    .filter { File(it).name == coreSoName }
                    .mapNotNull { File(it).parent }
                    .map(::canonical)
                    .distinct()
                    .toList()
            }
        }.getOrDefault(emptyList())

    private fun canonical(path: String): String = runCatching { File(path).canonicalPath }.getOrDefault(path)
}
