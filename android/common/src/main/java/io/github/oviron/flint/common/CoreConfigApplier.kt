package io.github.oviron.flint.common

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.TimeoutCancellationException
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import kotlin.coroutines.CoroutineContext

// How the core answered a config it was asked to apply.
sealed interface CoreAnswer {
    data object Took : CoreAnswer

    data class Refused(val reason: String) : CoreAnswer

    // The ask never reached :remote: the core runs what it ran.
    data object NotSent : CoreAnswer

    // No answer in time, or an ask that may have reached the core: what it runs
    // is not known.
    data object None : CoreAnswer
}

// Whether a call to :remote reached it.
enum class Delivery { SENT, NOT_SENT, UNKNOWN }

// A call that failed before a binder took it ([entered] false), or whose binder
// call threw, never reached :remote; one that timed out while the binder call
// was under way may have.
fun deliveryOf(result: Result<*>, entered: Boolean): Delivery = when {
    result.isSuccess -> Delivery.SENT
    entered && result.exceptionOrNull() is TimeoutCancellationException -> Delivery.UNKNOWN
    else -> Delivery.NOT_SENT
}

// One way to ask the core to apply config.yaml: [send] hands each reply to the
// callback it is given and says whether the ask reached :remote, and [refusal]
// reads a reply: null for a yes, else why not.
class CoreAsk(
    val name: String,
    val send: suspend (onReply: (String) -> Unit) -> Delivery,
    val refusal: (String) -> String?,
)

// Where the config about to be applied opens the core's port, and whether that
// port is free or ours already.
data class PortClaim(val at: CorePortAt, val free: Boolean)

// The ports our core holds (CorePort), and whether another is free to take.
interface CorePorts {
    fun owned(): Set<Int>

    fun record(ports: Set<Int>)

    suspend fun free(port: Int, lan: Boolean, bindAddress: String, tries: Int): Boolean =
        LocalPort.usable(port, lan, tries = tries, bindAddress = bindAddress)
}

// Claims the port, asks the core to apply config.yaml, records what port is
// ours after its answer, and repairs a yes that comes after it was given up on.
// The caller holds [lock] (ConfigApplyLock) around [claim] and [apply], with
// config.yaml as it should run; the repair takes it again.
class CoreConfigApplier(
    private val scope: CoroutineScope,
    private val readConfig: () -> String,
    private val ports: CorePorts,
    private val log: (String) -> Unit,
    private val lock: Mutex = ConfigApplyLock.mutex,
    private val io: CoroutineContext = Dispatchers.IO,
) {
    // The port config.yaml opens, tried unless our core holds it already
    // (CorePort). [fallbackPort] stands in for a file without one; [tries] gives a
    // program that holds the port a moment to let go of it.
    suspend fun claim(fallbackPort: Int = 0, tries: Int = 4): PortClaim = withContext(io) {
        val yaml = runCatching(readConfig).getOrDefault("")
        val at = corePortAt(yaml, fallbackPort)
        val free = at.port <= 0 ||
            mayListen(at.port, at.lan, ports.owned(), at.bindAddress) { port, lan ->
                ports.free(port, lan, at.bindAddress, tries)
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
        val text = when (ask.send { reply.complete(it) }) {
            Delivery.SENT -> withTimeoutOrNull(REPLY_TIMEOUT_MS) { reply.await() }
            Delivery.NOT_SENT -> {
                log("${ask.name}: not sent")
                return CoreAnswer.NotSent
            }
            // A binder call past its timeout may still have gone through.
            Delivery.UNKNOWN -> null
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
        claim?.let { portsAfterConfig(it.at.port, taken = !it.free, took = reason == null) }?.let(ports::record)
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

// Runs [step] under [lock], and when it does not go on, [settle]s within the
// same hold: a repair of a late yes waits for the lock, and must find the state
// the step leaves, not the one it was in.
suspend fun settleUnder(lock: Mutex, step: suspend () -> Boolean, settle: () -> Unit): Boolean =
    lock.withLock {
        var going = false
        try {
            going = step()
        } finally {
            if (!going) settle()
        }
        going
    }
