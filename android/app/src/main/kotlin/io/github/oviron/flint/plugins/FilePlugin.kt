package io.github.oviron.flint.plugins

import android.app.Activity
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
import io.github.oviron.flint.common.Components
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File
import java.io.InputStream

// Method names mirrored in lib/plugins/method_names.dart.
private object FileMethod {
    const val OPEN = "open"
    const val PICK_IMAGE = "pickImage"
    const val SAVE = "save"
}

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

    // The one picker on screen: what to do with the picked uri, null when
    // the user went back.
    private var pending: ((Uri?) -> Unit)? = null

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
            FileMethod.OPEN -> open(call.argument<String>("copyTo"), result)
            FileMethod.PICK_IMAGE -> pick(imageIntent(), result) { result.success(it?.toString()) }
            FileMethod.SAVE -> save(
                call.argument<String>("name")!!,
                call.argument<ByteArray>("bytes"),
                call.argument<String>("path"),
                result,
            )

            else -> result.notImplemented()
        }
    }

    // Starts [intent]; [then] gets the picked uri, or null. A second picker
    // while one is open is refused.
    private fun pick(intent: Intent, result: MethodChannel.Result, then: (Uri?) -> Unit) {
        val activity = binding?.activity
        if (activity == null || pending != null) {
            result.error("file", "a picker is already open", null)
            return
        }
        pending = then
        runCatching { activity.startActivityForResult(intent, REQUEST_CODE) }.onFailure {
            pending = null
            result.error("file", it.toString(), null)
        }
    }

    // The picked file's name and size, and either its bytes or, with
    // [copyTo], nothing more: it is copied to that local path.
    private fun open(copyTo: String?, result: MethodChannel.Result) {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        pick(intent, result) { uri ->
            if (uri == null) {
                result.success(null)
                return@pick
            }
            io(result) {
                val resolver = applicationContext.contentResolver
                val (name, size) = resolver.describe(uri)
                val bytes = resolver.read(uri) { input ->
                    if (copyTo == null) {
                        input.readBytes()
                    } else {
                        val target = File(copyTo).apply { parentFile?.mkdirs() }
                        target.outputStream().use { input.copyTo(it) }
                        null
                    }
                }
                mapOf("name" to name, "size" to size, "bytes" to bytes)
            }
        }
    }

    // Asks where to save [name] and writes [bytes] or the local file at
    // [path] there; false when the user went back.
    private fun save(name: String, bytes: ByteArray?, path: String?, result: MethodChannel.Result) {
        val extension = name.substringAfterLast('.', "").lowercase()
        val mime = MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension)
            ?: "application/octet-stream"
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(mime)
            .putExtra(Intent.EXTRA_TITLE, name)
        pick(intent, result) { uri ->
            if (uri == null) {
                result.success(false)
                return@pick
            }
            io(result) {
                val resolver = applicationContext.contentResolver
                runCatching {
                    val output = resolver.openOutputStream(uri, "wt")
                        ?: error("cannot write $uri")
                    output.use { out ->
                        if (bytes != null) out.write(bytes) else File(path!!).inputStream().use { it.copyTo(out) }
                    }
                }.onFailure {
                    // An empty document left behind would look like a saved one.
                    runCatching { DocumentsContract.deleteDocument(resolver, uri) }
                    throw it
                }
                true
            }
        }
    }

    private fun io(result: MethodChannel.Result, block: () -> Any?) {
        scope.launch {
            runCatching { withContext(Dispatchers.IO) { block() } }.fold(
                onSuccess = { result.success(it) },
                onFailure = { result.error("file", it.toString(), null) },
            )
        }
    }

    private fun imageIntent(): Intent =
        if (hasPhotoPicker()) {
            Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*")
        } else {
            Intent(Intent.ACTION_OPEN_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("image/*")
        }

    // Android 13 has the photo picker; Android 11 and 12 get it with a
    // system update.
    private fun hasPhotoPicker(): Boolean = when {
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> true
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.R ->
            SdkExtensions.getExtensionVersion(Build.VERSION_CODES.R) >= 2

        else -> false
    }

    private fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val then = pending ?: return true
        pending = null
        then(data?.data.takeIf { resultCode == Activity.RESULT_OK })
        return true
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
        pending?.invoke(null)
        pending = null
    }

    private companion object {
        const val REQUEST_CODE = 1102
    }
}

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
    (openInputStream(uri) ?: error("cannot read $uri")).use(block)
