package io.github.oviron.flint.networkrules

import io.github.oviron.flint.CorePort
import io.github.oviron.flint.RunState
import io.github.oviron.flint.Service
import io.github.oviron.flint.Staged
import io.github.oviron.flint.StagedStart
import io.github.oviron.flint.State
import io.github.oviron.flint.appliedProfileId
import io.github.oviron.flint.common.ConfigApplyLock
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.LocalPort
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.common.allowLanOf
import io.github.oviron.flint.common.bindAddressOf
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.mayListen
import io.github.oviron.flint.common.mixedPortOf
import io.github.oviron.flint.common.networkrules.NetworkDecision
import io.github.oviron.flint.common.networkrules.NetworkResolution
import io.github.oviron.flint.common.networkrules.switchWithFallback
import io.github.oviron.flint.common.portsAfterConfig
import io.github.oviron.flint.common.setupConfigTook
import io.github.oviron.flint.parseAccessControl
import io.github.oviron.flint.pendingConfig
import io.github.oviron.flint.sameTunnelApps
import io.github.oviron.flint.saveAppliedProfileId
import io.github.oviron.flint.supersedesRebuild
import io.github.oviron.flint.tunnelAccessControl
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.io.File
import java.util.concurrent.atomic.AtomicLong

// Puts the profile a network rule picks in place: through Dart when the app
// runs, hot into the running core, as a new tunnel when the profile tunnels
// other apps, or staged for the next start without the app.
internal object ProfileApplier {

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private val hotMutex = Mutex()
    private val hotSeq = AtomicLong()

    // The last decision acted on, so a tunnel rebuild tells a newer one that
    // disagrees with it from one that leaves the VPN as it is.
    @Volatile
    private var latestResolution: NetworkResolution? = null

    // A decision is acted on: one that turns the VPN off drops a profile switch
    // still waiting.
    fun decided(resolution: NetworkResolution) {
        latestResolution = resolution
        if (resolution.decision == NetworkDecision.STOP) dropQueued()
    }

    // A hot switch still queued does not land.
    fun dropQueued() {
        hotSeq.incrementAndGet()
    }

    fun reset() {
        latestResolution = null
    }

    // Headless hot-swap updates mihomo routing (config.yaml) and the
    // notification, but not the VpnService per-app allow/deny set, which is
    // bound to the TUN fd at establish(). A profile with other apps therefore
    // gets a new tunnel instead (restartWithProfile).
    suspend fun apply(
        profileTarget: Long,
        foreground: ((Long) -> Unit)?,
        running: Boolean,
        resolution: NetworkResolution,
    ) {
        when {
            foreground != null -> foreground(profileTarget)
            running && resolution.decision != NetworkDecision.STOP &&
                cacheFile(profileTarget).isFile &&
                needsNewTunnel(resolution.accessControl) -> restartWithProfile(profileTarget, resolution)
            running -> applyProfileHot(
                profileTarget,
                resolution.selectedMap,
                resolution.profileName,
            )
            // Cold boot: stage the profile, selectedMap and profile name so quickSetup
            // boots it; it becomes config.yaml and the applied profile once the core
            // takes it.
            cacheFile(profileTarget).isFile -> {
                StagedStart.stage(Staged.of(profileTarget, resolution))
            }
            else -> GlobalState.log("network-rules: cache miss for profile $profileTarget, leaving profile")
        }
    }

    // Live profile swap: overwrite config.yaml from the pre-baked cache and tell
    // the running core to re-apply. applyConfig re-reads config.yaml without
    // touching the TUN fd, so the VPN never drops. Runs in [scope], not the
    // caller's coroutine (a network change cancels that one), one switch at a
    // time; a switch superseded before its turn is dropped.
    private fun applyProfileHot(
        profileId: Long,
        selectedMap: Map<String, String>,
        profileName: String?,
    ) {
        val seq = hotSeq.incrementAndGet()
        scope.launch {
            hotMutex.withLock {
                if (seq != hotSeq.get()) return@withLock
                switchHot(seq, profileId, selectedMap, profileName)
            }
        }
    }

