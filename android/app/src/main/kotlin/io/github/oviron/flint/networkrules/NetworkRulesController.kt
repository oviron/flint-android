package io.github.oviron.flint.networkrules

import android.content.Context
import android.os.SystemClock
import io.github.oviron.flint.RunState
import io.github.oviron.flint.Service
import io.github.oviron.flint.Staged
import io.github.oviron.flint.StagedStart
import io.github.oviron.flint.State
import io.github.oviron.flint.CorePort
import io.github.oviron.flint.common.ConfigApplyLock
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.pendingConfig
import io.github.oviron.flint.common.LocalPort
import io.github.oviron.flint.common.allowLanOf
import io.github.oviron.flint.common.bindAddressOf
import io.github.oviron.flint.common.mayListen
import io.github.oviron.flint.common.mixedPortOf
import io.github.oviron.flint.common.portsAfterConfig
import io.github.oviron.flint.appliedProfileId
import io.github.oviron.flint.saveAppliedProfileId
import io.github.oviron.flint.parseAccessControl
import io.github.oviron.flint.sameTunnelApps
import io.github.oviron.flint.supersedesRebuild
import io.github.oviron.flint.tunnelAccessControl
import io.github.oviron.flint.common.networkrules.ManualOverride
import io.github.oviron.flint.common.networkrules.NetworkDecision
import io.github.oviron.flint.common.networkrules.NetworkResolution
import io.github.oviron.flint.common.networkrules.NetworkRulesCodec
import io.github.oviron.flint.common.networkrules.NetworkRulesEngine
import io.github.oviron.flint.common.networkrules.NetworkRuleType
import io.github.oviron.flint.common.networkrules.actuation
import io.github.oviron.flint.common.networkrules.decideManualSwitch
import io.github.oviron.flint.common.networkrules.engineDesire
import io.github.oviron.flint.common.networkrules.overrideAfterManualToggle
import io.github.oviron.flint.common.networkrules.rebaseOnNetworkChange
import io.github.oviron.flint.common.networkrules.NetworkSnapshot
import io.github.oviron.flint.common.networkrules.RulesMirror
import io.github.oviron.flint.common.networkrules.switchWithFallback
import io.github.oviron.flint.common.gson
import com.google.gson.JsonParser
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.drop
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.io.File
import java.io.IOException
import java.util.concurrent.atomic.AtomicLong

// [decision] is what the rules want, applied unless [override] is set; [ruleId]
// is the matched rule, null when the default action applies.
data class NetworkRulesStatus(
    val type: NetworkRuleType,
    val ssid: String?,
    val decision: NetworkDecision,
    val reason: String,
    val ruleId: Int?,
    val override: ManualOverride?,
)

// The brain: reads the rules mirror, computes the decision for the current
// network and actuates the VPN through the same headless seam the boot path
// uses (State.handleStart/StopServiceAction, serialised by State.runLock).
// A manual toggle against the rules, either way, or a manual profile pick wins
// until the network actually changes (keyed by networkKey) or the person
// resumes automation.
object NetworkRulesController {

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private val mutex = Mutex()
    private val hotMutex = Mutex()
    private val hotSeq = AtomicLong()

    private var observer: NetworkRulesObserver? = null
    private var runStateJob: Job? = null

    private var currentKey: Long = NO_NETWORK
    // Belongs to currentKey; cleared when the network changes.
    private var manualOverride: ManualOverride? = null
    // What the engine wants on the current network; null = leave as is.
    private var engineDesired: Boolean? = null
    // The profile the engine last applied via the FOREGROUND path; null after a
    // headless apply (Dart's activeProfileId is then stale and unattributable).
    // Manual-switch detection only arms while this is non-null.
    private var lastEngineProfileId: Long? = null
    private var engineGuardUntil: Long = 0

    // The last decision acted on, so a tunnel rebuild tells a newer one that
    // disagrees with it from one that leaves the VPN as it is.
    @Volatile
    private var latestResolution: NetworkResolution? = null

    @Volatile
    private var lastSnapshot: NetworkSnapshot? = null

    @Volatile
    private var lastSnapshotKey: Long = NO_NETWORK

    @Volatile
    var status: NetworkRulesStatus? = null
        private set

    @Volatile
    var statusListener: ((NetworkRulesStatus) -> Unit)? = null

    // Set while the Flutter engine is attached. When present, a profile switch
    // is routed through Dart (applyProfile) so the UI/providers stay coherent
    // instead of the resident swapping config.yaml directly.
    @Volatile
    var profileSwitchListener: ((Long) -> Unit)? = null

