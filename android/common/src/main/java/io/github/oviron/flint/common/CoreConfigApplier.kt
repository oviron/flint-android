package io.github.oviron.flint.common

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.TimeoutCancellationException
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

    // Refused unread: the core runs, or is fenced at, generation [bound], at or
    // above the ask's. Not a verdict on the config; nothing changed.
    data class Behind(val bound: Long) : CoreAnswer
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
data class PortClaim(val at: CorePortAt, val free: Boolean) {
    // The claim once the core took the config: the port, unless another
    // program holds it.
    val portsIfRan: Set<Int>
        get() = portsAfter(at.port, taken = !free)
}

// What an ask tells its turn before the core gets it: the port claim the
// config leaves should the core take it ([PortClaim.portsIfRan], or the app's
// own), null when nothing would change it. The turn keeps it with the apply,
// so one in doubt that turns out to have run leaves that claim.
fun interface Asking {
    fun sending(portsIfRan: Set<Int>?)
}

// The ports our core holds (CorePort), and whether another is free to take.
interface CorePorts {
    fun owned(): Set<Int>

    fun record(ports: Set<Int>)

    suspend fun free(port: Int, lan: Boolean, bindAddress: String, tries: Int): Boolean =
        LocalPort.usable(port, lan, tries = tries, bindAddress = bindAddress)
}

// Claims the port, asks the core to apply config.yaml or a change of it, and
// records what port is ours after its answer. A caller does both within one
// turn of [ConfigCoordinator], with config.yaml as it should run. An answer
// that comes after it was given up on changes nothing: the turn settled the
// ask as unknown, and only a later apply the core takes makes what runs known.
class CoreConfigApplier(
    private val readConfig: () -> String,
    private val ports: CorePorts,
    private val log: (String) -> Unit,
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
    // [claim] the claim follows a yes (portsIfRan), told to [asking] before the
    // core gets it; without it the caller keeps the claim. Any other answer
    // leaves the claim as it is: a refused config changes nothing that runs,
    // and the core keeps the config it ran and its port, or holds none when it
    // ran none.
    suspend fun apply(ask: CoreAsk, claim: PortClaim?, asking: Asking? = null): CoreAnswer {
        claim?.let { asking?.sending(it.portsIfRan) }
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
            return CoreAnswer.None
        }
        val reason = ask.refusal(text)
        reason?.let(::staleBound)?.let { bound ->
            log("${ask.name}: the core is at generation $bound already")
            return CoreAnswer.Behind(bound)
        }
        if (reason != null) log("${ask.name}: core did not take it: $reason")
        if (reason == null) claim?.let { ports.record(it.portsIfRan) }
        return if (reason == null) CoreAnswer.Took else CoreAnswer.Refused(reason)
    }

    companion object {
        // The core may download a geo database while it parses the config (90 s each);
        // a core that never answers must not hold every later apply.
        const val REPLY_TIMEOUT_MS = 5 * 60_000L
    }
}