    // Tries the profile as baked, then as built with the scripts it ran before
    // a refresh. Each goes in place of config.yaml only while the core decides;
    // one it refuses leaves the config that ran, in the core and in the file.
    // The whole step holds ConfigApplyLock, as the app's apply and a start
    // without the app do.
    private suspend fun switchHot(
        seq: Long,
        profileId: Long,
        selectedMap: Map<String, String>,
        profileName: String?,
    ) {
        val app = GlobalState.application
        val candidates = listOf(cacheFile(profileId), SharedFiles.networkRulesCacheFile(app.filesDir, profileId, ".previous"))
            .filter { it.exists() }
        if (candidates.isEmpty()) {
            GlobalState.log("network-rules: cache miss for profile $profileId, leaving profile")
            return
        }
        val switched = ConfigApplyLock.mutex.withLock {
            // Superseded, or the rules turned off, while it waited for the lock.
            if (seq != hotSeq.get()) return
            val config = app.pendingConfig()
            val previous = app.appliedProfileId()
            var id = 0L
            val result = switchWithFallback(
                candidates,
                install = { candidate ->
                    id = ConfigApplyLock.nextId()
                    runCatching { config.begin(id) { candidate.copyTo(it, overwrite = true) } }
                        .onFailure { GlobalState.log("network-rules: config swap failed for $profileId: $it") }
                        .isSuccess
                },
                apply = { setupConfig("nr-$profileId", selectedMap) },
                // The file and the applied profile change in one step.
                settle = { keep ->
                    if (keep) config.commit(id, setApplied = true, applied = profileId) else config.rollback(id)
                },
            )
            // No answer: what the core runs is not known.
            if (result.unanswered) app.saveAppliedProfileId(null)
            val applied = when {
                result.switchedTo != null -> profileId
                result.unanswered -> null
                else -> previous
            }
            closeConnectionsAfter(applied, previous, profileId)
            logSwitch(profileId, result.switchedTo == candidates.first(), result.switchedTo != null, result.unanswered)
            result.switchedTo != null
        }
        // Retitle the notification only after the core accepted the config; on
        // failure it keeps showing the actually-active profile.
        if (switched && profileName != null) {
            State.sharedState = State.sharedState.copy(currentProfileName = profileName)
            State.syncState()
        }
    }

    // A running tunnel keeps the apps it was built with, so a switch to a
    // profile with other apps, without the app, builds a new tunnel with that
    // profile: stop, stage it, start as a start without the app does. Once
    // the stop is asked, the start follows whatever cancels this coroutine,
    // or the VPN the rule wants on would stay off.
    private suspend fun restartWithProfile(profileId: Long, resolution: NetworkResolution) =
        withContext(NonCancellable) {
            // Off already, by hand say: the rule does not turn it back on here.
            if (State.flutterEngine != null || State.runStateFlow.value != RunState.START) return@withContext
            // The stop and the start are the engine's, not a toggle by hand.
            NetworkRulesController.guardFor(RESTART_STOP_MS)
            State.handleStopServiceAction()
            val stopped = withTimeoutOrNull(RESTART_STOP_MS) {
                State.runStateFlow.first { it == RunState.STOP }
            }
            if (stopped == null) {
                GlobalState.log("network-rules: tunnel did not stop for profile $profileId, leaving it")
                return@withContext
            }
            // A newer decision that turns the VPN off or picks another profile came
            // while the tunnel stopped: it, not this one, says what runs. One that
            // leaves the VPN as it is does not stop the rebuild.
            if (supersedesRebuild(latestResolution, profileId)) {
                GlobalState.log("network-rules: a newer decision came, not restarting for profile $profileId")
                return@withContext
            }
            StagedStart.stage(Staged.of(profileId, resolution))
            NetworkRulesController.guardFor(0)
            // No start toast: the tunnel was on and stays on.
            State.handleStartServiceAction(restoring = true)
        }

