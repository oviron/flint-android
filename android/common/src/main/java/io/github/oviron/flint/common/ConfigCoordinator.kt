package io.github.oviron.flint.common

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import java.io.File
import java.io.IOException

// How one config transaction ended. Every transaction gets exactly one.
sealed interface ConfigOutcome {
    // The core took it as [generation], the accepted config's now.
    data class Accepted(val generation: Long) : ConfigOutcome

    // The core said no: it runs what it ran, and the files hold that again.
    data class Refused(val reason: String) : ConfigOutcome

    // The ask never reached :remote: nothing changed.
    data object NotSent : ConfigOutcome

    // No answer to generation [op]: whether the core runs it is settled with
    // the core at the start of the next turn (ConfigCoordinator.turn).
    data class Unknown(val op: Long) : ConfigOutcome

    // Built on a generation that is not the accepted one any more ([generation]
    // is): nothing was asked, and the change is to be built again on it.
    data class Stale(val generation: Long) : ConfigOutcome

    // Generation [op] is still in doubt: the core did not answer the fence
    // either, and nothing is asked of it meanwhile.
    data class Unresolved(val op: Long) : ConfigOutcome
}

// How a turn asks the core under a generation; it tells the turn the claim
// the config leaves before the core gets it (Asking).
typealias ConfigAsk = suspend Asking.(generation: Long) -> CoreAnswer

