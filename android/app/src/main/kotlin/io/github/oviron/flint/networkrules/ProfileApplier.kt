package io.github.oviron.flint.networkrules

import io.github.oviron.flint.CoreApply
import io.github.oviron.flint.RunState
import io.github.oviron.flint.Service
import io.github.oviron.flint.Staged
import io.github.oviron.flint.StagedStart
import io.github.oviron.flint.State
import io.github.oviron.flint.appliedProfileId
import io.github.oviron.flint.common.ConfigApplyLock
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.RunCause
import io.github.oviron.flint.common.networkrules.NetworkDecision
import io.github.oviron.flint.common.networkrules.NetworkResolution
import io.github.oviron.flint.common.networkrules.ProfileBundle
import io.github.oviron.flint.common.networkrules.Rebuild
import io.github.oviron.flint.common.networkrules.RebuildTarget
import io.github.oviron.flint.common.networkrules.rebuildTunnel
import io.github.oviron.flint.common.networkrules.HotSwitch
import io.github.oviron.flint.common.networkrules.HotSwitchHost
import io.github.oviron.flint.parseAccessControl
import io.github.oviron.flint.pendingConfig
import io.github.oviron.flint.sameTunnelApps
import io.github.oviron.flint.saveAppliedProfileId
import io.github.oviron.flint.supersedesRebuild
import io.github.oviron.flint.models.acceptedAs
import io.github.oviron.flint.sharedState
import io.github.oviron.flint.withStaged
import io.github.oviron.flint.tunnelAccessControl
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withTimeoutOrNull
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
        cause: RunCause.Engine,
    ) {
        val baked = Staged.of(profileTarget, resolution).hasConfig(GlobalState.application.filesDir)
        when {
            foreground != null -> foreground(profileTarget)
            running && resolution.decision != NetworkDecision.STOP &&
                baked &&
                needsNewTunnel(resolution.accessControl) -> restartWithProfile(profileTarget, resolution, cause)
            running -> applyProfileHot(
                profileTarget,
                resolution.selectedMap,
                resolution.profileName,
                resolution.bundle,
            )
            // Cold boot: stage the profile's bundle so quickSetup boots it; it
            // becomes config.yaml and the applied profile once the core takes it.
            baked -> {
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
        bundle: ProfileBundle?,
    ) {
        val seq = hotSeq.incrementAndGet()
        scope.launch {
            hotMutex.withLock {
                if (seq != hotSeq.get()) return@withLock
                switchHot(seq, profileId, selectedMap, profileName, bundle)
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
        bundle: ProfileBundle?,
    ) {
        val app = GlobalState.application
        // Both builds of one bundle only: never a config of another revision.
        val candidates = listOfNotNull(bundle).flatMap { found ->
            listOf(false, true).map { SharedFiles.networkRulesBundleFile(app.filesDir, found.dir, previous = it) }
        }.filter { it.exists() }
        if (candidates.isEmpty()) {
            GlobalState.log("network-rules: cache miss for profile $profileId, leaving profile")
            return
        }
        val switched = ConfigApplyLock.mutex.withLock {
            // Superseded, or the rules turned off, while it waited for the lock.
            if (seq != hotSeq.get()) return
            val previous = app.appliedProfileId()
            // The bundle's picks, name and apps with the options accepted last.
            val staged = Staged(profileId, selectedMap, profileName, bundle?.accessControl, bundle)
            val snapshot = gson.toJson(withStaged(app.sharedState, staged).acceptedAs(profileId, bundle?.revision))
            val result = HotSwitch(CoreApply.applier, app.pendingConfig(), SwitchHost, ConfigApplyLock::nextId)
                .switch(profileId, candidates, selectedMap, snapshot)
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
        // failure it keeps showing the actually-active profile. The state is the
        // snapshot just accepted, read whole.
        if (switched) {
            State.sharedState = app.sharedState
            State.syncState()
        }
    }

    // A switch to a profile with other apps, without the app, builds a new
    // tunnel with that profile (rebuildTunnel), staged for the start.
    private suspend fun restartWithProfile(profileId: Long, resolution: NetworkResolution, cause: RunCause.Engine) {
        val result = rebuildTunnel(StateTunnel, cause, RESTART_STOP_MS) {
            // A newer decision that turns the VPN off or picks another profile came
            // while the tunnel stopped: it, not this one, says what runs. One that
            // leaves the VPN as it is does not stop the rebuild.
            val superseded = supersedesRebuild(latestResolution, profileId)
            if (!superseded) StagedStart.stage(Staged.of(profileId, resolution))
            !superseded
        }
        when (result) {
            Rebuild.NOT_STOPPED -> GlobalState.log("network-rules: tunnel did not stop for profile $profileId, leaving it")
            Rebuild.SUPERSEDED -> GlobalState.log("network-rules: a newer decision came, not restarting for profile $profileId")
            Rebuild.LEFT, Rebuild.RESTARTED -> Unit
        }
    }

    // The run-state machine as a rebuild sees it.
    private object StateTunnel : RebuildTarget {
        override fun isUpWithoutApp() = State.flutterEngine == null && State.runState == RunState.START

        override suspend fun stop(cause: RunCause) = State.handleStopServiceAction(cause)

        override suspend fun awaitStopped(timeoutMs: Long) =
            withTimeoutOrNull(timeoutMs) { State.runStateFlow.first { it.state == RunState.STOP } } != null

        // As a recovery: no start toast.
        override suspend fun start(cause: RunCause) = State.handleStartServiceAction(cause, restoring = true)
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

    // The app's side of a hot switch.
    private object SwitchHost : HotSwitchHost {
        // The profile a switch ran last and its picks; any other runs with the
        // picks the app last synced.
        @Volatile
        private var lastRan: Pair<Long, Map<String, String>>? = null

        override fun appliedProfileId() = GlobalState.application.appliedProfileId()

        override fun saveAppliedProfileId(id: Long?) = GlobalState.application.saveAppliedProfileId(id)

        override fun picksOf(profileId: Long?): Map<String, String> =
            lastRan?.takeIf { it.first == profileId }?.second
                ?: State.sharedState.setupParams?.selectedMap.orEmpty()

        override fun ranWith(profileId: Long, picks: Map<String, String>) {
            lastRan = profileId to picks
        }

        override fun setupConfig(id: String, picks: Map<String, String>) = CoreApply.setupConfig(id, picks)

        override fun log(text: String) = GlobalState.log(text)
    }

    // How long a tunnel rebuilt for another profile's apps may take to stop:
    // past the 15 s the service is given to answer a stop.
    private const val RESTART_STOP_MS = 20_000L
}
