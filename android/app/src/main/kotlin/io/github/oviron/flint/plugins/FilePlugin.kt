package io.github.oviron.flint.plugins

import android.app.Activity
import android.app.Application
import android.content.ActivityNotFoundException
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.ext.SdkExtensions
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.webkit.MimeTypeMap
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.github.oviron.flint.R
import io.github.oviron.flint.common.Components
import io.github.oviron.flint.showToast
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException
import java.io.InputStream

// Method names mirrored in lib/plugins/method_names.dart.
private object FileMethod {
    const val OPEN = "open"
    const val PICK_IMAGE = "pickImage"
    const val SAVE = "save"
}

// What a picker on screen was opened for, kept on disk: Android may end the
// app while the picker is open and deliver the answer to a new one.
private object PendingKind {
    const val OPEN = "open"
    const val SAVE = "save"
}

private const val TOO_LARGE = "tooLarge"

/** A file larger than the app asked to hold in memory. */
private class TooLargeException(limit: Long) : IOException("larger than $limit bytes")

/**
 * Opens and saves the user's files through the system's pickers: the
 * document picker for files, the photo picker (or the document picker where
 * there is none) for pictures. A picked file is read here, so the app never
 * needs a path to it.
 */
class FilePlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    private lateinit var applicationContext: Context
    private lateinit var channel: MethodChannel
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var binding: ActivityPluginBinding? = null

    // The one picker on screen: what to do with the picked uri (null when
    // the user went back), and how to answer if the activity goes first.
    private var pending: Pending? = null

    private class Pending(val then: (Uri?) -> Unit, val abandon: () -> Unit)

    // The kind of the picker on screen, and for a save the file to write.
    private val pendingDir get() = File(applicationContext.cacheDir, "file-picker")
    private val pendingKind get() = File(pendingDir, "kind")
    private val pendingSource get() = File(pendingDir, "source")

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "${Components.PACKAGE_NAME}/file")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            FileMethod.OPEN -> open(
                call.argument<String>("copyTo"),
                call.argument<Number>("maxBytes")?.toLong(),
                result,
            )

            FileMethod.PICK_IMAGE -> pick(
                imageIntents(),
                PendingKind.OPEN,
                result,
                Pending({ result.success(it?.toString()) }, { result.success(null) }),
            )

            FileMethod.SAVE -> save(
                call.argument<String>("name")!!,
                call.argument<ByteArray>("bytes"),
                call.argument<String>("path"),
                result,
            )

            else -> result.notImplemented()
        }
    }

    // Starts the first of [intents] the system can open; [then] gets the
    // picked uri, or null. A second picker while one is open is refused.
    private fun pick(
        intents: List<Intent>,
        kind: String,
        result: MethodChannel.Result,
        then: Pending,
    ) {
        val activity = binding?.activity
        if (activity == null || pending != null) {
            result.error("file", "a picker is already open", null)
            return
        }
        for (intent in intents) {
            try {
                pendingDir.mkdirs()
                pendingKind.writeText(kind)
                pending = then
                activity.startActivityForResult(intent, REQUEST_CODE)
                return
            } catch (_: ActivityNotFoundException) {
                pending = null
            } catch (e: IOException) {
                pending = null
                result.error("file", e.toString(), null)
                return
            }
        }
        clearPending()
        result.error("file", "no picker on this device", null)
    }

    // The picked file's name and size, and either its bytes, at most
    // [maxBytes] of them, or, with [copyTo], nothing more: it is copied to
    // that local path, which keeps what it held until the copy is whole.
    private fun open(copyTo: String?, maxBytes: Long?, result: MethodChannel.Result) {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        val then: (Uri?) -> Unit = then@{ uri ->
            if (uri == null) {
                result.success(null)
                return@then
            }
            io(result) {
                val resolver = applicationContext.contentResolver
                val (name, size) = resolver.describe(uri)
                val bytes = resolver.read(uri) { input ->
                    if (copyTo == null) {
                        input.readAtMost(maxBytes ?: Long.MAX_VALUE)
                    } else {
                        copyWhole(input, File(copyTo))
                        null
                    }
                }
                mapOf("name" to name, "size" to size, "bytes" to bytes)
            }
        }
        pick(listOf(intent), PendingKind.OPEN, result, Pending(then) { result.success(null) })
    }

    // Asks where to save [name] and writes [bytes] or the local file at
    // [path] there; false when the user went back. What is saved is kept
    // aside first, so a save survives Android ending the app meanwhile.
    private fun save(name: String, bytes: ByteArray?, path: String?, result: MethodChannel.Result) {
        val extension = name.substringAfterLast('.', "").lowercase()
        val mime = MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension)
            ?: "application/octet-stream"
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(mime)
            .putExtra(Intent.EXTRA_TITLE, name)
        scope.launch {
            val staged = runCatching {
                withContext(Dispatchers.IO) {
                    pendingDir.mkdirs()
                    if (bytes != null) {
                        pendingSource.writeBytes(bytes)
                    } else {
                        File(path!!).inputStream().use { copyWhole(it, pendingSource) }
                    }
                }
            }
            staged.exceptionOrNull()?.let {
                result.error("file", it.toString(), null)
                return@launch
            }
            val then: (Uri?) -> Unit = then@{ uri ->
                if (uri == null) {
                    result.success(false)
                    return@then
                }
                io(result) { writeStaged(uri) }
            }
            // Gone before the answer: the staged file stays for it.
            pick(listOf(intent), PendingKind.SAVE, result, Pending(then) { result.success(false) })
        }
    }

    // Writes the staged file to [uri]; an empty document is not left
    // behind on failure, as it would look like a saved one.
    private fun writeStaged(uri: Uri): Boolean {
        val resolver = applicationContext.contentResolver
        try {
            val output = resolver.openOutputStream(uri, "wt") ?: throw IOException("cannot write $uri")
            output.use { out -> pendingSource.inputStream().use { it.copyTo(out) } }
        } catch (e: IOException) {
            runCatching { DocumentsContract.deleteDocument(resolver, uri) }
            throw e
        } finally {
            clearPending()
        }
        return true
    }

    private fun clearPending() {
        pendingKind.delete()
        pendingSource.delete()
    }

    private fun io(result: MethodChannel.Result, block: () -> Any?) {
        scope.launch {
            runCatching { withContext(Dispatchers.IO) { block() } }.fold(
                onSuccess = { result.success(it) },
                onFailure = {
                    val code = if (it is TooLargeException) TOO_LARGE else "file"
                    result.error(code, it.toString(), null)
                },
            )
        }
    }

    // The photo picker where Android has one, the document picker otherwise
    // or when the photo picker cannot be opened.
    private fun imageIntents(): List<Intent> {
        val document = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("image/*")
        if (!hasPhotoPicker()) return listOf(document)
        return listOf(Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*"), document)
    }

    // As androidx's PickVisualMedia decides: Android 13 has the photo
    // picker, Android 11 and 12 get it with a system update.
    private fun hasPhotoPicker(): Boolean = when {
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> true
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.R ->
            SdkExtensions.getExtensionVersion(Build.VERSION_CODES.R) >= 2

        else -> false
    }

    private fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val uri = data?.data.takeIf { resultCode == Activity.RESULT_OK }
        val current = pending
        if (current == null) {
            finishOrphan(uri)
            return true
        }
        pending = null
        // A save clears what it kept once written.
        if (uri == null || pendingKind.readTextOrNull() != PendingKind.SAVE) clearPending()
        current.then(uri)
        return true
    }

    // The answer of a picker opened before Android ended the app: whoever
    // asked is gone. A save is finished, since what to write was kept; a
    // picked file has no one to take it, so the user is told to pick again.
    private fun finishOrphan(uri: Uri?) {
        val application = applicationContext as Application
        val kind = pendingKind.readTextOrNull()
        when {
            uri == null || kind == null -> clearPending()
            kind == PendingKind.SAVE -> scope.launch {
                val saved = runCatching { withContext(Dispatchers.IO) { writeStaged(uri) } }.isSuccess
                application.showToast(
                    application.getString(if (saved) R.string.file_saved else R.string.file_save_failed),
                )
            }

            else -> {
                clearPending()
                application.showToast(application.getString(R.string.file_pick_lost))
            }
        }
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addActivityResultListener(::onActivityResult)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        binding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivity() {
        binding = null
        pending?.abandon?.invoke()
        pending = null
    }

    private companion object {
        const val REQUEST_CODE = 1102
    }
}

