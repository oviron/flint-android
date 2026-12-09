package io.github.oviron.flint.plugins

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel.Result
import io.github.oviron.flint.common.ConfigApplyLock
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.saveAppliedProfileId
import io.github.oviron.flint.seedGeoDatabases
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

// Mirrored in lib/plugins/method_names.dart (AppMethod).
private object ConfigMethod {
    const val SEED_GEO_DATABASES = "seedGeoDatabases"
    const val BEGIN_CONFIG_APPLY = "beginConfigApply"
    const val END_CONFIG_APPLY = "endConfigApply"
    const val WRITE_START_CONFIG = "writeStartConfig"
}

// The owner of ConfigApplyLock while the app's apply holds it across calls.
private val dartHold = Any()

private fun pendingConfig(context: Context) = PendingConfig(context.filesDir)

// An engine that goes away mid-apply never said what the core answered: its
// candidate goes and the lock is free again.
fun releaseDartConfigHold() {
    if (!ConfigApplyLock.mutex.holdsLock(dartHold)) return
    runCatching { pendingConfig(GlobalState.application).rollback() }
    ConfigApplyLock.mutex.unlock(dartHold)
}

// The geo seed and the app's side of the apply protocol (PendingConfig): the
// candidate config, then the core's answer, then keep or put back with the
// applied profile, under the lock the headless switch and a start without the
// app take too. False for any other call.
fun handleConfigCall(context: Context, scope: CoroutineScope, call: MethodCall, result: Result): Boolean {
    val work: suspend () -> Any? = when (call.method) {
        ConfigMethod.SEED_GEO_DATABASES -> {
            {
                val seed = context.seedGeoDatabases()
                mapOf("seeded" to seed.seeded, "failed" to seed.failed)
            }
        }
        ConfigMethod.BEGIN_CONFIG_APPLY -> {
            {
                ConfigApplyLock.mutex.lock(dartHold)
                try {
                    val yaml = call.arguments<String>().orEmpty()
                    pendingConfig(context).begin { it.writeText(yaml) }
                } catch (e: Exception) {
                    ConfigApplyLock.mutex.unlock(dartHold)
                    throw e
                }
                true
            }
        }
        ConfigMethod.END_CONFIG_APPLY -> {
            {
                try {
                    val config = pendingConfig(context)
                    if (call.argument<Boolean>("keep") == true) config.commit() else config.rollback()
                    if (call.argument<Boolean>("setApplied") == true) {
                        GlobalState.application.saveAppliedProfileId(call.argument<Number>("applied")?.toLong())
                    }
                } finally {
                    if (ConfigApplyLock.mutex.holdsLock(dartHold)) ConfigApplyLock.mutex.unlock(dartHold)
                }
                true
            }
        }
        ConfigMethod.WRITE_START_CONFIG -> {
            {
                val yaml = call.arguments<String>().orEmpty()
                ConfigApplyLock.mutex.lock()
                try {
                    pendingConfig(context).write { it.writeText(yaml) }
                } finally {
                    ConfigApplyLock.mutex.unlock()
                }
                true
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
