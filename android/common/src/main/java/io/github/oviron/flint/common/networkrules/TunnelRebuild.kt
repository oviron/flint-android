package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.RunCause
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.withContext

// What a rebuild of the tunnel needs of the run-state machine.
interface RebuildTarget {
    // Up, and run without the app: only such a tunnel is rebuilt here.
    fun isUpWithoutApp(): Boolean

    suspend fun stop(cause: RunCause)

    // True once the tunnel is down; false when it did not stop in [timeoutMs].
    suspend fun awaitStopped(timeoutMs: Long): Boolean

    // Starts it again, without a start toast: it was on and stays on.
    suspend fun start(cause: RunCause)
}

enum class Rebuild { LEFT, NOT_STOPPED, SUPERSEDED, RESTARTED }

// A running tunnel keeps the apps it was built with, so a profile with other
// apps needs a new one: stop, then start as a start without the app does. Both
// are the engine's [cause], so neither reads as a toggle by hand. [proceed]
// stages the profile once the tunnel is down, or says no when a newer decision
// came meanwhile. Once the stop is asked, the start follows whatever cancels the
// caller, or the VPN the rule wants on would stay off.
suspend fun rebuildTunnel(
    target: RebuildTarget,
    cause: RunCause.Engine,
    stopTimeoutMs: Long,
    proceed: () -> Boolean,
): Rebuild = withContext(NonCancellable) {
    when {
        // Off already, by hand say: the rule does not turn it back on here.
        !target.isUpWithoutApp() -> Rebuild.LEFT
        else -> {
            target.stop(cause)
            when {
                !target.awaitStopped(stopTimeoutMs) -> Rebuild.NOT_STOPPED
                !proceed() -> Rebuild.SUPERSEDED
                else -> {
                    target.start(cause)
                    Rebuild.RESTARTED
                }
            }
        }
    }
}
