package io.github.oviron.flint.networkrules

import android.content.Context
import android.os.SystemClock
import io.github.oviron.flint.RunState
import io.github.oviron.flint.Service
import io.github.oviron.flint.State
import io.github.oviron.flint.CorePort
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.LocalPort
import io.github.oviron.flint.common.allowLanOf
import io.github.oviron.flint.common.bindAddressOf
import io.github.oviron.flint.common.mayListen
import io.github.oviron.flint.common.mixedPortOf
import io.github.oviron.flint.common.portsAfterConfig
import io.github.oviron.flint.appliedProfileId
import io.github.oviron.flint.saveAppliedProfileId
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
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.drop
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.io.File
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
    private val appliedMutex = Mutex()
    private val hotMutex = Mutex()
    private val hotSeq = AtomicLong()
    private val swapSeq = AtomicLong(0)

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

    fun stop() {
        observer?.stop()
        observer = null
        runStateJob?.cancel()
        runStateJob = null
        mutexReset()
    }

    private fun mutexReset() {
        manualOverride = null
        engineDesired = null
        lastEngineProfileId = null
        currentKey = NO_NETWORK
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
        lastSnapshot = snapshot
        lastSnapshotKey = key
        val resolution: NetworkResolution
        val override: ManualOverride?
        mutex.withLock {
            val mirror = readMirror()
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
    // notification, but NOT the VpnService per-app allow/deny set: that is bound
    // to the TUN fd at establish() and re-applying it would drop the tunnel.
    private suspend fun applyResolvedProfile(
        profileTarget: Long,
        foreground: ((Long) -> Unit)?,
        running: Boolean,
        resolution: NetworkResolution,
    ) {
        when {
            foreground != null -> foreground(profileTarget)
            running -> applyProfileHot(
                profileTarget,
                resolution.selectedMap,
                resolution.profileName,
            )
            // Cold boot: stage config, selectedMap and profile name so quickSetup boots it.
            swapConfig(profileTarget) -> {
                State.pendingSelectedMap = resolution.selectedMap
                State.pendingProfileName = resolution.profileName
                GlobalState.application.saveAppliedProfileId(profileTarget)
            }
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
                switchHot(profileId, selectedMap, profileName)
            }
        }
    }

    // Tries the profile as baked, then as built with the scripts it ran before
    // a refresh; if the core takes neither, the config that ran before goes
    // back in the same step: config.yaml holds what runs, and a core before
    // libmihomo v0.3.17, which falls to its defaults on a refusal, runs it again.
    private suspend fun switchHot(
        profileId: Long,
        selectedMap: Map<String, String>,
        profileName: String?,
    ) {
        val app = GlobalState.application
        val filesDir = app.filesDir
        val previous = app.appliedProfileId()
        val backup = File(filesDir, "$CONFIG_FILE.previous")
        val backedUp = previous != null && runCatching {
            File(filesDir, CONFIG_FILE).copyTo(backup, overwrite = true)
        }.isSuccess
        val candidates = listOf(
            File(filesDir, "$CACHE_DIR/$profileId.yaml"),
            File(filesDir, "$CACHE_DIR/$profileId.previous.yaml"),
        ).filter { it.exists() }
        if (candidates.isEmpty()) {
            GlobalState.log("network-rules: cache miss for profile $profileId, leaving profile")
            return
        }
        val result = try {
            switchWithFallback(
                candidates,
                install = { swapConfig(it, profileId) },
                apply = { setupConfig("nr-$profileId", selectedMap) },
                restorePrevious = if (backedUp && previous != null) {
                    { restorePrevious(backup, previous) }
                } else {
                    null
                },
            )
        } finally {
            backup.delete()
        }
        if (result.unanswered) return
        val applied = when {
            result.switchedTo != null -> profileId
            result.keptPrevious -> previous
            else -> null
        }
        recordApplied(applied, previous, profileId)
        if (result.switchedTo == null) {
            GlobalState.log(
                "network-rules: core did not take profile $profileId; " +
                    if (applied == previous) "kept the previous config" else "no previous config to put back",
            )
            return
        }
        if (result.switchedTo != candidates.first()) {
            GlobalState.log("network-rules: profile $profileId runs the scripts it had before their refresh")
        }
        // Retitle the notification only after the core accepted the config; on
        // failure it keeps showing the actually-active profile.
        if (profileName != null) {
            State.sharedState = State.sharedState.copy(currentProfileName = profileName)
            State.syncState()
        }
    }

    // Puts the config of [previous] back from [backup] and has the core run it.
    private suspend fun restorePrevious(backup: File, previous: Long): Boolean? =
        if (swapConfig(backup, previous)) {
            setupConfig("nr-back-$previous", selectedMapOf(previous))
        } else {
            false
        }

    // Records which profile the core runs after a switch to [profileId].
    private suspend fun recordApplied(applied: Long?, previous: Long?, profileId: Long) {
        appliedMutex.withLock {
            // As SetupController does: the core keeps the last profile's
            // connections open across configs.
            if (applied != previous) GlobalState.application.saveAppliedProfileId(applied)
            if (previous != null && previous != applied) {
                val close = gson.toJson(
                    mapOf("id" to "nr-close-$profileId", "method" to "closeAllConnections", "data" to ""),
                )
                Service.invokeAction(close, null)
            }
        }
    }

    // Asks the core to apply config.yaml, which opens its port: through the same claim
    // as the app's calls (CorePort), the port tried first unless ours. Never refused
    // for it: a taken port is only not ours. True when the core took the config,
    // false when it refused, null when it gave no answer in time.
    private suspend fun setupConfig(id: String, selectedMap: Map<String, String>): Boolean? {
        val yaml = runCatching {
            File(GlobalState.application.filesDir, CONFIG_FILE).readText()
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
            return null
        }
        // code 0 with empty data is the core's success for setupConfig.
        val message = runCatching { JsonParser.parseString(text).asJsonObject }.getOrNull()
            ?.takeIf { it.get("code")?.asInt == 0 }?.get("data")?.asString
        if (message != "") GlobalState.log("network-rules: core did not take $id: $message")
        return message == ""
    }

    // The choices a rule keeps for [profileId], or none.
    private fun selectedMapOf(profileId: Long): Map<String, String> =
        readMirror().rules.firstOrNull { it.actionProfileId == profileId }
            ?.actionSelectedMap ?: emptyMap()

    // Atomically replace config.yaml with the cached profile config. Returns
    // false on a cache miss (deleted/never-baked profile) so the caller leaves
    // the profile dimension untouched and never boots into a missing config.
    // The resident is the only writer while headless (Dart's foreground path
    // takes over once attached); a unique tmp per swap keeps two overlapping
    // resident swaps from clobbering each other's rename.
    private fun swapConfig(profileId: Long): Boolean =
        swapConfig(File(GlobalState.application.filesDir, "$CACHE_DIR/$profileId.yaml"), profileId)

    private fun swapConfig(source: File, profileId: Long): Boolean {
        val filesDir = GlobalState.application.filesDir
        if (!source.exists()) {
            GlobalState.log("network-rules: cache miss for profile $profileId, leaving profile")
            return false
        }
        val tmp = File(filesDir, "$CONFIG_FILE.${swapSeq.getAndIncrement()}.tmp")
        return try {
            val target = File(filesDir, CONFIG_FILE)
            source.copyTo(tmp, overwrite = true)
            if (!tmp.renameTo(target)) {
                tmp.copyTo(target, overwrite = true)
            }
            true
        } catch (e: Throwable) {
            GlobalState.log("network-rules: config swap failed for $profileId: $e")
            false
        } finally {
            if (tmp.exists()) tmp.delete()
        }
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

    private fun readMirror(): RulesMirror {
        val file = File(GlobalState.application.filesDir, MIRROR_FILE)
        if (!file.exists()) return NetworkRulesCodec.disabled
        return try {
            NetworkRulesCodec.parse(file.readText())
        } catch (e: Throwable) {
            GlobalState.log("network-rules mirror read failed: $e")
            NetworkRulesCodec.disabled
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

    private const val MIRROR_FILE = "network-rules.json"
    private const val CACHE_DIR = "network-rules-cache"
    private const val CONFIG_FILE = "config.yaml"
    private const val REPLY_TIMEOUT_MS = 5 * 60_000L
    private const val GUARD_MS = 6000L
    private const val NO_NETWORK = Long.MIN_VALUE
}