    fun start(context: Context) {
        if (observer != null) return
        observer = NetworkRulesObserver(context.applicationContext) { snapshot, key ->
            onSnapshot(snapshot, key)
        }.also { it.start() }
        runStateJob = scope.launch {
            State.runStateFlow.drop(1).collect { onRunStateChanged(it) }
        }
    }

    // A hot switch still queued is dropped, and what the controller knew is
    // forgotten under its mutex: a decision in flight finishes first, and a
    // start that follows begins clean. Undispatched, so the reset queues on the
    // fair mutex before this returns, ahead of anything the next start takes.
    fun stop() {
        observer?.stop()
        observer = null
        runStateJob?.cancel()
        runStateJob = null
        hotSeq.incrementAndGet()
        scope.launch(start = CoroutineStart.UNDISPATCHED) { mutex.withLock { resetLocked() } }
    }

    private fun resetLocked() {
        manualOverride = null
        engineDesired = null
        lastEngineProfileId = null
        engineGuardUntil = 0
        currentKey = NO_NETWORK
        latestResolution = null
        lastSnapshot = null
        lastSnapshotKey = NO_NETWORK
        status = null
    }

    // Re-run the last decision after the rules mirror changed (rule edited /
    // default toggled) so the user sees the effect without a network change.
    fun reevaluate() {
        val snapshot = lastSnapshot ?: return
        scope.launch { onSnapshot(snapshot, lastSnapshotKey) }
    }

    // "Resume automation": drop the manual override on this network and apply
    // the rules again.
    fun resumeAutomation() {
        scope.launch {
            mutex.withLock {
                manualOverride = null
                // Forget the manual profile pick too, or detection would pin it
                // again at once; the next foreground apply re-arms it.
                lastEngineProfileId = null
            }
            val snapshot = lastSnapshot ?: return@launch
            onSnapshot(snapshot, lastSnapshotKey)
        }
    }

    private suspend fun onSnapshot(snapshot: NetworkSnapshot, key: Long) {
        val resolution: NetworkResolution
        val override: ManualOverride?
        mutex.withLock {
            // Under the mutex, so a reset queued by stop() cannot clear a newer one.
            lastSnapshot = snapshot
            lastSnapshotKey = key
            val mirror = readMirror()
            // Rules turned off: a hot switch they queued must not land after.
            if (!mirror.enabled) hotSeq.incrementAndGet()
            if (key != currentKey) {
                manualOverride = null
                currentKey = key
                lastEngineProfileId = rebaseOnNetworkChange(
                    lastEngineProfileId,
                    mirror.activeProfileId,
                    engineGuardUntil,
                    SystemClock.elapsedRealtime(),
                )
            }
            resolution = NetworkRulesEngine.resolveFull(mirror, snapshot)
            engineDesired = engineDesire(resolution.decision)
            // A foreground-applied profile is echoed back as activeProfileId; a
            // divergence (outside the guard window) is the user switching by
            // hand -> pin this network so the engine stops fighting on it.
            val manualProfile = decideManualSwitch(
                mirror.activeProfileId,
                lastEngineProfileId,
                engineGuardUntil,
                SystemClock.elapsedRealtime(),
            )
            if (manualProfile != null && manualOverride == null) {
                manualOverride = ManualOverride.PROFILE
            }
            override = manualOverride
        }
        publish(
            NetworkRulesStatus(
                snapshot.type,
                snapshot.ssid,
                resolution.decision,
                buildReason(snapshot, resolution),
                resolution.ruleId,
                override,
            ),
        )
        if (override == null) actuate(resolution)
    }

    // Sets the guard window atomically under the mutex, then
    // performs the (suspending) State call OUTSIDE the lock so we never hold our
    // mutex across State.runLock. The emission that results lands inside the
    // guard window and is classified as engine-initiated, not a manual toggle.
    private suspend fun actuate(resolution: NetworkResolution) {
        latestResolution = resolution
        // A rule that turns the VPN off drops a profile switch still waiting.
        if (resolution.decision == NetworkDecision.STOP) hotSeq.incrementAndGet()
        val foreground = profileSwitchListener
        val runState = State.runStateFlow.value
        val running = runState == RunState.START
        // A profile target applies only when the core is, or is about to be, up.
        val profileTarget = resolution.profileId
            ?.takeIf { running || resolution.decision == NetworkDecision.START }
        var startAction: (suspend () -> Unit)? = null
        mutex.withLock {
            startAction = when (actuation(resolution.decision, running, runState == RunState.PENDING)) {
                NetworkDecision.START -> State::handleStartServiceAction
                NetworkDecision.STOP -> State::handleStopServiceAction
                else -> null
            }
            if (startAction != null) {
                engineGuardUntil = SystemClock.elapsedRealtime() + GUARD_MS
            }
            if (profileTarget != null) {
                // Only a foreground apply is attributable to the engine (Dart
                // echoes it back via activeProfileId); a headless apply is not,
                // so disarm manual detection until the next foreground apply.
                lastEngineProfileId = if (foreground != null) profileTarget else null
                engineGuardUntil = SystemClock.elapsedRealtime() + GUARD_MS
            }
        }
        // File IO + binder calls run OUTSIDE the mutex (never held across State).
        if (profileTarget != null) {
            applyResolvedProfile(profileTarget, foreground, running, resolution)
        }
        // A tunnel already down here must stay down, not come back through recovery.
        if (resolution.decision == NetworkDecision.STOP) State.disarmRecovery()
        startAction?.invoke()
    }

