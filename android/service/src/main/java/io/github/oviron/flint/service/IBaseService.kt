package io.github.oviron.flint.service

import io.github.oviron.flint.common.BroadcastAction
import io.github.oviron.flint.common.EXTRA_RUN_TIME
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.sendBroadcast

// The app hears only about transitions it did not ask for (always-on start, revoke):
// it already has the reply for the ones it did, and a late broadcast about those
// would undo whatever the user did next.
interface IBaseService {
    var destroyed: Boolean

    fun handleCreate() {
        destroyed = false
        GlobalState.log("Service create")
        if (!State.starting) BroadcastAction.SERVICE_CREATED.sendBroadcast()
    }

    fun handleDestroy(requested: Boolean = false) {
        if (destroyed) return
        destroyed = true
        GlobalState.log("Service destroy")
        if (requested) return
        BroadcastAction.SERVICE_DESTROYED.sendBroadcast {
            putExtra(EXTRA_RUN_TIME, State.runTime)
        }
    }

    // Null when it started, else why not.
    suspend fun start(): String?

    fun stop()
}
