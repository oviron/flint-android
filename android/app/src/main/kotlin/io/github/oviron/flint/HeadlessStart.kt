package io.github.oviron.flint

import io.github.oviron.flint.common.ConfigApplyLock
import io.github.oviron.flint.common.CoreAnswer
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.LocalPort
import io.github.oviron.flint.common.PortClaim
import io.github.oviron.flint.common.PortStart
import io.github.oviron.flint.common.RunCause
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.portStartOf
import io.github.oviron.flint.common.settleUnder
import io.github.oviron.flint.common.portStarts
import io.github.oviron.flint.common.tileRefreshesOnRefusedStart
import io.github.oviron.flint.common.trying
import io.github.oviron.flint.networkrules.NetworkRulesController
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

// A start without the app sets up the core itself before State starts the
// service: the staged or saved profile goes in, the port is claimed, the core
// is asked to take the config, and its port is checked. With the app, Dart
// does all of this, and State only starts the service.
internal object HeadlessStart {

    // Counts headless setups, so a late answer to one is told from a newer start.
    private var setupGeneration = 0L

    // The candidate, the core's answer and keep-or-put-back are one step with the
    // app's apply and the headless switch. True when the start goes on; when it
    // does not, PENDING goes back within the same step, so the repair of a late
    // yes finds the start over and closes the port it opened.
    suspend fun setUp(cause: RunCause, ticket: Long, restoring: Boolean, staged: Staged): Boolean =
        settleUnder(ConfigApplyLock.mutex, { setupLocked(cause, ticket, restoring, staged) }) {
            State.settleRefusedStart(ticket, cause)
        }

    private suspend fun setupLocked(cause: RunCause, ticket: Long, restoring: Boolean, staged: Staged): Boolean {
        val lifecycle = State.lifecycle
        if (lifecycle.isCancelled(ticket)) return false
        val generation = ++setupGeneration
        val app = GlobalState.application
        val config = app.pendingConfig()
        // Recovered first, under the lock: the state the start runs with is read
        // from the snapshot config.yaml goes with, and the staged profile's
        // bundle from the mirror as it is now.
        val (plan, seed) = withContext(Dispatchers.IO) {
            planStart(config, app.filesDir, staged.profileId, NetworkRulesController::bundleOf) {
                app.sharedState
            } to app.seedGeoDatabases()
        }
        State.sharedState = plan.state
        if (seed.failed.isNotEmpty()) {
            RunToasts.geoSeedFailed(seed.failed)
            return false
        }
        val candidate = plan.candidate
        // The staged profile's config is accepted with its apps, picks and name
        // once the core takes it.
        val snapshot = gson.toJson(plan.snapshot())
        val outcome = config.trying(ConfigApplyLock.nextId(), candidate, snapshot, {
            claimPort()?.let { start ->
                Service.bind()
                State.syncState()
                RunToasts.starting(cause, restoring)
                // The staged picks (the bundle read under the lock) over the shared
                // state as it is now: the app, opened meanwhile, may have synced its
                // own over them.
                val ask = CoreApply.quickSetup(app.filesDir, withStaged(State.sharedState, plan.staged).setupParams)
                start to CoreApply.applier.apply(ask, PortClaim(start.at, start.ours)) {
                    // A late yes opened the port of a config nobody starts. Only if no
                    // start came since and nothing runs: a newer one owns the port.
                    if (setupGeneration == generation && State.runState == RunState.STOP) {
                        closeCoreListeners("late-quick-setup")
                    }
                }
            }
        }, took = { it?.second == CoreAnswer.Took }, unanswered = { it?.second == CoreAnswer.None })
        val answer = outcome?.second
        when {
            // No port to start on (said already), no core to ask, or no answer in time.
            outcome == null || answer == CoreAnswer.None || answer == CoreAnswer.NotSent ->
                GlobalState.log("quick setup: no start")
            // Refused, the core opens no port and the tunnel does not start.
            answer is CoreAnswer.Refused -> RunToasts.refused(answer.reason)
            // Stopped meanwhile: the port the core opened with the config closes.
            lifecycle.isCancelled(ticket) -> closeCoreListeners("start-cancelled")
            else -> {
                lifecycle.launch { startOnPort(outcome.first, ticket, cause, plan.staged) }
                return true
            }
        }
        return false
    }

    // «Port only» is its port: one another program holds is no start, said in a
    // toast as the tile says a start. Null for no start.
    private suspend fun claimPort(): PortStart? {
        val options = State.sharedState.vpnOptions ?: return PortStart.NONE
        // The port, LAN and bind address of the very config quickSetup loads.
        val claim = CoreApply.applier.claim(fallbackPort = options.port)
        return portStartOf(claim.at, claim.free, options.enable) ?: run {
            refusePort(claim.at.port)
            null
        }
    }

    // The core took the config: «Port only» runs only if the core answers on its port
    // (a bind the probe did not try, UDP or IPv6, may have failed); then the service
    // starts.
    private suspend fun startOnPort(claim: PortStart, ticket: Long, cause: RunCause, staged: Staged) {
        val answers = !claim.verify || claim.port <= 0 || withContext(Dispatchers.IO) {
            LocalPort.answers(claim.port, claim.at.lan, claim.at.bindAddress)
        }
        if (!portStarts(claim.verify, answers)) {
            CorePort.record(emptySet())
            refusePort(claim.port)
            State.settleRefusedStart(ticket, cause)
            return
        }
        State.startService(ticket, cause, pending = true, staged = staged)
    }

    private fun refusePort(port: Int) {
        GlobalState.log("port $port is taken by another program")
        if (tileRefreshesOnRefusedStart()) TileService.refresh()
        RunToasts.portTaken(port)
    }
}

// Closes the core's listeners, for a config it took that no start follows.
suspend fun closeCoreListeners(id: String) {
    CorePort.record(emptySet())
    Service.invokeAction(gson.toJson(mapOf("id" to id, "method" to "stopListener", "data" to "")), null)
}
