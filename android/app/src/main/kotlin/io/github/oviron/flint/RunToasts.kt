package io.github.oviron.flint

import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.RunCause
import io.github.oviron.flint.common.shouldShowStartToast
import io.github.oviron.flint.common.shouldShowTileActionToast

// What a start or a stop without the app says in a toast, and when; the app
// says its own. The texts come from the app through the shared state.
internal object RunToasts {

    fun starting(cause: RunCause, restoring: Boolean) {
        val state = State.sharedState
        if (shouldShowStartToast(cause == RunCause.Tile, state.quickTileCollapsePanel, restoring)) show(state.startTip)
    }

    fun stopping(cause: RunCause) {
        val state = State.sharedState
        if (shouldShowTileActionToast(cause == RunCause.Tile, state.quickTileCollapsePanel)) show(state.stopTip)
    }

    fun portTaken(port: Int) = show(State.sharedState.portTakenTip.ifEmpty { "Port $port is taken" })

    // [failed]: each geo database that could not be put in place, with why.
    fun geoSeedFailed(failed: Map<String, String>) =
        show(State.sharedState.geoSeedFailedTip.ifEmpty { failed.values.first() })

    // Why the core refused the config.
    fun refused(reason: String) = show(reason)

    // Says why the tunnel did not start (the core could not open it, say): to
    // the app when it is there, else in a toast.
    fun startFailed(error: String) {
        GlobalState.log("start failed: $error")
        State.startFailureListener?.invoke(error) ?: show(error)
    }

    private fun show(text: String) = GlobalState.application.showToast(text)
}
