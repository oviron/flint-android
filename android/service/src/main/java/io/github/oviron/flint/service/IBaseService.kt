package io.github.oviron.flint.service

import io.github.oviron.flint.common.BroadcastAction
import io.github.oviron.flint.common.EXTRA_REVOKED
import io.github.oviron.flint.common.EXTRA_RUN_TIME
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.sendBroadcast
import kotlinx.coroutines.CancellationException

// The app hears only about transitions it did not ask for (always-on start, revoke):
// it already has the reply for the ones it did, and a late broadcast about those
// would undo whatever the user did next.
interface IBaseService {
    var destroyed: Boolean

    // Orders start, stop and revoke (RunGate).
    val gate: RunGate

    // Opens a run for a start; the service is live again if a stop left it.
    fun beginRun(): Long {
        destroyed = false
        return gate.open()
    }

    fun handleCreate() {
        destroyed = false
        GlobalState.log("Service create")
        if (!RemoteService.session.starting) BroadcastAction.SERVICE_CREATED.sendBroadcast()
    }

    // [revoked]: the app hears it as the person's off (RunCause.Revoke).
    fun handleDestroy(requested: Boolean = false, revoked: Boolean = false) {
        if (destroyed) return
        destroyed = true
        GlobalState.log("Service destroy")
        if (requested) return
        BroadcastAction.SERVICE_DESTROYED.sendBroadcast {
            putExtra(EXTRA_RUN_TIME, RemoteService.session.runTime)
            putExtra(EXTRA_REVOKED, revoked)
        }
    }

    // Null when it started, else why not.
    suspend fun start(): String?

    // Ends what the service runs: its modules, the tunnel, the service itself.
    // Called through the gate only, once per run.
    fun tearDown()

    // A stop the app asked for: it has its answer already. After a revoke the
    // app stops the service it still has bound; that finds it torn down.
    fun stop() {
        handleDestroy(requested = true)
        gate.close(::tearDown)
    }

    // The system took the tunnel away (another VPN started, or the person
    // tapped Disconnect in the VPN dialog): it goes at once, and the app hears
    // of it, as it did not ask. onRevoke comes on a binder thread; the gate
    // keeps it out of the middle of a start's step.
    fun revoke() {
        handleDestroy(revoked = true)
        gate.close(::tearDown)
    }
}

// A start as both services run it: null when [block] went through, else why
// not. A start that fails or is cancelled stops the service again.
internal inline fun IBaseService.startOrStop(block: () -> Unit): String? = try {
    block()
    null
} catch (e: CancellationException) {
    stop()
    throw e
} catch (e: Exception) {
    GlobalState.log("${javaClass.simpleName} start failed: $e")
    stop()
    e.message ?: e.javaClass.simpleName
}
