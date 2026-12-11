package io.github.oviron.flint.networkrules

import android.content.Context
import io.github.oviron.flint.RunState
import io.github.oviron.flint.RunTransition
import io.github.oviron.flint.State
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.RunCause
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.common.networkrules.DecisionReconciler
import io.github.oviron.flint.common.networkrules.EngineProfile
import io.github.oviron.flint.common.networkrules.RunPhase
import io.github.oviron.flint.common.networkrules.ReplayMode
import io.github.oviron.flint.common.networkrules.settledBy
import io.github.oviron.flint.common.networkrules.engineStartsItself
import io.github.oviron.flint.pendingConfig
import io.github.oviron.flint.common.networkrules.ManualOverride
import io.github.oviron.flint.common.networkrules.NetworkDecision
import io.github.oviron.flint.common.networkrules.NetworkResolution
import io.github.oviron.flint.common.networkrules.NetworkRulesCodec
import io.github.oviron.flint.common.networkrules.NetworkRulesEngine
import io.github.oviron.flint.common.networkrules.NetworkRuleType
import io.github.oviron.flint.common.networkrules.actuationOf
import io.github.oviron.flint.common.networkrules.decideManualSwitch
import io.github.oviron.flint.common.networkrules.AfterSettle
import io.github.oviron.flint.common.networkrules.Decided
import io.github.oviron.flint.common.networkrules.afterSettle
import io.github.oviron.flint.common.networkrules.engineDesire
import io.github.oviron.flint.common.networkrules.engineProfileApplied
import io.github.oviron.flint.common.networkrules.overrideAfterTransition
import io.github.oviron.flint.common.networkrules.rebaseOnNetworkChange
import io.github.oviron.flint.common.networkrules.seen
import io.github.oviron.flint.common.networkrules.settled
import io.github.oviron.flint.common.networkrules.dropped
import io.github.oviron.flint.common.networkrules.startGoesWithSwitch
import io.github.oviron.flint.common.networkrules.startHeld
import io.github.oviron.flint.common.networkrules.NetworkSnapshot
import io.github.oviron.flint.common.networkrules.ProfileBundle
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
import java.util.concurrent.atomic.AtomicLong

// [decision] is what the rules want, applied unless [override] is set; [ruleId]
// is the matched rule, null when the default action applies. [number] is the
// decision's, which grows with each one: Dart drops a start a switch carried
// for an older decision when a newer one does not want the VPN on, wants
// another [profileId], or is [held] (startHeld).
data class NetworkRulesStatus(
    val type: NetworkRuleType,
    val ssid: String?,
    val decision: NetworkDecision,
    val reason: String,
    val ruleId: Int?,
    val override: ManualOverride?,
    val number: Long,
    val profileId: Long? = null,
    val held: Boolean = false,
)

// The brain: reads the rules mirror, computes the decision for the current
// network and actuates the VPN through the same headless seam the boot path
// uses (State.handleStart/StopServiceAction, serialised by State.runLock); the
// profile a rule picks goes through ProfileApplier.
// A manual toggle against the rules, either way, or a manual profile pick wins
// until the network actually changes (keyed by networkKey) or the person
// resumes automation. What is manual is told by who asked (RunCause), not by
// when: the engine's own requests carry its decision number.
object NetworkRulesController {

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private val mutex = Mutex()
    private val decisions = AtomicLong()

    private var observer: NetworkRulesObserver? = null
    private var runStateJob: Job? = null

    private var currentKey: Long = NO_NETWORK
    // Belongs to currentKey; cleared when the network changes.
    private var manualOverride: ManualOverride? = null
    // What the engine wants on the current network; null = leave as is.
    private var engineDesired: Boolean? = null
    // The latest decision against what runs, each time a run state the engine
    // brought about settles; replayed through actuate when they differ.
    private var reconciler = newReconciler()

    private fun newReconciler() = DecisionReconciler<Decided>(GlobalState::log)
    // The profile the engine last handed to Dart; null after a headless apply
    // (Dart's activeProfileId is then stale and unattributable). Manual-switch
    // detection only arms while this is non-null.
    private var engineProfile: EngineProfile? = null

    @Volatile
    private var lastSnapshot: NetworkSnapshot? = null

    @Volatile
    private var lastSnapshotKey: Long = NO_NETWORK