// Copies [input] to [target] through a file beside it, which replaces the
// target only once whole; nothing is left behind on failure.
private fun copyWhole(input: InputStream, target: File) {
    target.parentFile?.mkdirs()
    val part = File(target.path + ".part")
    try {
        part.outputStream().use { input.copyTo(it) }
        if (!part.renameTo(target)) throw IOException("cannot replace $target")
    } finally {
        part.delete()
    }
}

// All of [this], unless it holds more than [limit] bytes: then no more
// than one byte past the limit is read.
private fun InputStream.readAtMost(limit: Long): ByteArray {
    val out = ByteArrayOutputStream()
    val buffer = ByteArray(DEFAULT_BUFFER_SIZE)
    var read = 0L
    while (true) {
        val n = read(buffer)
        if (n < 0) break
        read += n
        if (read > limit) throw TooLargeException(limit)
        out.write(buffer, 0, n)
    }
    return out.toByteArray()
}

private fun File.readTextOrNull(): String? = runCatching { readText() }.getOrNull()

// The display name and size the provider gives for [uri]; the last segment of
// the uri when it gives no name.
private fun ContentResolver.describe(uri: Uri): Pair<String, Long?> {
    val columns = arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE)
    val row = query(uri, columns, null, null, null)?.use { cursor ->
        if (!cursor.moveToFirst()) return@use null
        val name = cursor.getString(0)
        val size = if (cursor.isNull(1)) null else cursor.getLong(1)
        name to size
    }
    return (row?.first ?: uri.lastPathSegment.orEmpty()) to row?.second
}

private fun <T> ContentResolver.read(uri: Uri, block: (InputStream) -> T): T =
    (openInputStream(uri) ?: throw IOException("cannot read $uri")).use(block)
