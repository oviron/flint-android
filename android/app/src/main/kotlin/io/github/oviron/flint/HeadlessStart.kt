package io.github.oviron.flint

import io.github.oviron.flint.common.ConfigApplyLock
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.LocalPort
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.common.PortStart
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.common.corePortAt
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.mayListen
import io.github.oviron.flint.common.portStartOf
import io.github.oviron.flint.common.portStarts
import io.github.oviron.flint.common.portsAfter
import io.github.oviron.flint.common.quickSetupRefusal
import io.github.oviron.flint.common.tileRefreshesOnRefusedStart
import io.github.oviron.flint.common.trying
import io.github.oviron.flint.models.SetupParams
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.io.File

// The core may download a geo database while it parses the config (90 s each).
private const val QUICK_SETUP_TIMEOUT_MS = 5 * 60_000L

// A start without the app sets up the core itself before State starts the
// service: the staged or saved profile goes in, the port is claimed, the core
// is asked to take the config, and its port is checked. With the app, Dart
// does all of this, and State only starts the service.
internal object HeadlessStart {

    // Counts headless setups, so a late answer to one is told from a newer start.
    private var setupGeneration = 0L

    // The candidate, the core's answer and keep-or-put-back are one step with the
    // app's apply and the headless switch. True when the start goes on.
    suspend fun setUp(fromTile: Boolean, ticket: Long, restoring: Boolean, staged: Staged): Boolean =
        ConfigApplyLock.mutex.withLock { setupLocked(fromTile, ticket, restoring, staged) }

    private suspend fun setupLocked(fromTile: Boolean, ticket: Long, restoring: Boolean, staged: Staged): Boolean {
        val lifecycle = State.lifecycle
        if (lifecycle.isCancelled(ticket)) return false
        val generation = ++setupGeneration
        val app = GlobalState.application
        val config = app.pendingConfig()
        val seed = withContext(Dispatchers.IO) {
            config.recover()
            app.seedGeoDatabases()
        }
        if (seed.failed.isNotEmpty()) {
            RunToasts.geoSeedFailed(seed.failed)
            return false
        }
        val stagedId = staged.profileId
        val candidate = stagedId?.let { SharedFiles.networkRulesCacheFile(app.filesDir, it) }?.takeIf { it.isFile }
        val answer = config.trying(ConfigApplyLock.nextId(), candidate, stagedId, {
            claimPort()?.let { claim ->
                Service.bind()
                State.syncState()
                RunToasts.starting(fromTile, restoring)
                val selected = staged.selectedMap
                awaitQuickSetup(app.filesDir, State.sharedState.setupParams, selected) {
                    // Only if no start came since and nothing runs: a newer one owns the port.
                    State.request {
                        ConfigApplyLock.mutex.withLock {
                            if (setupGeneration == generation && State.runStateFlow.value == RunState.STOP) {
                                closeCoreListeners("late-quick-setup")
                            }
                        }
                    }
                }?.let { Triple(it.isEmpty(), claim, it) }
            }
        }) { it?.first == true }
        // The core runs the staged profile now, tunnel or not: what a later start
        // without the app reads goes with it, its apps and picks with its config.
        if (candidate != null && answer?.first == true && State.flutterEngine == null) {
            app.saveSharedState(State.sharedState)
        }
        when {
            // No port to start on (said already), or no answer in time.
            answer == null -> GlobalState.log("quick setup: no start")
            !answer.first -> {
                // Refused, the core opens no port and the tunnel does not start.
                CorePort.record(emptySet())
                RunToasts.refused(answer.third)
            }
            // Stopped meanwhile: the port the core opened with the config closes.
            lifecycle.isCancelled(ticket) -> closeCoreListeners("start-cancelled")
            else -> {
                lifecycle.launch { startOnPort(answer.second, ticket) }
                return true
            }
        }
        return false
    }

    // The core opens its port with the config, so the port is tried first unless our
    // core holds it already (CorePort). «Port only» is its port: one another program
    // holds is no start, said in a toast as the tile says a start. With the VPN the port
    // is a side door: the start goes on, and the port is not taken as ours.
    // Null for no start.
    private suspend fun claimPort(): PortStart? {
        val options = State.sharedState.vpnOptions ?: return PortStart.NONE
        val (free, at) = withContext(Dispatchers.IO) {
            // The port, LAN and bind address of the very config quickSetup loads.
            val yaml = runCatching {
                File(GlobalState.application.filesDir, PendingConfig.NAME).readText()
            }.getOrDefault("")
            val at = corePortAt(yaml, fallbackPort = options.port)
            mayListen(at.port, at.lan, CorePort.owned(), at.bindAddress) to at
        }
        return portStartOf(at, free, options.enable) ?: run {
            refusePort(at.port)
            null
        }
    }

    // The core took the config: «Port only» runs only if the core answers on its port
    // (a bind the probe did not try, UDP or IPv6, may have failed); then the port is
    // ours if it was free, and the service starts.
    private suspend fun startOnPort(claim: PortStart, ticket: Long) {
        val answers = !claim.verify || claim.port <= 0 || withContext(Dispatchers.IO) {
            LocalPort.answers(claim.port, claim.at.lan, claim.at.bindAddress)
        }
        if (!portStarts(claim.verify, answers)) {
            CorePort.record(emptySet())
            refusePort(claim.port)
            State.settleRefusedStart()
            return
        }
        CorePort.record(portsAfter(claim.port, taken = !claim.ours))
        State.startService(ticket, pending = true)
    }

    private fun refusePort(port: Int) {
        GlobalState.log("port $port is taken by another program")
        if (tileRefreshesOnRefusedStart()) TileService.refresh()
        RunToasts.portTaken(port)
    }
}

// Inits the core with config.yaml in [home] and waits for its answer: '' when it
// took the config, else why not; null without an answer in time. [selected], a
// staged headless start's picks, stands in for the saved ones.
private suspend fun awaitQuickSetup(
    home: File,
    params: SetupParams?,
    selected: Map<String, String>?,
    onLateYes: () -> Unit,
): String? {
    val initParams = mapOf("home-dir" to home.path, "version" to android.os.Build.VERSION.SDK_INT)
    val effective = if (selected != null && params != null) params.copy(selectedMap = selected) else params
    val reply = CompletableDeferred<String>()
    Service.quickSetup(
        gson.toJson(initParams),
        gson.toJson(effective),
        onStarted = null,
        onResult = { reply.complete(it) },
    )
    return withTimeoutOrNull(QUICK_SETUP_TIMEOUT_MS) { reply.await() } ?: run {
        // Given up on: a late yes opened the port of a config nobody starts.
        reply.invokeOnCompletion { if (quickSetupRefusal(reply.getCompleted()) == null) onLateYes() }
        null
    }
}

// Closes the core's listeners, for a config it took that no start follows.
suspend fun closeCoreListeners(id: String) {
    CorePort.record(emptySet())
    Service.invokeAction(gson.toJson(mapOf("id" to id, "method" to "stopListener", "data" to "")), null)
}