// The one owner of what the core is asked to run and of what is kept for a
// start without the app (config.yaml and its accepted snapshot, PendingConfig).
// The app's applies, its hot updates, a start without the app and a network
// rule's switch are each one turn, taken one at a time: candidate, the core's
// answer, keep or put back and the outcome happen within it, and nothing of a
// turn is held across calls from another process or from Dart. A turn runs in
// a supervisor scope of its own under [scope], so a caller that goes away (an
// engine detached, a network change that cancels its job) does not cut it
// short, and a turn that fails (a full disk) fails alone.
//
// Every ask of the core carries a generation (PendingConfig.issueGeneration),
// which the core refuses at or below the one it runs: a late ask can never
// land over a newer config. One that went unanswered is settled at the start
// of the next turn with [fence]: the core is fenced at a newer generation, so
// the one in doubt can no longer land, and says which generation it runs; the
// candidate is then kept if that is it, or put back. A core that refuses an
// ask unread as stale holds a generation this side lost: the ask goes once
// more, numbered past it, and is never taken as a refusal of the config.
class ConfigCoordinator(
    private val config: PendingConfig,
    scope: CoroutineScope,
    private val record: (ports: Set<Int>) -> Unit = {},
    private val fence: suspend (generation: Long) -> Long?,
) {
    private val turns = CoroutineScope(scope.coroutineContext + SupervisorJob(scope.coroutineContext[Job]))
    private val mutex = Mutex()

    // Runs [block] as one turn, after what a dead process left and an apply in
    // doubt are settled.
    suspend fun <T> turn(block: suspend ConfigTurn.() -> T): T = turns.async {
        mutex.withLock {
            config.recover()
            ConfigTurn(settleDoubt()).block()
        }
    }.await()

    // The generation still in doubt after asking the core; null once known.
    // One that ran leaves the port claim an answer would have ([record]).
    private suspend fun settleDoubt(): Long? {
        val doubt = config.openUnknown() ?: config.unknownOp() ?: return null
        val applied = runCatching { fence(config.issueGeneration()) }.getOrNull() ?: return doubt
        val ran = applied == doubt
        val ports = config.unknownPorts()
        if (config.openId() == null && ran) config.stampAccepted(doubt)
        config.resolve(ran)
        if (ran) ports?.let(record)
        return null
    }

    // A turn's view of the accepted pair and the steps that change it.
    // [doubt]: a generation the core may run, not settled this turn.
    inner class ConfigTurn internal constructor(private val doubt: Long?) {
        // The accepted config's generation, which a change built on it names.
        val generation: Long
            get() = config.acceptedGeneration()

        val file: File
            get() = config.file

        fun accepted(): String? = config.readAccepted()

        fun acceptedYaml(): String? = config.file.takeIf { it.isFile }?.readText()

        fun appliedProfileId(): Long? = config.appliedProfileId()

        // The generation in doubt, if this turn could not settle it.
        val unknownOp: Long?
            get() = doubt

        // Puts the candidate [write] makes in place of config.yaml, journaled
        // with its generation, while [ask] has the core decide on it under that
        // generation, and keeps it with [snapshot] only when the core took it.
        // A failure to put it in place throws before anything is asked; one
        // while asking is taken as no answer.
        suspend fun tryCandidate(
            snapshot: String,
            write: (File) -> Unit,
            ask: ConfigAsk,
        ): ConfigOutcome {
            doubt?.let { return ConfigOutcome.Unresolved(it) }
            return candidate(config.issueGeneration(), snapshot, write, ask, again = true)
        }

        // [tryCandidate] as [generation]; [again]: one more ask past a
        // generation the core holds.
        private suspend fun candidate(
            generation: Long,
            snapshot: String,
            write: (File) -> Unit,
            ask: ConfigAsk,
            again: Boolean,
        ): ConfigOutcome {
            try {
                config.begin(generation, snapshot, write)
            } catch (e: IOException) {
                config.rollback(generation)
                throw e
            }
            // The claim it leaves goes in the journal before the core gets it.
            val asking = Asking { config.asking(generation, it) }
            return when (val answer = runCatching { asking.ask(generation) }.getOrDefault(CoreAnswer.None)) {
                CoreAnswer.Took -> ConfigOutcome.Accepted(generation).also { config.commit(generation) }
                is CoreAnswer.Refused -> ConfigOutcome.Refused(answer.reason).also { config.rollback(generation) }
                CoreAnswer.NotSent -> ConfigOutcome.NotSent.also { config.rollback(generation) }
                CoreAnswer.None -> ConfigOutcome.Unknown(generation).also { config.leaveUnknown(generation) }
                is CoreAnswer.Behind -> {
                    config.rollback(generation)
                    pastCore(answer, again) { candidate(it, snapshot, write, ask, again = false) }
                }
            }
        }

        // Has the core take the config in place as it is ([ask]), under a new
        // generation the accepted snapshot is stamped with once it does.
        suspend fun applyInPlace(ask: ConfigAsk): ConfigOutcome {
            doubt?.let { return ConfigOutcome.Unresolved(it) }
            return inPlace(config.issueGeneration(), ask, again = true)
        }

        private suspend fun inPlace(generation: Long, ask: ConfigAsk, again: Boolean): ConfigOutcome {
            var portsIfRan: Set<Int>? = null
            val asking = Asking { portsIfRan = it }
            return when (val answer = runCatching { asking.ask(generation) }.getOrDefault(CoreAnswer.None)) {
                CoreAnswer.Took -> ConfigOutcome.Accepted(generation).also { config.stampAccepted(generation) }
                is CoreAnswer.Refused -> ConfigOutcome.Refused(answer.reason)
                CoreAnswer.NotSent -> ConfigOutcome.NotSent
                CoreAnswer.None -> ConfigOutcome.Unknown(generation).also { config.markUnknown(generation, portsIfRan) }
                is CoreAnswer.Behind -> pastCore(answer, again) { inPlace(it, ask, again = false) }
            }
        }

        // The core refused the ask unread: it holds a generation at or above it
        // that this side lost (its counter and snapshot gone while the core
        // ran on). Nothing changed, so the ask goes once more ([retry]),
        // numbered past it; still behind, it is taken as never sent.
        private suspend fun pastCore(
            answer: CoreAnswer.Behind,
            again: Boolean,
            retry: suspend (generation: Long) -> ConfigOutcome,
        ): ConfigOutcome = if (again) retry(config.issueGeneration(after = answer.bound)) else ConfigOutcome.NotSent

        // A change of the running config ([ask], a hot update) built on
        // generation [base]: made only on that generation and while what runs
        // is known. The config it leaves ([write]) and its [snapshot] are
        // journaled before the core is asked, and kept once it takes it, as
        // its generation; without them (nothing accepted yet) the core is asked
        // alone.
        suspend fun changeOnTop(
            base: Long,
            snapshot: String?,
            write: ((File) -> Unit)?,
            ask: ConfigAsk,
        ): ConfigOutcome {
            doubt?.let { return ConfigOutcome.Unresolved(it) }
            if (base != generation) return ConfigOutcome.Stale(generation)
            if (snapshot != null && write != null) return tryCandidate(snapshot, write, ask)
            return applyInPlace(ask)
        }

        // A new version of the snapshot for the config in place (settings of
        // the app changed since it was accepted), made only on generation
        // [base]; with [onlyIfAbsent] (no base), only when none was accepted.
        fun writeAccepted(base: Long?, snapshot: String, onlyIfAbsent: Boolean = false): ConfigOutcome {
            if (base != null && base != generation) return ConfigOutcome.Stale(generation)
            config.writeAccepted(snapshot, onlyIfAbsent)
            return ConfigOutcome.Accepted(generation)
        }
    }
}