    @Volatile
    var status: NetworkRulesStatus? = null
        private set

    @Volatile
    var statusListener: ((NetworkRulesStatus) -> Unit)? = null

    // A start the rules held back because the app could not build the
    // profile they pick: its name and why, for the rules' notification.
    @Volatile
    var heldStart: String? = null
        private set

    // Set while the Flutter engine is attached. When present, a profile switch
    // is routed through Dart (applyProfile) so the UI/providers stay coherent
    // instead of the resident swapping config.yaml directly. Takes the profile,
    // the request number Dart names the switch by (switchSettled), whether
    // Dart starts the tunnel once the switch has ended, and the number of the
    // decision it belongs to (NetworkRulesStatus.number).
    @Volatile
    var profileSwitchListener: ((Long, Long, Boolean, Long) -> Unit)? = null

    // Dart says where the switch it got as [request] ended: [active] runs, the
    // rule's profile or, refused, the one before. Either is the engine's doing.
    // Undispatched, so it queues on the fair mutex before Dart, told it is done,
    // writes the mirror that shows where the switch ended.
    fun switchSettled(request: Long, active: Long?) {
        scope.launch(start = CoroutineStart.UNDISPATCHED) {
            mutex.withLock { engineProfile = engineProfile.settled(request, active) }
        }
    }

    // Dart dropped the switch it got as [request] in its turn, with [active]
    // running: that profile is expected instead (EngineProfile.dropped).
    fun switchDropped(request: Long, active: Long?) {
        scope.launch(start = CoroutineStart.UNDISPATCHED) {
            mutex.withLock { engineProfile = engineProfile.dropped(request, active) }
        }
    }

    // Start and stop each check and swap the observer whole: one at a time.
    @Synchronized
    fun start(context: Context) {
        if (observer != null) return
        observer = NetworkRulesObserver(context.applicationContext) { snapshot, key ->
            onSnapshot(snapshot, key)
        }.also { it.start() }
        runStateJob = scope.launch {
            State.runStateFlow.drop(1).collect { onRunStateChanged(it) }
        }
        State.revokeListener = { scope.launch { onRevoked() } }
        State.engineStartCheck = { reconciler.startStands(it) }
    }

    // The person's off (a revoke) for a run a sync with :remote may already
    // have found gone, whose STOP then carried no revoke: VPN_OFF all the same.
    private suspend fun onRevoked() {
        val changed = mutex.withLock {
            val next = overrideAfterTransition(manualOverride, false, engineDesired, RunCause.Revoke)
            if (next == manualOverride) return@withLock null
            manualOverride = next
            reconciler.overridden(next)
            status?.copy(override = next)
        }
        changed?.let { publish(it) }
    }

    // A hot switch still queued is dropped, and what the controller knew is
    // forgotten under its mutex: a decision in flight finishes first, and a
    // start that follows begins clean. Undispatched, so the reset queues on the
    // fair mutex before this returns, ahead of anything the next start takes.
    @Synchronized
    fun stop() {
        observer?.stop()
        observer = null
        runStateJob?.cancel()
        runStateJob = null
        State.revokeListener = null
        State.engineStartCheck = null
        ProfileApplier.dropQueued()
        scope.launch(start = CoroutineStart.UNDISPATCHED) { mutex.withLock { resetLocked() } }
    }

