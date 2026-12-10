package io.github.oviron.flint.plugins

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel.Result
import io.github.oviron.flint.common.ConfigApplyLock
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.SyncedDisk
import io.github.oviron.flint.pendingConfig
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.models.AcceptedSnapshot
import io.github.oviron.flint.seedGeoDatabases
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import java.io.File

// Mirrored in lib/plugins/method_names.dart (AppMethod).
private object ConfigMethod {
    const val SEED_GEO_DATABASES = "seedGeoDatabases"
    const val HOLD_CONFIG = "holdConfig"
    const val BEGIN_CONFIG_APPLY = "beginConfigApply"
    const val END_CONFIG_APPLY = "endConfigApply"
    const val WRITE_START_CONFIG = "writeStartConfig"
    const val WRITE_ACCEPTED = "writeAccepted"
    const val SYNC_FILES = "syncFiles"
    const val RELEASE_CONFIG = "releaseConfig"
}

// The app's hold on ConfigApplyLock across channel calls: one at a time, named
// by a transaction id, so a late or repeated call of an earlier one changes
// nothing. [ops] orders the calls with the engine's detach, which ends a hold
// the app can no longer finish.
private object DartHold {
    val ops = Mutex()
    var id: Long? = null
}

// Abandons the app's hold when its engine goes: an apply it never settled is
// rolled back and the lock is free again. Waits for a call in flight.
fun releaseDartConfigHold() {
    CoroutineScope(SupervisorJob() + Dispatchers.IO).launch {
        DartHold.ops.withLock {
            val id = DartHold.id ?: return@withLock
            runCatching { GlobalState.application.pendingConfig().rollback(id) }
            DartHold.id = null
            ConfigApplyLock.mutex.unlock(DartHold)
        }
    }
}

// Takes ConfigApplyLock for the app: the id of its hold.
private suspend fun hold(): Long = DartHold.ops.withLock {
    ConfigApplyLock.mutex.lock(DartHold)
    ConfigApplyLock.nextId().also { DartHold.id = it }
}

// Runs [block] for hold [id] if it is the one open; false when it is not.
private suspend fun <T> holding(id: Long, block: () -> T): T? = DartHold.ops.withLock {
    if (DartHold.id != id) null else withContext(NonCancellable) { block() }
}

private fun release() {
    DartHold.id = null
    ConfigApplyLock.mutex.unlock(DartHold)
}

private fun MethodCall.id(): Long = (argument<Number>("id") ?: -1).toLong()

// The accepted snapshot Dart sends, checked to read as one before it is kept:
// a start without the app reads it whole.
private fun MethodCall.snapshot(): String {
    val snapshot = argument<String>("snapshot").orEmpty()
    gson.fromJson(snapshot, AcceptedSnapshot::class.java) ?: throw IllegalArgumentException("no snapshot")
    return snapshot
}

// The geo seed and the app's side of the apply protocol (PendingConfig), under
// the lock the headless switch and a start without the app take too: hold it,
// change the core, then keep or put back the candidate with its accepted
// snapshot, or write what the core took, and let go. False for any other call.
fun handleConfigCall(context: Context, scope: CoroutineScope, call: MethodCall, result: Result): Boolean {
    val work: suspend () -> Any? = when (call.method) {
        ConfigMethod.SEED_GEO_DATABASES -> {
            {
                val seed = context.seedGeoDatabases()
                mapOf("seeded" to seed.seeded, "failed" to seed.failed)
            }
        }
        ConfigMethod.HOLD_CONFIG -> { { hold() } }
        ConfigMethod.BEGIN_CONFIG_APPLY -> {
            {
                val yaml = call.argument<String>("yaml").orEmpty()
                val snapshot = call.snapshot()
                holding(call.id()) { context.pendingConfig().begin(call.id(), snapshot) { it.writeText(yaml) } } != null
            }
        }
        ConfigMethod.END_CONFIG_APPLY -> {
            {
                holding(call.id()) {
                    val config = context.pendingConfig()
                    try {
                        if (call.argument<Boolean>("keep") == true) {
                            config.commit(call.id())
                        } else {
                            // No answer: what runs is not known, so no profile is.
                            config.rollback(call.id(), unknown = call.argument<Boolean>("unknown") == true)
                        }
                    } finally {
                        release()
                    }
                } != null
            }
        }
        ConfigMethod.WRITE_START_CONFIG -> {
            {
                val yaml = call.argument<String>("yaml").orEmpty()
                val snapshot = call.snapshot()
                holding(call.id()) {
                    context.pendingConfig().write(ConfigApplyLock.nextId(), snapshot) { it.writeText(yaml) }
                } != null
            }
        }
        ConfigMethod.WRITE_ACCEPTED -> {
            {
                val snapshot = call.snapshot()
                val onlyIfAbsent = call.argument<Boolean>("onlyIfAbsent") == true
                holding(call.id()) { context.pendingConfig().writeAccepted(snapshot, onlyIfAbsent) } != null
            }
        }
        ConfigMethod.SYNC_FILES -> {
            {
                // Only the app's own folder: these are Dart's files there.
                val root = context.filesDir.canonicalFile
                val paths = call.argument<List<String>>("paths").orEmpty().map { File(it).canonicalFile }
                    .filter { it == root || it.startsWith(root) }
                SyncedDisk.sync(paths)
                null
            }
        }
        ConfigMethod.RELEASE_CONFIG -> {
            {
                holding(call.id()) {
                    // A candidate never settled goes back.
                    runCatching { context.pendingConfig().rollback(call.id()) }
                    release()
                } != null
            }
        }
        else -> return false
    }
    scope.launch(Dispatchers.IO) {
        val answer = runCatching { work() }
        withContext(Dispatchers.Main) {
            answer.fold(
                { result.success(it) },
                { result.error("config", it.message ?: it.javaClass.simpleName, null) },
            )
        }
    }
    return true
}