    // Whether the running tunnel was built with other apps than [staged] puts in
    // it. An unknown set changes nothing: the tunnel stays as it is.
    private fun needsNewTunnel(staged: String?): Boolean {
        val target = parseAccessControl(staged) ?: return false
        return !sameTunnelApps(GlobalState.application.tunnelAccessControl(), target)
    }

    private fun logSwitch(profileId: Long, asBaked: Boolean, switched: Boolean, unanswered: Boolean) {
        when {
            !switched -> GlobalState.log(
                "network-rules: core did not take profile $profileId; " +
                    if (unanswered) "no answer" else "kept the previous config",
            )
            !asBaked -> GlobalState.log("network-rules: profile $profileId runs the scripts it had before their refresh")
        }
    }

    // Closes the connections of [previous] once the core runs another profile, as
    // SetupController does: the core keeps them open across configs.
    private suspend fun closeConnectionsAfter(applied: Long?, previous: Long?, profileId: Long) {
        if (previous == null || previous == applied) return
        val close = gson.toJson(
            mapOf("id" to "nr-close-$profileId", "method" to "closeAllConnections", "data" to ""),
        )
        Service.invokeAction(close, null)
    }

    // Asks the core to apply config.yaml, which opens its port: through the same claim
    // as the app's calls (CorePort), the port tried first unless ours. Never refused
    // for it: a taken port is only not ours. True when the core took the config,
    // false when it refused, null when it gave no answer in time.
    private suspend fun setupConfig(id: String, selectedMap: Map<String, String>): Boolean? {
        val yaml = runCatching {
            File(GlobalState.application.filesDir, PendingConfig.NAME).readText()
        }.getOrDefault("")
        val port = mixedPortOf(yaml)
        val taken = port > 0 && !withContext(Dispatchers.IO) {
            val bind = bindAddressOf(yaml)
            mayListen(port, allowLanOf(yaml), CorePort.owned(), bind) { p, lan ->
                LocalPort.usable(p, lan, tries = 1, bindAddress = bind)
            }
        }
        val took = applyConfig(id, selectedMap)
        portsAfterConfig(port, taken, took)?.let(CorePort::record)
        return took
    }

    private suspend fun applyConfig(id: String, selectedMap: Map<String, String>): Boolean? {
        val data = gson.toJson(mapOf("selected-map" to selectedMap))
        val envelope = gson.toJson(
            mapOf("id" to id, "method" to "setupConfig", "data" to data),
        )
        val reply = CompletableDeferred<String>()
        val sent = Service.invokeAction(envelope) { reply.complete(it) }
        if (sent.isFailure) {
            GlobalState.log("network-rules: apply $id failed: ${sent.exceptionOrNull()}")
            return false
        }
        // Loading geo data takes long; a core that never answers must not
        // hold every later switch.
        val text = withTimeoutOrNull(REPLY_TIMEOUT_MS) { reply.await() }
        if (text == null) {
            GlobalState.log("network-rules: no answer to $id")
            // The candidate is put back now; a late yes would leave the core on it.
            reply.invokeOnCompletion { if (setupConfigTook(reply.getCompleted())) reconcileLate(id) }
            return null
        }
        val took = setupConfigTook(text)
        if (!took) GlobalState.log("network-rules: core did not take $id: $text")
        return took
    }

    // The core took a config after it was given up on: it runs what config.yaml
    // holds again, under the lock, before anything else is applied.
    private fun reconcileLate(id: String) {
        scope.launch {
            ConfigApplyLock.mutex.withLock {
                GlobalState.log("network-rules: late yes to $id; the core runs config.yaml again")
                applyConfig("$id-reconcile", emptyMap())
            }
        }
    }

    private fun cacheFile(profileId: Long) =
        SharedFiles.networkRulesCacheFile(GlobalState.application.filesDir, profileId)

    private const val REPLY_TIMEOUT_MS = 5 * 60_000L

    // How long a tunnel rebuilt for another profile's apps may take to stop:
    // past the 15 s the service is given to answer a stop.
    private const val RESTART_STOP_MS = 20_000L
}