    private fun resetLocked() {
        manualOverride = null
        engineDesired = null
        reconciler = newReconciler()
        engineProfile = null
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
                engineProfile = null
            }
            val snapshot = lastSnapshot ?: return@launch
            onSnapshot(snapshot, lastSnapshotKey)
        }
    }

    private suspend fun onSnapshot(snapshot: NetworkSnapshot, key: Long) {
        val resolution: NetworkResolution
        val override: ManualOverride?
        val active: Long?
        val number: Long
        mutex.withLock {
            // Numbered in the order decided, each told to Dart, the ones that
            // change nothing here (the tunnel already down for a STOP) too.
            number = decisions.incrementAndGet()
            // Under the mutex, so a reset queued by stop() cannot clear a newer one.
            lastSnapshot = snapshot
            lastSnapshotKey = key
            val mirror = readMirror()
            active = mirror.activeProfileId
            // Rules turned off: a hot switch they queued must not land after.
            if (!mirror.enabled) ProfileApplier.dropQueued()
            if (key != currentKey) {
                manualOverride = null
                currentKey = key
                engineProfile = rebaseOnNetworkChange(engineProfile, active)
            }
            resolution = NetworkRulesEngine.resolveFull(mirror, snapshot)
            engineDesired = engineDesire(resolution.decision)
            // A profile handed to Dart is echoed back as activeProfileId; another
            // one is the user switching by hand -> pin this network so the engine
            // stops fighting on it.
            engineProfile = engineProfile.seen(active)
            if (decideManualSwitch(active, engineProfile) != null && manualOverride == null) {
                manualOverride = ManualOverride.PROFILE
            }
            override = manualOverride
            // Recorded here, under the lock it is made in: a replay of an older
            // decision finds itself superseded from now on. Overridden, the
            // engine wants nothing of the tunnel here.
            record(number, Decided(resolution, active), override)
        }
        publish(
            NetworkRulesStatus(
                snapshot.type,
                snapshot.ssid,
                resolution.decision,
                buildReason(snapshot, resolution),
                resolution.ruleId,
                override,
                number,
                resolution.profileId,
                resolution.startHeld(),
            ),
        )
        if (override == null) actuate(resolution, active, number)
    }

    // Each action carries this decision's [number] as its cause, so the run state it
    // brings about, however late, is not taken for a toggle by hand. The State
    // call runs OUTSIDE the mutex, never held across State.runLock.
    // A replay ([mode]) may switch the profile alone, or start the tunnel an
    // older decision stopped to restart (a decision that leaves the VPN as it
    // is keeps it on as it was).
    private suspend fun actuate(
        decided: NetworkResolution,
        active: Long?,
        number: Long,
        mode: ReplayMode = ReplayMode.FULL,
    ) {
        val cause = RunCause.Engine(number)
        val resolution = mode.applyTo(decided)
        ProfileApplier.decided(resolution)
        val foreground = profileSwitchListener
        val running = State.runState == RunState.START
        // A profile target applies only when the core is, or is about to be, up.
        val profileTarget = resolution.profileId
            ?.takeIf { running || resolution.decision == NetworkDecision.START }
        // A STOP goes whatever the tunnel looks like (actuation): a start still on
        // its way is cancelled, and the app hears it, so a start it has queued is
        // superseded.
        val act = actuationOf(resolution, running).takeUnless { mode == ReplayMode.PROFILE }
        holdStart(resolution, wanted = actuationOf(resolution.copy(profileId = null), running), act = act)
        // A start Dart runs once its switch has ended, not apart from it.
        val startWithSwitch = startGoesWithSwitch(profileTarget != null && foreground != null, act)
        // A replay sees the tunnel as it is now: recorded again for what later
        // settles are held against. A decision made meanwhile keeps its own.
        mutex.withLock { record(number, Decided(decided, active), manualOverride) }
        // Checked again right before each step that cannot be taken back: a
        // decision made meanwhile acts itself, and a change by hand wins.
        if (profileTarget != null && current(number)) {
            // Dart carries out a foreground switch with a stop and a start of its
            // own when the apps differ, and may put the old profile back: the
            // request number makes those the engine's, not the person's.
            val request = foreground?.let { State.handOverRebuild(cause) }
            // Only a foreground apply is attributable to the engine (Dart
            // echoes it back via activeProfileId); a headless apply is not,
            // so disarm manual detection until the next foreground apply.
            mutex.withLock {
                engineProfile = request?.let { engineProfileApplied(profileTarget, active, it) }
            }
            val toDart = if (foreground != null && request != null) {
                { id: Long -> foreground(id, request, startWithSwitch, number) }
            } else {
                null
            }
            // File IO + binder calls run OUTSIDE the mutex (never held across State).
            ProfileApplier.apply(profileTarget, toDart, running, resolution, cause)
        }
        if (!current(number)) {
            GlobalState.log("network-rules: decision $number superseded before it acted")
            return
        }
        // A tunnel already down here must stay down, not come back through recovery.
        if (act == NetworkDecision.STOP) State.disarmRecovery()
        when (act) {
            NetworkDecision.START -> if (!startWithSwitch) State.handleStartServiceAction(cause)
            NetworkDecision.STOP -> State.handleStopServiceAction(cause)
            else -> Unit
        }
    }

    // What later settles are held against (onRunStateChanged); under [mutex]. A
    // start that is held back or goes with the switch is not the engine's to run.
    private fun record(number: Long, decided: Decided, override: ManualOverride?) {
        val resolution = decided.resolution
        reconciler.decided(
            number,
            wants = engineDesire(resolution.decision),
            decision = decided,
            startsItself = engineStartsItself(
                resolution,
                running = State.runState == RunState.START,
                switchToApp = profileSwitchListener != null,
            ),
            profile = resolution.profileId,
        )
        // On or off by hand leaves the profile to the rule; one picked by hand stays.
        reconciler.overridden(override)
    }

    // The profile the core runs, as its accepted config says; null when unknown.
    private fun runningProfile(): Long? =
        runCatching { GlobalState.application.pendingConfig().appliedProfileId() }.getOrNull()

    // Whether decision [number] may still act: the latest, and not overridden.
    private suspend fun current(number: Long): Boolean =
        mutex.withLock { reconciler.isLatest(number) && manualOverride == null }

    // A run state the engine did not bring about is manual: against what the
    // engine wants it overrides the rules on this network, back to it it hands
    // the tunnel back (overrideAfterTransition).
    // One the engine brought about that settles is held against its latest
    // decision (DecisionReconciler); when they differ, the decision is replayed
    // through actuate as it was first acted on (its profile staged or switched
    // to, under its number), never a bare start on another profile.
    private suspend fun onRunStateChanged(transition: RunTransition) {
        val phase = when (transition.state) {
            RunState.PENDING -> RunPhase.PENDING
            RunState.START -> RunPhase.RUNNING
            RunState.STOP -> RunPhase.STOPPED
        }
        val by = settledBy(transition.cause)
        // What the core runs, for a start on another profile than the latest
        // decision picks (the person's, Android's or Flint's, an older decision's).
        val runningProfile = if (phase == RunPhase.RUNNING) runningProfile() else null
        var changed: NetworkRulesStatus? = null
        val replay = mutex.withLock {
            if (phase != RunPhase.PENDING) {
                val running = phase == RunPhase.RUNNING
                val next = overrideAfterTransition(manualOverride, running, engineDesired, transition.cause)
                if (next != manualOverride) {
                    manualOverride = next
                    changed = status?.copy(override = next)
                }
            }
            reconciler.overridden(manualOverride)
            val replay = reconciler.settled(phase, by, runningProfile)
            val after = afterSettle(
                replay,
                overridden = manualOverride,
                active = replay?.let { readMirror().activeProfileId },
                engine = engineProfile,
            )
            // A pick by hand since the decision overrides it, as onSnapshot would find.
            if (after == AfterSettle.PickedByHand) {
                manualOverride = ManualOverride.PROFILE
                changed = status?.copy(override = ManualOverride.PROFILE)
            }
            after as? AfterSettle.Act
        }
        changed?.let { publish(it) }
        if (replay != null) actuate(replay.decided.resolution, replay.active, replay.number, replay.mode)
    }

    // The bundle the mirror names for [profileId] now. Read in a turn of the
    // config coordinator by whoever applies it: bundles are pruned only in a
    // turn too, so the bundle stays on disk until the turn ends.
    fun bundleOf(profileId: Long): ProfileBundle? = readMirror().bundles[profileId]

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
        val reason = if (resolution.ruleId != null) {
            "rule ${resolution.ruleId} matched on $where -> $decision"
        } else {
            "no rule on $where -> default $decision"
        }
        val profile = resolution.profileId
        if (profile == null || resolution.bundle != null) return reason
        return "$reason; profile $profile not built: ${resolution.refusal ?: "no bundle"}"
    }

    // Notes a start held back ([act] none where [wanted] would start) for the
    // notification, and logs why, once per change.
    private fun holdStart(resolution: NetworkResolution, wanted: NetworkDecision?, act: NetworkDecision?) {
        val held = if (wanted == NetworkDecision.START && act == null) {
            val why = resolution.refusal ?: "no config was built for it"
            "${resolution.profileName ?: "profile ${resolution.profileId}"}: $why"
        } else {
            null
        }
        if (held == heldStart) return
        heldStart = held
        if (held != null) GlobalState.log("network-rules: VPN not turned on for $held")
        NetworkRulesService.refreshNotification()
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

    private const val NO_NETWORK = Long.MIN_VALUE
}