    // Headless hot-swap updates mihomo routing (config.yaml) and the
    // notification, but not the VpnService per-app allow/deny set, which is
    // bound to the TUN fd at establish(). A profile with other apps therefore
    // gets a new tunnel instead (State.restartWithProfile).
    private suspend fun applyResolvedProfile(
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
            mutex.withLock { engineGuardUntil = SystemClock.elapsedRealtime() + RESTART_STOP_MS + GUARD_MS }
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
            mutex.withLock { engineGuardUntil = SystemClock.elapsedRealtime() + GUARD_MS }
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
            reply.invokeOnCompletion { if (tookConfig(reply.getCompleted())) reconcileLate(id) }
            return null
        }
        val took = tookConfig(text)
        if (!took) GlobalState.log("network-rules: core did not take $id: $text")
        return took
    }

    // code 0 with empty data is the core's success for setupConfig.
    private fun tookConfig(reply: String): Boolean =
        runCatching { JsonParser.parseString(reply).asJsonObject }.getOrNull()
            ?.takeIf { it.get("code")?.asInt == 0 }?.get("data")?.asString == ""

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

    // A run-state flip outside the engine's own guard window is manual: against
    // what the engine wants it overrides the rules on this network, back to it
    // it hands the tunnel back (overrideAfterManualToggle). Guard read +
    // override write are under the mutex so they are atomic w.r.t. actuate().
    private suspend fun onRunStateChanged(state: RunState) {
        if (state == RunState.PENDING) return
        val running = state == RunState.START
        val changed = mutex.withLock {
            if (SystemClock.elapsedRealtime() < engineGuardUntil) return@withLock null
            val next = overrideAfterManualToggle(manualOverride, running, engineDesired)
            if (next == manualOverride) return@withLock null
            manualOverride = next
            status?.copy(override = next)
        }
        changed?.let { publish(it) }
    }

    // A mirror that cannot be read or parsed turns the rules off, and says so.
    private fun readMirror(): RulesMirror {
        val file = File(GlobalState.application.filesDir, SharedFiles.NETWORK_RULES_MIRROR)
        if (!file.exists()) return NetworkRulesCodec.disabled
        val raw = try {
            file.readText()
        } catch (e: IOException) {
            GlobalState.log("network-rules: mirror read failed, rules off: $e")
            return NetworkRulesCodec.disabled
        }
        return NetworkRulesCodec.parse(raw) {
            GlobalState.log("network-rules: mirror unreadable, rules off: $it")
        }
    }

    private fun buildReason(snapshot: NetworkSnapshot, resolution: NetworkResolution): String {
        val where = describe(snapshot)
        val decision = resolution.decision.name
        return if (resolution.ruleId != null) {
            "rule ${resolution.ruleId} matched on $where -> $decision"
        } else {
            "no rule on $where -> default $decision"
        }
    }

    private fun describe(snapshot: NetworkSnapshot): String = when (snapshot.type) {
        NetworkRuleType.WIFI -> "wifi:${snapshot.ssid ?: "<unknown>"}"
        NetworkRuleType.CELLULAR -> "cellular"
        NetworkRuleType.ETHERNET -> "ethernet"
        NetworkRuleType.NONE -> "none"
    }

    private fun publish(next: NetworkRulesStatus) {
        status = next
        statusListener?.invoke(next)
    }

    private const val REPLY_TIMEOUT_MS = 5 * 60_000L
    private const val GUARD_MS = 6000L

    // How long a tunnel rebuilt for another profile's apps may take to stop:
    // past the 15 s the service is given to answer a stop.
    private const val RESTART_STOP_MS = 20_000L
    private const val NO_NETWORK = Long.MIN_VALUE
}
