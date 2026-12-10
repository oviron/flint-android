package io.github.oviron.flint.common

import android.content.Context
import com.google.gson.JsonObject
import com.google.gson.JsonParser
import java.io.File
import java.io.IOException
import java.security.MessageDigest

// Pointer file (filesDir/active-libs.json) naming, per core label, the directory to
// System.load the core .so from. Written atomically by the main process (LibraryPlugin);
// read by :remote (mihomo). An absent/invalid label means the caller falls back to
// applicationInfo.nativeLibraryDir (the APK-bundled default), so a missing or corrupt
// pointer can never brick core loading. When :remote cannot load the selected dir it
// swaps the pointer for a failure record under "<label>-failed", kept until the user
// picks a core again or dismisses it.
//
// A core is loaded only as Flint installed it: AarInstaller checks a download's
// signatures, extracts it under filesDir/libs and records each .so's SHA-256
// under "verified". :remote hashes the files again before it loads them, so a
// file put there or changed by anything else is refused, not run.
object ActiveLibs {
    const val MIHOMO = "mihomo"

    val MIHOMO_SO = listOf("libclash.so", "libmihomo-jni.so")

    private fun of(context: Context) = ActiveLibsFile(context.filesDir)

    // The selected dir as written, whether or not it may be loaded.
    fun pointerFor(context: Context, label: String): String? = of(context).pointerFor(label)

    // The selected dir while it is one Flint installed and its files are there,
    // for the UI; the loader checks their hashes too ([rejection]).
    fun dirFor(context: Context, label: String, requiredSo: List<String>): String? =
        of(context).dirFor(label, requiredSo)

    // Why [dir] may not be loaded, null when it may.
    fun rejection(context: Context, dir: String, requiredSo: List<String>): String? =
        of(context).rejection(dir, requiredSo)

    fun recordVerified(context: Context, dir: File, requiredSo: List<String>) =
        of(context).recordVerified(dir, requiredSo)

    fun setActive(context: Context, label: String, dir: String?) = of(context).setActive(label, dir)

    fun markFailed(context: Context, label: String, dir: String, reason: String) =
        of(context).markFailed(label, dir, reason)

    fun failure(context: Context, label: String): LoadFailure? = of(context).failure(label)

    fun clearFailure(context: Context, label: String) = of(context).clearFailure(label)
}

// A selection that :remote could not load: which, why, and when (epoch ms).
data class LoadFailure(val dir: String, val reason: String, val at: Long)

// [ActiveLibs] on one files folder.
class ActiveLibsFile(private val filesDir: File) {
    val root = File(filesDir, LIBS_DIR)

    private val file = File(filesDir, "active-libs.json")

    private fun failedKey(label: String) = "$label-failed"

    private fun read(): JsonObject = try {
        if (file.exists()) JsonParser.parseString(file.readText()).asJsonObject else JsonObject()
    } catch (e: IOException) {
        unreadable(e)
    } catch (e: RuntimeException) {
        // Gson's parse fails with runtime exceptions of its own.
        unreadable(e)
    }

    private fun unreadable(e: Exception): JsonObject {
        GlobalState.log("active-libs.json does not read: ${e.javaClass.simpleName}")
        return JsonObject()
    }

    private fun update(change: (JsonObject) -> Unit) = synchronized(lock) {
        val json = read().also(change)
        val tmp = File(file.parentFile, "${file.name}.tmp")
        tmp.writeText(json.toString())
        tmp.renameTo(file)
    }

    private fun JsonObject.string(name: String): String? =
        get(name)?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isString }?.asString

    fun pointerFor(label: String): String? = read().string(label)?.takeIf { it.isNotEmpty() }

    fun dirFor(label: String, requiredSo: List<String>): String? {
        val dir = pointerFor(label) ?: return null
        val folder = installedFolder(dir) ?: return null
        return dir.takeIf { recorded(folder) != null && requiredSo.all { File(folder, it).isFile } }
    }

    fun rejection(dir: String, requiredSo: List<String>): String? {
        val folder = installedFolder(dir) ?: return "not a core Flint installed"
        val hashes = recorded(folder) ?: return "not checked at install; install it again"
        return requiredSo.firstNotNullOfOrNull { fileRejection(File(folder, it), hashes[it]) }
    }

    private fun fileRejection(lib: File, recorded: String?): String? {
        if (!lib.isFile) return "missing ${lib.name}"
        val hash = try {
            sha256(lib)
        } catch (e: IOException) {
            return "${lib.name} does not read: ${e.javaClass.simpleName}"
        }
        return "${lib.name} changed since its install".takeIf { hash != recorded }
    }

    // [dir], extracted from a download whose signatures checked, may be loaded
    // as its files are now. Records of folders since deleted go.
    fun recordVerified(dir: File, requiredSo: List<String>) {
        val folder = installedFolder(dir.path) ?: throw IOException("${dir.path} is outside ${root.path}")
        val hashes = JsonObject().apply { requiredSo.forEach { addProperty(it, sha256(File(folder, it))) } }
        update { json ->
            val verified = json.getAsJsonObject(VERIFIED)?.deepCopy() ?: JsonObject()
            verified.keySet().filterNot { File(it).isDirectory }.forEach(verified::remove)
            verified.add(folder.path, hashes)
            json.add(VERIFIED, verified)
        }
    }

    private fun recorded(folder: File): Map<String, String>? =
        read().getAsJsonObject(VERIFIED)?.getAsJsonObject(folder.path)
            ?.entrySet()?.associate { (so, hash) -> so to hash.asString }

    // [dir] as a folder right under the libs folder, links resolved; null when it is not one.
    private fun installedFolder(dir: String): File? {
        val folder = runCatching { File(dir).canonicalFile }.getOrNull() ?: return null
        val libs = runCatching { root.canonicalFile }.getOrNull() ?: return null
        return folder.takeIf { it.parentFile == libs }
    }

    // A new selection, the bundled default included, also forgets an earlier failure.
    fun setActive(label: String, dir: String?) = update { json ->
        if (dir == null) json.remove(label) else json.addProperty(label, dir)
        json.remove(failedKey(label))
    }

    // :remote could not load [dir]: the next start takes the bundled core, and the UI
    // learns which selection failed, why and when.
    fun markFailed(label: String, dir: String, reason: String) = update { json ->
        json.remove(label)
        json.add(
            failedKey(label),
            JsonObject().apply {
                addProperty("dir", dir)
                addProperty("reason", reason)
                addProperty("at", System.currentTimeMillis())
            },
        )
    }

    fun failure(label: String): LoadFailure? {
        val record = read().get(failedKey(label))?.takeIf { it.isJsonObject }?.asJsonObject ?: return null
        return runCatching {
            LoadFailure(record["dir"].asString, record["reason"].asString, record["at"].asLong)
        }.getOrNull()
    }

    fun clearFailure(label: String) = update { json -> json.remove(failedKey(label)) }

    private companion object {
        const val LIBS_DIR = "libs"
        const val VERIFIED = "verified"

        // One process writes at a time; the main process and :remote may still
        // overlap, as before, and the rename keeps each write whole.
        val lock = Any()

        fun sha256(file: File): String {
            val digest = MessageDigest.getInstance("SHA-256")
            file.inputStream().use { input ->
                val buffer = ByteArray(DEFAULT_BUFFER_SIZE * 16)
                while (true) {
                    val read = input.read(buffer)
                    if (read < 0) break
                    digest.update(buffer, 0, read)
                }
            }
            return digest.digest().joinToString("") { "%02x".format(it) }
        }
    }
}
