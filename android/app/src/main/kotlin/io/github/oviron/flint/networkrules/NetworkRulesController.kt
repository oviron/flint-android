package io.github.oviron.flint.networkrules

import android.content.Context
import android.os.SystemClock
import io.github.oviron.flint.RunState
import io.github.oviron.flint.State
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.SharedFiles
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
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.drop
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import java.io.File
import java.io.IOException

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
// uses (State.handleStart/StopServiceAction, serialised by State.runLock); the
// profile a rule picks goes through ProfileApplier.
// A manual toggle against the rules, either way, or a manual profile pick wins
// until the network actually changes (keyed by networkKey) or the person
// resumes automation.
object NetworkRulesController {

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private val mutex = Mutex()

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
        ProfileApplier.dropQueued()
        scope.launch(start = CoroutineStart.UNDISPATCHED) { mutex.withLock { resetLocked() } }
    }

    private fun resetLocked() {
        manualOverride = null
        engineDesired = null
        lastEngineProfileId = null
        engineGuardUntil = 0
        currentKey = NO_NETWORK
        ProfileApplier.reset()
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

    // The stop and start of a tunnel ProfileApplier rebuilds are the engine's,
    // not a toggle by hand: the guard covers [extraMs] more than usual.
    internal suspend fun guardFor(extraMs: Long) {
        mutex.withLock { engineGuardUntil = SystemClock.elapsedRealtime() + extraMs + GUARD_MS }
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
            if (!mirror.enabled) ProfileApplier.dropQueued()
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
        ProfileApplier.decided(resolution)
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
            ProfileApplier.apply(profileTarget, foreground, running, resolution)
        }
        // A tunnel already down here must stay down, not come back through recovery.
        if (resolution.decision == NetworkDecision.STOP) State.disarmRecovery()
        startAction?.invoke()
    }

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

    private const val GUARD_MS = 6000L
    private const val NO_NETWORK = Long.MIN_VALUE
}
