package io.github.oviron.flint.common

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull

// How the core answered a config it was asked to apply.
sealed interface CoreAnswer {
    data object Took : CoreAnswer

    data class Refused(val reason: String) : CoreAnswer

    // No answer in time, or the ask did not go through: what the core runs is
    // not known.
    data object None : CoreAnswer
}

// One way to ask the core to apply config.yaml: [send] hands each reply to the
// callback it is given, and [refusal] reads one: null for a yes, else why not.
class CoreAsk(
    val name: String,
    val send: suspend (onReply: (String) -> Unit) -> Result<Unit>,
    val refusal: (String) -> String?,
)

// Where the config about to be applied opens the core's port, and whether that
// port is free or ours already.
data class PortClaim(val at: CorePortAt, val free: Boolean)

// Claims the port, asks the core to apply config.yaml, records what port is
// ours after its answer, and repairs a yes that comes after it was given up on.
// The caller holds [lock] (ConfigApplyLock) around [claim] and [apply], with
// config.yaml as it should run; the repair takes it again.
class CoreConfigApplier(
    private val scope: CoroutineScope,
    private val readConfig: () -> String,
    private val ownedPorts: () -> Set<Int>,
    private val recordPorts: (Set<Int>) -> Unit,
    private val log: (String) -> Unit,
    private val portFree: suspend (port: Int, lan: Boolean, bindAddress: String, tries: Int) -> Boolean =
        { port, lan, bindAddress, tries -> LocalPort.usable(port, lan, tries = tries, bindAddress = bindAddress) },
    private val lock: Mutex = ConfigApplyLock.mutex,
) {
    // The port config.yaml opens, tried unless our core holds it already
    // (CorePort). [fallbackPort] stands in for a file without one; [tries] gives a
    // program that holds the port a moment to let go of it.
    suspend fun claim(fallbackPort: Int = 0, tries: Int = 4): PortClaim = withContext(Dispatchers.IO) {
        val yaml = runCatching(readConfig).getOrDefault("")
        val at = corePortAt(yaml, fallbackPort)
        val free = at.port <= 0 ||
            mayListen(at.port, at.lan, ownedPorts(), at.bindAddress) { port, lan ->
                portFree(port, lan, at.bindAddress, tries)
            }
        PortClaim(at, free)
    }

    // The core opens the port of a config it takes, the service on or off; with
    // [claim] the claim on it follows the answer (portsAfterConfig), without it
    // the caller keeps the claim. [repair] runs, under [lock], when the core says
    // yes after it was given up on: the caller has put back what ran, or starts
    // nothing, and the core runs a config nobody wants.
    suspend fun apply(ask: CoreAsk, claim: PortClaim?, repair: suspend () -> Unit): CoreAnswer {
        val reply = CompletableDeferred<String>()
        val sent = ask.send { reply.complete(it) }
        // The ask can fail after it went through (a binder call past its
        // timeout), so a reply may still come.
        val text = if (sent.isSuccess) {
            withTimeoutOrNull(REPLY_TIMEOUT_MS) { reply.await() }
        } else {
            log("${ask.name}: not sent: ${sent.exceptionOrNull()}")
            null
        }
        if (text == null) {
            log("${ask.name}: no answer")
            reply.invokeOnCompletion { error ->
                if (error == null && ask.refusal(reply.getCompleted()) == null) repairLate(ask.name, repair)
            }
            return CoreAnswer.None
        }
        val reason = ask.refusal(text)
        if (reason != null) log("${ask.name}: core did not take it: $reason")
        claim?.let { portsAfterConfig(it.at.port, taken = !it.free, took = reason == null) }?.let(recordPorts)
        return if (reason == null) CoreAnswer.Took else CoreAnswer.Refused(reason)
    }

    private fun repairLate(name: String, repair: suspend () -> Unit) {
        scope.launch {
            lock.withLock {
                log("$name: late yes")
                repair()
            }
        }
    }

    companion object {
        // The core may download a geo database while it parses the config (90 s each);
        // a core that never answers must not hold every later apply.
        const val REPLY_TIMEOUT_MS = 5 * 60_000L
    }
}
