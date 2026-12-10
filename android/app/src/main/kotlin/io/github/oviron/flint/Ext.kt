package io.github.oviron.flint

import android.app.Application
import android.content.Context
import android.content.Context.MODE_PRIVATE
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.drawable.Drawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.widget.Toast
import androidx.core.graphics.drawable.toBitmap
import com.google.gson.JsonParseException
import io.github.oviron.flint.common.DartPrefs
import io.github.oviron.flint.common.GeoSeed
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.models.AcceptedSnapshot
import io.github.oviron.flint.models.SharedState
import io.github.oviron.flint.models.withAccepted
import io.github.oviron.flint.service.models.AccessControlProps
import io.github.oviron.flint.common.gson
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import java.io.File
import java.io.IOException
import java.io.FileOutputStream
import java.util.concurrent.TimeUnit
import kotlin.coroutines.resume

private const val ICON_TTL_DAYS = 1L

// What a start without the app runs: the app's settings as Dart saved them,
// with what was accepted with config.yaml (the profile, its picks and its VPN
// options and apps) read whole from the accepted snapshot.
val Application.sharedState: SharedState
    get() {
        val settings = try {
            val sp = getSharedPreferences(DartPrefs.FILE, MODE_PRIVATE)
            gson.fromJson(sp.getString(DartPrefs.key(DartPrefs.SHARED_STATE), ""), SharedState::class.java)
                ?: SharedState()
        } catch (e: JsonParseException) {
            // Dart owns the value; a start without the app runs on the defaults
            // rather than not at all. Logged by type only: it holds the settings.
            GlobalState.log("Shared state does not read, using defaults: ${e.javaClass.simpleName}")
            SharedState()
        } catch (e: ClassCastException) {
            GlobalState.log("Shared state is not text, using defaults: ${e.javaClass.simpleName}")
            SharedState()
        }
        return settings.withAccepted(acceptedSnapshot())
    }

// The snapshot accepted with config.yaml; null before any, or one that does
// not read.
fun Application.acceptedSnapshot(): AcceptedSnapshot? = try {
    pendingConfig().readAccepted()?.let { gson.fromJson(it, AcceptedSnapshot::class.java) }
} catch (e: IOException) {
    unreadable("accepted snapshot", e)
} catch (e: JsonParseException) {
    unreadable("accepted snapshot", e)
}

// By type only: these files hold the profile's settings.
private fun unreadable(what: String, e: Exception): Nothing? {
    GlobalState.log("The $what does not read: ${e.javaClass.simpleName}")
    return null
}

// The app list a tunnel was established with, for a UI that restarts under it.
// This side writes it, so it is a file of its own, not a Dart preference.
fun Application.tunnelAccessControl(): AccessControlProps? = try {
    File(filesDir, SharedFiles.TUNNEL_APPS).takeIf { it.isFile }
        ?.let { gson.fromJson(it.readText(), AccessControlProps::class.java) }
} catch (e: IOException) {
    unreadable("tunnel's app list", e)
} catch (e: JsonParseException) {
    unreadable("tunnel's app list", e)
}

fun Application.saveTunnelAccessControl(props: AccessControlProps) {
    val target = File(filesDir, SharedFiles.TUNNEL_APPS)
    val tmp = File(filesDir, "${SharedFiles.TUNNEL_APPS}.tmp")
    try {
        tmp.writeText(gson.toJson(props))
        if (!tmp.renameTo(target)) GlobalState.log("cannot save the tunnel's apps")
    } catch (e: IOException) {
        GlobalState.log("cannot save the tunnel's apps: $e")
    } finally {
        tmp.delete()
    }
}

// The geo databases the APK carries, copied where the core reads them when
// missing; the core's init goes after it. Blocking: call it off the main thread.
fun Context.seedGeoDatabases(): GeoSeed.Result =
    GeoSeed.seedMissing(filesDir) { assets.open("flutter_assets/assets/geo/$it") }.also {
        for ((name, error) in it.failed) GlobalState.log("geo seed $name: $error")
    }

// config.yaml and the snapshot accepted with it, changed together (PendingConfig).
fun Context.pendingConfig() = PendingConfig(filesDir)

// The profile the core last took: the accepted snapshot's, null when what runs
// is not known. Dart reads the same files (lib/common/accepted.dart).
fun Application.appliedProfileId(): Long? = pendingConfig().appliedProfileId()

