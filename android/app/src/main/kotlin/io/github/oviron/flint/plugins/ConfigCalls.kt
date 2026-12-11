package io.github.oviron.flint.plugins

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel.Result
import io.github.oviron.flint.CoreApply
import io.github.oviron.flint.common.ConfigCoordinator
import io.github.oviron.flint.common.ConfigOutcome
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.common.SyncedDisk
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.refusalMessage
import io.github.oviron.flint.common.runCatchingCancellable
import io.github.oviron.flint.models.AcceptedSnapshot
import io.github.oviron.flint.seedGeoDatabases
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File

// Mirrored in lib/plugins/method_names.dart (AppMethod).
private object ConfigMethod {
    const val SEED_GEO_DATABASES = "seedGeoDatabases"
    const val APPLY_CONFIG = "applyConfig"
    const val UPDATE_CONFIG = "updateConfig"
    const val READ_ACCEPTED = "readAccepted"
    const val WRITE_ACCEPTED = "writeAccepted"
    const val PRUNE_BUNDLES = "pruneNetworkRulesBundles"
    const val SYNC_FILES = "syncFiles"
}

// The accepted snapshot Dart sends, checked to read as one before it is kept:
// a start without the app reads it whole.
private fun MethodCall.snapshot(): String {
    val snapshot = argument<String>("snapshot").orEmpty()
    gson.fromJson(snapshot, AcceptedSnapshot::class.java) ?: throw IllegalArgumentException("no snapshot")
    return snapshot
}

private fun MethodCall.long(name: String): Long? = argument<Number>(name)?.toLong()

// The claim the app's hot update leaves should the core take it (lib/core/port_gate.dart).
private fun MethodCall.portsIfRan(): Set<Int>? = argument<List<Number>>("portsIfRan")?.map { it.toInt() }?.toSet()

// The outcome as Dart reads it (lib/plugins/config_transactions.dart).
private fun ConfigOutcome.toMap(previousProfileId: Long? = null, taken: Boolean? = null): Map<String, Any?> = when (this) {
    is ConfigOutcome.Accepted -> mapOf("outcome" to "accepted", "generation" to generation)
    is ConfigOutcome.Refused -> mapOf("outcome" to "refused", "reason" to refusalMessage(reason))
    ConfigOutcome.NotSent -> mapOf("outcome" to "notSent")
    is ConfigOutcome.Unknown -> mapOf("outcome" to "unknown", "op" to op)
    is ConfigOutcome.Stale -> mapOf("outcome" to "stale", "generation" to generation)
    is ConfigOutcome.Unresolved -> mapOf("outcome" to "unresolved", "op" to op)
} + ("previousProfileId" to previousProfileId) + ("taken" to taken)

// The app's side of the config: each call is one whole transaction, a turn of
// the coordinator, answered with its outcome. Nothing is held between calls,
// so an engine that goes in the middle of one leaves no lock behind, and the
// turn still settles. The geo seed and the file sync are not transactions.
// False for any other call.
fun handleConfigCall(context: Context, scope: CoroutineScope, call: MethodCall, result: Result): Boolean {
    val coordinator = CoreApply.coordinator
    val work: suspend () -> Any? = when (call.method) {
        ConfigMethod.SEED_GEO_DATABASES -> {
            {
                val seed = context.seedGeoDatabases()
                mapOf("seeded" to seed.seeded, "failed" to seed.failed)
            }
        }
        ConfigMethod.APPLY_CONFIG -> { { applyConfig(coordinator, call) } }
        ConfigMethod.UPDATE_CONFIG -> { { updateConfig(coordinator, call) } }
        ConfigMethod.READ_ACCEPTED -> {
            {
                coordinator.turn {
                    mapOf(
                        "generation" to generation,
                        "yaml" to acceptedYaml(),
                        "snapshot" to accepted(),
                        "unknownOp" to unknownOp,
                    )
                }
            }
        }
        ConfigMethod.WRITE_ACCEPTED -> {
            {
                val snapshot = call.snapshot()
                val onlyIfAbsent = call.argument<Boolean>("onlyIfAbsent") == true
                coordinator.turn { writeAccepted(call.long("base"), snapshot, onlyIfAbsent).toMap() }
            }
        }
        ConfigMethod.PRUNE_BUNDLES -> {
            {
                val keep = call.argument<List<String>>("keep").orEmpty().toSet()
                coordinator.turn { SharedFiles.pruneNetworkRulesBundles(context.filesDir, keep) }
                null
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
        else -> return false
    }
    scope.launch(Dispatchers.IO) {
        val answer = runCatchingCancellable { work() }
        withContext(Dispatchers.Main) {
            answer.fold(
                { result.success(it) },
                { result.error("config", it.message ?: it.javaClass.simpleName, null) },
            )
        }
    }
    return true
}

// A profile's config built by the app: in place of config.yaml while the
// core decides, kept with its snapshot once it takes it. [setup] is the JSON
// of the picks and test URL the core applies it with. The port it opens is
// tried here, in the turn: after an apply in doubt is settled, so a port our
// core holds counts as ours, and with the candidate in place. The claim on it
// is kept here alone; Dart hears whether another program holds it.
private suspend fun applyConfig(coordinator: ConfigCoordinator, call: MethodCall): Map<String, Any?> {
    val yaml = call.argument<String>("yaml").orEmpty()
    val snapshot = call.snapshot()
    val setup = call.argument<String>("setup").orEmpty()
    return coordinator.turn {
        val previous = appliedProfileId()
        // Null when no port was tried: an apply in doubt asks nothing.
        var taken: Boolean? = null
        val outcome = tryCandidate(snapshot, { it.writeText(yaml) }) { generation ->
            val claim = CoreApply.applier.claim(tries = 1)
            taken = !claim.free
            CoreApply.applier.apply(CoreApply.action("app-$generation", "setupConfig", setup, generation), claim, this)
        }
        outcome.toMap(previousProfileId = previous, taken = taken)
    }
}

// A hot update built on generation [base]: the core takes [params] (the JSON
// of UpdateParams), and the config it then runs ([yaml], derived by the app
// from the accepted one it read) is kept with [snapshot].
private suspend fun updateConfig(coordinator: ConfigCoordinator, call: MethodCall): Map<String, Any?> {
    val base = call.long("base") ?: -1L
    val params = call.argument<String>("params").orEmpty()
    val yaml = call.argument<String>("yaml")
    val snapshot = call.argument<String>("snapshot")?.let { call.snapshot() }
    val portsIfRan = call.portsIfRan()
    return coordinator.turn {
        changeOnTop(base, snapshot, yaml?.let { text -> { file: File -> file.writeText(text) } }) { generation ->
            sending(portsIfRan)
            CoreApply.applier.apply(CoreApply.action("app-$generation", "updateConfig", params, generation), claim = null)
        }.toMap()
    }
}
