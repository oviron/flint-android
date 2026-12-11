package io.github.oviron.flint

import io.github.oviron.flint.common.ConfigAsk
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
        val ask: ConfigAsk = ask@{ generation ->
            // No port to start on (said already): the core is not asked.
            val claimed = claimPort(plan) ?: return@ask CoreAnswer.NotSent
            // Asked again past a generation the core holds: one start, one toast.
            val first = start == null
            start = claimed
            Service.bind()
            State.syncState()
            if (first) RunToasts.starting(cause, restoring)
            val quick = CoreApply.quickSetup(app.filesDir, plan.state.setupParams, generation)
            CoreApply.applier.apply(quick, PortClaim(claimed.at, claimed.ours), this)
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
            // leaves no listeners running. The core takes the stop after the
            // apply it is still on; the port its config opens stays open.
            outcome is ConfigOutcome.Unknown -> {
                GlobalState.log("quick setup: no answer, no start")
                closeCoreListeners("quick-setup-unknown-${outcome.op}")
            }
            // Refused, the core keeps what it ran and the tunnel does not start.
            outcome is ConfigOutcome.Refused -> RunToasts.refused(outcome.reason)
            // Stopped meanwhile: the listeners stop, the port stays the core's.
            lifecycle.isCancelled(ticket) -> closeCoreListeners("start-cancelled")
            outcome is ConfigOutcome.Accepted -> {
                // The tunnel's options are the plan's, the port of the config
                // the core took included, while that config is still the one
                // accepted when the tunnel is established.
                val planned = Planned(plan.tunnelOptions(), outcome.generation)
                lifecycle.launch { startOnPort(claimed, ticket, cause, planned) }
                return true
            }
            else -> GlobalState.log("quick setup: no start")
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
    private suspend fun startOnPort(claim: PortStart, ticket: Long, cause: RunCause, planned: Planned) {
        val answers = !claim.verify || claim.port <= 0 || withContext(Dispatchers.IO) {
            LocalPort.answers(claim.port, claim.at.lan, claim.at.bindAddress)
        }
        if (!portStarts(claim.verify, answers)) {
            CorePort.record(emptySet())
            refusePort(claim.port)
            State.settleRefusedStart(ticket, cause)
            return
        }
        State.startService(ticket, cause, pending = true, planned = planned)
    }

    private fun refusePort(port: Int) {
        GlobalState.log("port $port is taken by another program")
        if (tileRefreshesOnRefusedStart()) TileService.refresh()
        RunToasts.portTaken(port)
    }
}

// What a start without the app planned to establish its tunnel with: the
// [options] of the config it applied as [generation].
internal data class Planned(val options: VpnOptions?, val generation: Long)

// A start without the app establishes its tunnel ([commit]) in a turn of the
// coordinator, so no apply lands between the check and the tunnel: with the
// options it planned while the config it applied is still the accepted one,
// else with the accepted config's, which the core runs now (the app applied
// another while Android's consent was up); with none, so no tunnel, while an
// apply is still in doubt. The turn is waited for before runLock is taken, so
// a stop meanwhile is not held up and cancels the start at once.
internal suspend fun establishPlanned(planned: Planned, commit: suspend (VpnOptions?) -> Unit) =
    CoreApply.coordinator.turn {
        val now = establishOptions(planned.options, planned.generation, generation, unknownOp) {
            GlobalState.application.sharedState.vpnOptions
        }
        if (now == null) GlobalState.log("start: the config it applied is in doubt, no tunnel")
        commit(now)
    }

// Stops the core's listeners, for a config it took that no start follows;
// [send] hands the core its action. stopListener closes only the TUN listener:
// the core keeps the port its config opened (listener.Cleanup), so the claim
// on it stays as it is.
suspend fun closeCoreListeners(
    id: String,
    send: suspend (action: String) -> Unit = { Service.invokeAction(it, null) },
) {
    send(gson.toJson(mapOf("id" to id, "method" to "stopListener", "data" to "")))
}