fun Application.saveAppliedProfileId(profileId: Long?) = pendingConfig().saveAppliedProfileId(profileId)

private var lastToast: Toast? = null

fun Application.showToast(text: String?) {
    Handler(Looper.getMainLooper()).post {
        lastToast?.cancel()
        lastToast = Toast.makeText(this, text, Toast.LENGTH_LONG).apply {
            show()
        }
    }

}

suspend fun PackageManager.getPackageIconPath(packageName: String): String =
    withContext(Dispatchers.IO) {
        val cacheDir = GlobalState.application.cacheDir
        val iconDir = File(cacheDir, "icons").apply { mkdirs() }
        return@withContext try {
            val pkgInfo = getPackageInfo(packageName, 0)
            val lastUpdateTime = pkgInfo.lastUpdateTime
            val iconFile = File(iconDir, "${packageName}_${lastUpdateTime}.webp")
            if (iconFile.exists() && !isExpired(iconFile)) {
                return@withContext iconFile.absolutePath
            }
            iconDir.listFiles { f -> f.name.startsWith("${packageName}_") }?.forEach(File::delete)

            val icon = getApplicationIcon(packageName)
            saveDrawableToFile(icon, iconFile)
            iconFile.absolutePath
        } catch (_: PackageManager.NameNotFoundException) {
            // Uninstalled since the list was read: the default icon is the answer.
            defaultIconPath(iconDir)
        } catch (e: IOException) {
            GlobalState.log("App icon not cached: ${e.javaClass.simpleName}")
            defaultIconPath(iconDir)
        } catch (e: RuntimeException) {
            // An icon resource the app's own package cannot load.
            GlobalState.log("App icon not drawn: ${e.javaClass.simpleName}")
            defaultIconPath(iconDir)
        }
    }

private suspend fun PackageManager.defaultIconPath(iconDir: File): String {
    val defaultIconFile = File(iconDir, "default_icon.webp")
    if (!defaultIconFile.exists()) {
        saveDrawableToFile(defaultActivityIcon, defaultIconFile)
    }
    return defaultIconFile.absolutePath
}

private suspend fun saveDrawableToFile(drawable: Drawable, file: File) {
    val bitmap = withContext(Dispatchers.Default) {
        drawable.toBitmap(width = 128, height = 128)
    }
    try {
        val format = when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.R -> {
                Bitmap.CompressFormat.WEBP_LOSSY
            }

            else -> {
                Bitmap.CompressFormat.WEBP
            }
        }
        FileOutputStream(file).use { fos ->
            bitmap.compress(format, 90, fos)
        }
    } finally {
        if (!bitmap.isRecycled) bitmap.recycle()
    }
}

private fun isExpired(file: File): Boolean {
    val now = System.currentTimeMillis()
    val age = now - file.lastModified()
    return age > TimeUnit.DAYS.toMillis(ICON_TTL_DAYS)
}

suspend fun <T> MethodChannel.awaitResult(
    method: String, arguments: Any? = null
): T? = withContext(Dispatchers.Main) {
    suspendCancellableCoroutine { continuation ->
        invokeMethod(method, arguments, object : MethodChannel.Result {
            override fun success(result: Any?) {
                @Suppress("UNCHECKED_CAST") continuation.resume(result as T?)
            }

            override fun error(code: String, message: String?, details: Any?) {
                continuation.resume(null)
            }

            override fun notImplemented() {
                continuation.resume(null)
            }
        })
    }
}

inline fun <reified T : FlutterPlugin> FlutterEngine.plugin(): T? {
    return plugins.get(T::class.java) as T?
}

fun <T> MethodChannel.invokeMethodOnMainThread(
    method: String, arguments: Any? = null, callback: ((Result<T>) -> Unit)? = null
) {
    Handler(Looper.getMainLooper()).post {
        invokeMethod(method, arguments, object : MethodChannel.Result {
            override fun success(result: Any?) {
                @Suppress("UNCHECKED_CAST") callback?.invoke(Result.success(result as T))
            }

            override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                val exception = Exception("MethodChannel error: $errorCode - $errorMessage")
                callback?.invoke(Result.failure(exception))
            }

            override fun notImplemented() {
                val exception = NotImplementedError("Method not implemented: $method")
                callback?.invoke(Result.failure(exception))
            }
        })
    }
}
