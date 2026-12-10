package io.github.oviron.flint.service

import io.github.oviron.flint.common.BroadcastAction
import io.github.oviron.flint.common.EXTRA_RUN_TIME
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.sendBroadcast
import kotlinx.coroutines.CancellationException

// The app hears only about transitions it did not ask for (always-on start, revoke):
// it already has the reply for the ones it did, and a late broadcast about those
// would undo whatever the user did next.
interface IBaseService {
    var destroyed: Boolean

    fun handleCreate() {
        destroyed = false
        GlobalState.log("Service create")
        if (!RemoteService.session.starting) BroadcastAction.SERVICE_CREATED.sendBroadcast()
    }

    fun handleDestroy(requested: Boolean = false) {
        if (destroyed) return
        destroyed = true
        GlobalState.log("Service destroy")
        if (requested) return
        BroadcastAction.SERVICE_DESTROYED.sendBroadcast {
            putExtra(EXTRA_RUN_TIME, RemoteService.session.runTime)
        }
    }

    // Null when it started, else why not.
    suspend fun start(): String?

    // Ends what the service runs: its modules, the tunnel, the service itself.
    fun tearDown()

    // A stop the app asked for: it has its answer already.
    fun stop() {
        handleDestroy(requested = true)
        tearDown()
    }

    // The system took the tunnel away (another VPN started, or the person
    // tapped Disconnect in the VPN dialog): it goes at once, and the app hears
    // of it, as it did not ask.
    fun revoke() {
        handleDestroy()
        tearDown()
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
