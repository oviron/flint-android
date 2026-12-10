package io.github.oviron.flint.common

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.async
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import java.io.File
import java.io.IOException

// How one config transaction ended. Every transaction gets exactly one.
sealed interface ConfigOutcome {
    // The core took it; [generation] names the accepted pair it left.
    data class Accepted(val generation: Long) : ConfigOutcome

    // The core said no: it runs what it ran, and the files hold that again.
    data class Refused(val reason: String) : ConfigOutcome

    // The ask never reached :remote: nothing changed.
    data object NotSent : ConfigOutcome

    // No answer: the files hold what ran before, and what the core runs is not
    // known since [op] until the core takes another config.
    data class Unknown(val op: Long) : ConfigOutcome

    // Built on a generation that is not the accepted one any more ([generation]
    // is): nothing was asked, and the change is to be built again on it.
    data class Stale(val generation: Long) : ConfigOutcome

    // What the core runs is not known since [op]: a change on top of the
    // accepted config is not made, an apply of a whole config is.
    data class Unresolved(val op: Long) : ConfigOutcome
}

// The one owner of what the core is asked to run and of what is kept for a
// start without the app (config.yaml and its accepted snapshot, PendingConfig).
// The app's applies, its hot updates, a start without the app and a network
// rule's switch are each one turn, taken one at a time: candidate, the core's
// answer, keep or put back and the outcome happen within it, and nothing of a
// turn is held across calls from another process or from Dart. A turn runs in
// [scope], so a caller that goes away (an engine detached, a network change
// that cancels its job) does not cut it short: its outcome is settled all the
// same, with the core's answer or as unknown.
//
// [generation] numbers the accepted pair in this process: a change built on it
// (a hot update, new settings) is made only while it is still the one in place.
// Each turn has an operation id ([ConfigTurn.op]); an apply that never got an
// answer leaves its id as the reason what runs is not known.
class ConfigCoordinator(
    private val config: PendingConfig,
    private val scope: CoroutineScope,
    private val clock: () -> Long = System::currentTimeMillis,
) {
    private val mutex = Mutex()
    private var lastOp = 0L

    // Distinct from any value a caller of another process lifetime saw.
    private var generation = clock()

    private fun nextOp(): Long = maxOf(clock(), lastOp + 1).also { lastOp = it }

    // Runs [block] as one turn, after what a dead process left is settled.
    suspend fun <T> turn(block: suspend ConfigTurn.() -> T): T = scope.async {
        mutex.withLock {
            if (config.recover()) generation++
            ConfigTurn(nextOp()).block()
        }
    }.await()

    // A turn's view of the accepted pair and the steps that change it.
    inner class ConfigTurn internal constructor(val op: Long) {
        val generation: Long
            get() = this@ConfigCoordinator.generation

        // The apply that left what the core runs not known; null when known.
        val unknownOp: Long?
            get() = config.unknownOp()

        val file: File
            get() = config.file

        fun accepted(): String? = config.readAccepted()

        fun acceptedYaml(): String? = config.file.takeIf { it.isFile }?.readText()

        fun appliedProfileId(): Long? = config.appliedProfileId()

        // Puts the candidate [write] makes in place of config.yaml while [ask]
        // has the core decide on it, and keeps it with [snapshot] only when the
        // core took it. A failure to put it in place throws before anything is
        // asked; one while asking is taken as no answer.
        suspend fun tryCandidate(snapshot: String, write: (File) -> Unit, ask: suspend () -> CoreAnswer): ConfigOutcome {
            try {
                config.begin(op, snapshot, write)
            } catch (e: IOException) {
                config.rollback(op)
                throw e
            }
            val answer = runCatching { ask() }.getOrDefault(CoreAnswer.None)
            return when (answer) {
                CoreAnswer.Took -> {
                    config.commit(op)
                    ConfigOutcome.Accepted(++this@ConfigCoordinator.generation)
                }
                is CoreAnswer.Refused -> ConfigOutcome.Refused(answer.reason).also { config.rollback(op) }
                CoreAnswer.NotSent -> ConfigOutcome.NotSent.also { config.rollback(op) }
                CoreAnswer.None -> ConfigOutcome.Unknown(op).also { config.rollback(op, unknown = true) }
            }
        }

        // Has the core take the accepted config as it is ([ask]): once it does,
        // what runs is known again.
        suspend fun applyInPlace(ask: suspend () -> CoreAnswer): ConfigOutcome =
            when (val answer = runCatching { ask() }.getOrDefault(CoreAnswer.None)) {
                CoreAnswer.Took -> ConfigOutcome.Accepted(generation).also { config.markKnown() }
                is CoreAnswer.Refused -> ConfigOutcome.Refused(answer.reason)
                CoreAnswer.NotSent -> ConfigOutcome.NotSent
                CoreAnswer.None -> ConfigOutcome.Unknown(op).also { config.markUnknown(op) }
            }

        // A change of the running config ([ask], a hot update) built on
        // generation [base]: made only on that generation and while what runs is
        // known. Once the core takes it, [write] makes the config it now runs
        // and [snapshot] goes with it, as the next generation; without them
        // (nothing accepted yet) nothing is kept.
        suspend fun changeOnTop(
            base: Long,
            snapshot: String?,
            write: ((File) -> Unit)?,
            ask: suspend () -> CoreAnswer,
        ): ConfigOutcome {
            config.unknownOp()?.let { return ConfigOutcome.Unresolved(it) }
            if (base != generation) return ConfigOutcome.Stale(generation)
            return when (val answer = runCatching { ask() }.getOrDefault(CoreAnswer.None)) {
                CoreAnswer.Took -> {
                    if (snapshot != null && write != null) {
                        config.write(op, snapshot, write)
                        this@ConfigCoordinator.generation++
                    }
                    ConfigOutcome.Accepted(generation)
                }
                is CoreAnswer.Refused -> ConfigOutcome.Refused(answer.reason)
                CoreAnswer.NotSent -> ConfigOutcome.NotSent
                CoreAnswer.None -> ConfigOutcome.Unknown(op).also { config.markUnknown(op) }
            }
        }

        // A new version of the snapshot for the config in place (settings of
        // the app changed since it was accepted), made only on generation
        // [base]; with [onlyIfAbsent] (no base), only when none was accepted.
        fun writeAccepted(base: Long?, snapshot: String, onlyIfAbsent: Boolean = false): ConfigOutcome {
            if (base != null && base != generation) return ConfigOutcome.Stale(generation)
            if (onlyIfAbsent && config.readAccepted() != null) return ConfigOutcome.Accepted(generation)
            config.writeAccepted(snapshot)
            return ConfigOutcome.Accepted(++this@ConfigCoordinator.generation)
        }
    }
}
