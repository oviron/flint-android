package io.github.oviron.flint

import io.github.oviron.flint.common.ConfigCoordinator
import io.github.oviron.flint.common.ConfigOutcome
import io.github.oviron.flint.common.CoreAnswer
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.LocalPort
import io.github.oviron.flint.common.PortClaim
import io.github.oviron.flint.common.PortStart
import io.github.oviron.flint.common.RunCause
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.portStartOf
import io.github.oviron.flint.common.portStarts
import io.github.oviron.flint.common.tileRefreshesOnRefusedStart
import io.github.oviron.flint.networkrules.NetworkRulesController
import io.github.oviron.flint.service.models.VpnOptions
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

// A start without the app sets up the core itself before State starts the
// service: the staged or saved profile goes in, the port is claimed, the core
// is asked to take the config, and its port is checked. With the app, Dart
// does all of this, and State only starts the service.
internal object HeadlessStart {

    // The candidate, the core's answer and keep-or-put-back are one turn of
    // the coordinator, like the app's apply and the headless switch. True when
    // the start goes on; the caller puts PENDING back when it does not.
    suspend fun setUp(cause: RunCause, ticket: Long, restoring: Boolean, staged: Staged): Boolean =
        CoreApply.coordinator.turn { setUpInTurn(cause, ticket, restoring, staged) }

    private suspend fun ConfigCoordinator.ConfigTurn.setUpInTurn(
        cause: RunCause,
        ticket: Long,
        restoring: Boolean,
        staged: Staged,
    ): Boolean {
        val lifecycle = State.lifecycle
        if (lifecycle.isCancelled(ticket)) return false
        val app = GlobalState.application
        // Read once, in the turn: the state the start runs with is the
        // snapshot config.yaml goes with, and the staged profile's bundle the
        // mirror's as it is now. The core's picks, the consent and the tunnel
        // all come from this plan; nothing later reads State.sharedState for
        // this start, which the app may sync over meanwhile.
        val (plan, seed) = withContext(Dispatchers.IO) {
            planStart(app.filesDir, staged.profileId, NetworkRulesController::bundleOf) {
                app.sharedState
            } to app.seedGeoDatabases()
        }
        State.sharedState = plan.state
        if (seed.failed.isNotEmpty()) {
            RunToasts.geoSeedFailed(seed.failed)
            return false
        }
        var start: PortStart? = null
        val ask: suspend () -> CoreAnswer = ask@{
            // No port to start on (said already): the core is not asked.
            val claimed = claimPort(plan) ?: return@ask CoreAnswer.NotSent
            start = claimed
            Service.bind()
            State.syncState()
            RunToasts.starting(cause, restoring)
            val quick = CoreApply.quickSetup(app.filesDir, plan.state.setupParams)
            CoreApply.applier.apply(quick, PortClaim(claimed.at, claimed.ours))
        }
        // The staged profile's config is accepted with its apps, picks and name
        // once the core takes it.
        val candidate = plan.candidate
        val outcome = if (candidate == null) {
            applyInPlace(ask)
        } else {
            tryCandidate(gson.toJson(plan.snapshot()), { candidate.copyTo(it, overwrite = true) }, ask)
        }
        val claimed = start
        when {
            claimed == null || outcome == ConfigOutcome.NotSent -> GlobalState.log("quick setup: no start")
            // No answer: the start is over, and a quickSetup that still lands
            // must not leave the port of a config nobody starts open. The core
            // takes the stop after the apply it is still on.
            outcome is ConfigOutcome.Unknown -> {
                GlobalState.log("quick setup: no answer, no start")
                closeCoreListeners("quick-setup-unknown-${outcome.op}")
            }
            // Refused, the core opens no port and the tunnel does not start.
            outcome is ConfigOutcome.Refused -> RunToasts.refused(outcome.reason)
            // Stopped meanwhile: the port the core opened with the config closes.
            lifecycle.isCancelled(ticket) -> closeCoreListeners("start-cancelled")
            else -> {
                val options = plan.state.vpnOptions
                lifecycle.launch { startOnPort(claimed, ticket, cause, options) }
                return true
            }
        }
        return false
    }

    // «Port only» is its port: one another program holds is no start, said in a
    // toast as the tile says a start. Null for no start.
    private suspend fun claimPort(plan: StartPlan): PortStart? {
        val options = plan.state.vpnOptions ?: return PortStart.NONE
        // The port, LAN and bind address of the very config quickSetup loads.
        val claim = CoreApply.applier.claim(fallbackPort = options.port)
        return portStartOf(claim.at, claim.free, options.enable) ?: run {
            refusePort(claim.at.port)
            null
        }
    }

    // The core took the config: «Port only» runs only if the core answers on its port
    // (a bind the probe did not try, UDP or IPv6, may have failed); then the service
    // starts with the plan's [options].
    private suspend fun startOnPort(claim: PortStart, ticket: Long, cause: RunCause, options: VpnOptions?) {
        val answers = !claim.verify || claim.port <= 0 || withContext(Dispatchers.IO) {
            LocalPort.answers(claim.port, claim.at.lan, claim.at.bindAddress)
        }
        if (!portStarts(claim.verify, answers)) {
            CorePort.record(emptySet())
            refusePort(claim.port)
            State.settleRefusedStart(ticket, cause)
            return
        }
        State.startService(ticket, cause, pending = true, planned = options)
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
