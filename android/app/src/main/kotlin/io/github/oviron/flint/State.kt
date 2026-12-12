package io.github.oviron.flint

import android.net.VpnService
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.HandedOver
import io.github.oviron.flint.common.RebuildRecovery
import io.github.oviron.flint.common.RemoteDeathStep
import io.github.oviron.flint.common.RunCause
import io.github.oviron.flint.common.revokeEnds
import io.github.oviron.flint.common.stepAfterRemoteDeath
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.common.LifecycleSequencer
import io.github.oviron.flint.common.LifecycleTimeouts
import io.github.oviron.flint.common.RecoveryBudget
import io.github.oviron.flint.common.TunnelPhase
import io.github.oviron.flint.common.TunnelPhaseTracker
import io.github.oviron.flint.common.tileRefreshes
import io.github.oviron.flint.models.SharedState
import io.github.oviron.flint.plugins.AppPlugin
import io.github.oviron.flint.plugins.TilePlugin
import io.github.oviron.flint.service.models.NotificationParams
import io.github.oviron.flint.service.models.VpnOptions
import io.flutter.embedding.engine.FlutterEngine
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.withLock

enum class RunState {
    START, PENDING, STOP
}

// A run state and who brought it about: the start or stop it settles, or the
// stop that cancelled a start. [request] is the number of Dart's call it
// settles and whether that call was a start ([byStart]), for Dart to tell the
// answer to its start from news of an earlier call, a rebuild's stop of the
// same number included; null for a state Dart did not ask for.
data class RunTransition(
    val state: RunState,
    val cause: RunCause,
    val request: Long? = null,
    val byStart: Boolean = false,
)

// The locks of the UI process and their order. A coroutine holding one takes
// only a lock below it; work that needs another lock is launched apart
// (LifecycleSequencer.launch), and a launched coroutine waiting for a lock does
// not hold its parent's.
//   ProfileApplier.hotMutex: one hot switch at a time.
//     → a turn of CoreApply.coordinator: config.yaml, the accepted snapshot and
//       the core's answer, for the app's calls, a start without the app and a
//       hot switch. A turn runs in a coroutine of its own and is never held
//       across calls; only a start's establishment takes runLock in it.
//   State.runLock (LifecycleSequencer.lock): starts and stops. Taken within a
//     turn by a start without the app that establishes its tunnel
//     (establishPlanned), never held while waiting for one: a stop is not held
//     up by a turn, and nothing under runLock waits for one.
//   NetworkRulesController.mutex: the controller's own fields; a leaf, never
//     held across a State call or another lock.
//   ProfileApplier.hotSeq is no lock: a counter that drops a hot switch
//     superseded before its turn.
object State {

    internal val lifecycle = LifecycleSequencer(GlobalState)

    private val runLock = lifecycle.lock

    // A tunnel that dies on every start pauses instead of looping.
    private val recoveryBudget = RecoveryBudget(maxAttempts = 3, windowMs = 10 * 60_000L)

    // Who asked for a start or stop that went to Dart, for Dart's call back.
    private val handedOver = HandedOver()

    // A rebuild's stop leaves recovery armed until Dart's start settles.
    private val rebuildRecovery = RebuildRecovery()

    // Written under runLock; ServicePlugin reads it without.
    @Volatile
    var runTime: Long = 0

    // The run a sync with :remote last found gone; under runLock.
    private var endedRunTime: Long = 0

    // True while PENDING represents an in-place VPN rebuild whose previous tunnel
    // is still running in :remote until startRemote() replaces or stops it.
    private var pendingReplacing = false

    // Hears a revoke of the person's run (NetworkRulesController), however the
    // report and a sync with :remote fell; called under runLock, so it takes no
    // lock of State's.
    @Volatile
    var revokeListener: (() -> Unit)? = null

    // Whether a start of the rules' decision numbered so still goes on, once
    // Android's consent dialog returns (NetworkRulesController).
    @Volatile
    var engineStartCheck: ((Long) -> Boolean)? = null

    // A UI process restarted without Flutter still needs the tile's profile name and collapse choice.
    @Volatile
    var sharedState: SharedState = GlobalState.application.sharedState
        set(value) {
            field = value
            VpnWidget.refresh()
        }

    private val transitions = MutableStateFlow(RunTransition(RunState.STOP, RunCause.System))

    // Emits only a change of state, each with its cause.
    val runStateFlow: StateFlow<RunTransition> = transitions

    val runState: RunState
        get() = transitions.value.state

    // A repeat of the state would read as a second toggle, so only a change is one.
    private fun emit(state: RunState, cause: RunCause, request: Long? = null, byStart: Boolean = false) {
        transitions.update { if (it.state == state) it else RunTransition(state, cause, request, byStart) }
    }

    // What a tunnel that is not up yet waits for: Android's consent, or a restore after a drop.
    val tunnelPhaseFlow: MutableStateFlow<TunnelPhase> = MutableStateFlow(TunnelPhase.NONE)
    private val tunnelPhase = TunnelPhaseTracker(onRestoreFailed = RecoveryNotice::show) {
        tunnelPhaseFlow.tryEmit(it)
    }

    init {
        GlobalState.launch {
            runStateFlow.collect {
                VpnWidget.refresh()
                if (it.state == RunState.START) RecoveryNotice.cancel()
                if (tileRefreshes(pending = it.state == RunState.PENDING)) TileService.refresh()
                tunnelPhase.runStateChanged(
                    started = it.state == RunState.START,
                    pending = it.state == RunState.PENDING,
                )
            }
        }
    }

    // A request handed to an engine that goes is not Dart's to answer.
    var flutterEngine: FlutterEngine? = null
        set(value) {
            field = value
            handedOver.clear()
        }

    val appPlugin: AppPlugin?
        get() = flutterEngine?.plugin<AppPlugin>()

    val tilePlugin: TilePlugin?
        get() = flutterEngine?.plugin<TilePlugin>()

    // Entry points go through here so requests reach the lock, or Dart, in the order they were made.
    fun request(action: suspend State.() -> Unit) {
        lifecycle.launch { action() }
    }

    suspend fun handleToggleAction(cause: RunCause) {
        // A UI process started without Flutter reads STOP until it asks the service.
        if (flutterEngine == null) handleSyncState()
        var action: (suspend () -> Unit)?
        runLock.withLock {
            dropStaleStartLocked()
            action = when (runState) {
                RunState.PENDING -> null
                RunState.START -> suspend { handleStopServiceAction(cause) }
                RunState.STOP -> suspend { handleStartServiceAction(cause) }
            }
        }
        action?.invoke()
    }

    suspend fun handleSyncState() {
        runLock.withLock {
            // Only startService leaves PENDING outside the lock, while it waits for VPN consent.
            if (runState == RunState.PENDING) return
            // Neither call throws; no answer reads as 0, a stopped tunnel.
            Service.bind()
            val before = runTime
            runTime = Service.getRunTime()
            // A revoke may be reported for it after this (revokeEnds).
            if (before != 0L && runTime == 0L) endedRunTime = before
            // Found gone, it is not known why (a revoke, a death): FoundGone, which
            // the rules start nothing over; found up, it is the system's.
            if (runTime == 0L) emit(RunState.STOP, RunCause.FoundGone) else emit(RunState.START, RunCause.System)
        }
    }

    // A start waiting for consent stays PENDING: it binds a fresh :remote when it commits.
    suspend fun handleRemoteDied() {
        val lost = runLock.withLock {
            runTime = 0
            (runState == RunState.START).also {
                if (it) emit(RunState.STOP, RunCause.System)
            }
        }
        when (stepAfterRemoteDeath(lost) { recoveryBudget.tryAcquire() }) {
            RemoteDeathStep.RECOVER -> startRecovery()
            RemoteDeathStep.PAUSED -> GlobalState.log("Tunnel recovery paused: too many restarts")
            RemoteDeathStep.NOTHING -> Unit
        }
    }

    // True when a recovery start went out. A stop since the job fired has disarmed it.
    suspend fun handleRecoveryCheck(): Boolean {
        handleSyncState()
        val lost = runLock.withLock { runState == RunState.STOP && RecoveryJob.isArmed }
        return lost && recoverTunnel()
    }

    // Under runLock so it lands after, never before, a start committing now.
    suspend fun disarmRecovery() {
        runLock.withLock { RecoveryJob.cancel() }
        tunnelPhase.cancelRestore()
    }

    private suspend fun recoverTunnel(): Boolean {
        if (!recoveryBudget.tryAcquire()) {
            GlobalState.log("Tunnel recovery paused: too many restarts")
            return false
        }
        startRecovery()
        return true
    }

    // A start like the person's: it binds the restarted :remote, loads the core and
    // applies the last profile (Dart's start when Flutter runs, the headless one else).
    private suspend fun startRecovery() {
        GlobalState.log("Recovering the tunnel")
        val restore = tunnelPhase.restoreStarted()
        GlobalState.launch {
            delay(LifecycleTimeouts.RESTORE_PHASE_MS)
            tunnelPhase.restoreTimedOut(restore)
        }
        handleStartServiceAction(RunCause.System, restoring = true)
    }

    // A START left behind by a service that died unseen would reject every later start.
    private suspend fun dropStaleStartLocked() {
        if (runState != RunState.START) return
        Service.bind()
        runTime = Service.queryRunTime() ?: return
        if (runTime == 0L) emit(RunState.STOP, RunCause.System)
    }

    // With Flutter attached, Dart queues the request and checks the state when it runs;
    // checking here would drop a start that follows a stop Dart has not run yet.
    // [restoring]: a recovery start, or a rebuild, which shows no toast.
    suspend fun handleStartServiceAction(cause: RunCause, restoring: Boolean = false) {
        if (flutterEngine != null) {
            // Dart sets up the start itself; a staged headless start must not linger for a later one.
            StagedStart.clear()
            tilePlugin?.handleStart(restoring, handedOver.handOver(start = true, cause = cause), cause)
            return
        }
        runLock.withLock {
            dropStaleStartLocked()
            if (runState != RunState.STOP) {
                // Staged for this start, which does not happen: not for a later one.
                StagedStart.clear()
                return
            }
            startServiceWithPref(cause, restoring)
        }
    }

    // session is the run time a service-destroyed report belongs to; 0 when the stop is not such a report.
    suspend fun handleStopServiceAction(cause: RunCause, session: Long = 0L) {
        if (session == 0L) tunnelPhase.cancelRestore()
        runLock.withLock {
            // The person's off holds whether this report or a sync that found
            // the run gone came first; the stop below may find it stale.
            if (cause == RunCause.Revoke && revokeEnds(session, runTime, endedRunTime)) {
                // A start launched since the sync found the run gone does not run.
                lifecycle.cancelStarts(cause)
                revokeListener?.invoke()
            }
            val stale = session != 0L && session != runTime
            // A revoke disarms recovery; a late report about an earlier tunnel must not
            // stop or disarm the one running now. A fresh UI process knows no tunnel.
            if (session != 0L && (!stale || runState != RunState.START)) RecoveryJob.cancel()
            if (stale) return
            if (flutterEngine != null) {
                // A headless start still setting up is ours to cancel: Dart does not know it.
                lifecycle.cancelStarts(cause)
                tilePlugin?.handleStop(handedOver.handOver(start = false, cause = cause))
                return
            }
            // A profile staged for a start the stop cancels is not for a later one.
            StagedStart.clear()
            // A stop during PENDING still cancels the start that is waiting to commit.
            if (runState == RunState.STOP) {
                // Nothing runs, but a start asked for before may still wait for
                // runLock: it does not run after a stop asked for. A report that
                // a service went is no such stop.
                if (session == 0L) lifecycle.cancelStarts(cause)
                return
            }
            RunToasts.stopping(cause)
            stopService(cause)
        }
    }

    // A network rule's profile switch handed to Dart, which may stop and start the
    // tunnel for it: the number Dart's calls name it by.
    fun handOverRebuild(cause: RunCause): Long = handedOver.handOverRebuild(cause)

    // Dart's start, numbered [request]: one handed over carries that request's
    // cause, any other is the person's. [rebuild]: replace a running VPN in place.
    fun handleStartService(request: Long? = null, rebuild: Boolean = false) {
        val ticket = lifecycle.startTicket()
        val cause = handedOver.claim(request, start = true)
        val appPlugin = flutterEngine?.plugin<AppPlugin>()
        if (appPlugin != null) {
            appPlugin.requestStartPermissions {
                startService(ticket, cause, request = request, rebuild = rebuild)
            }
            return
        }
        startService(ticket, cause, request = request, rebuild = rebuild)
    }

    // Dart's stop, numbered as its start is. [rebuild]: Dart's start follows.
    fun handleStopService(request: Long? = null, rebuild: Boolean = false) {
        stopService(handedOver.claim(request, start = false), request, rebuild)
    }

    private fun startServiceWithPref(cause: RunCause, restoring: Boolean) {
        val ticket = lifecycle.startTicket()
        lifecycle.launch {
            runLock.withLock {
                if (lifecycle.isCancelled(ticket) || runState != RunState.STOP) {
                    return@launch
                }
                // All of what was staged at once: a refused start later drops only
                // what is staged after this one.
                val staged = StagedStart.take().takeIf { it.hasConfig(GlobalState.application.filesDir) } ?: Staged()
                sharedState = withStaged(GlobalState.application.sharedState, staged)
                // PENDING from here: a second tap neither starts again nor reads the
                // tunnel as off, and a stop cancels this start. The core is waited
                // for outside runLock, as a stop must not wait for a start.
                emit(RunState.PENDING, cause)
                lifecycle.launch {
                    // Every way out but the start itself goes back to STOP.
                    var starting = false
                    try {
                        starting = HeadlessStart.setUp(cause, ticket, restoring, staged)
                    } finally {
                        if (!starting) settleRefusedStart(ticket, cause)
                    }
                }
            }
        }
    }

    // A start without the app that will not go on: back from PENDING, unless a stop
    // has settled the state since.
    internal fun settleRefusedStart(ticket: Long, cause: RunCause) {
        if (runState == RunState.PENDING) emit(RunState.STOP, lifecycle.endedBy(ticket, cause))
    }

    suspend fun syncState() {
        Service.updateNotificationParams(
            NotificationParams(
                title = sharedState.currentProfileName,
                stopText = sharedState.stopText,
                pirateIcon = GlobalState.application.isPirateIconEnabled(),
                locale = sharedState.locale,
                liveUpdate = sharedState.liveUpdate,
            )
        )
    }

    // The consent phase shows only while Android's dialog is really up.
    private suspend fun prepareVpn(): Boolean {
        val asking = VpnService.prepare(GlobalState.application) != null
        if (asking) tunnelPhase.consentAsked()
        return try {
            appPlugin?.prepareVpn() ?: !asking
        } finally {
            if (asking) tunnelPhase.consentAnswered()
        }
    }

    // [pending]: a start without the app, PENDING since it began setting up,
    // whose tunnel is built with the options it [planned] with its config
    // (HeadlessStart): never the shared state, which the app may sync with
    // another profile's meanwhile. Dart's start builds it from the state Dart
    // synced for it.
    internal fun startService(
        ticket: Long,
        cause: RunCause,
        pending: Boolean = false,
        request: Long? = null,
        planned: Planned? = null,
        rebuild: Boolean = false,
    ) {
        lifecycle.launch {
            if (!enterPending(ticket, cause, pending, request, rebuild)) return@launch
            var settled = false
            try {
                val options = (if (pending) planned?.options else sharedState.vpnOptions) ?: return@launch
                // The consent dialog stays open as long as the user leaves it, so it is awaited
                // outside runLock; PENDING keeps other starts and stops out meanwhile.
                // A rule's start that waited on the dialog, open as long as the
                // person leaves it, goes on only if the rules still want it.
                if (options.enable && !prepareVpn() || engineStartCheck.refuses(cause)) return@launch
                // The tunnel is built with [built] and its app set saved, the
                // same options; commitStartLocked checks the ticket, so a stop
                // that came while a start without the app waited for its turn
                // ends it there.
                val commit: suspend (VpnOptions?) -> Unit = { built ->
                    runLock.withLock {
                        settled = true
                        commitStartLocked(ticket, cause, built, request)
                    }
                }
                planned?.takeIf { pending }?.let { establishPlanned(it, commit) } ?: commit(options)
            } finally {
                if (!settled && runState == RunState.PENDING) {
                    settleUncommittedStart(ticket, cause, request)
                }
                if (!settled && rebuildRecovery.startDisarms(started = false)) RecoveryJob.cancel()
            }
        }
    }

    private suspend fun settleUncommittedStart(ticket: Long, cause: RunCause, request: Long?) {
        runLock.withLock {
            if (runState != RunState.PENDING) return
            val cancelled = lifecycle.isCancelled(ticket)
            val replacing = pendingReplacing
            pendingReplacing = false
            if (replacing && !cancelled) {
                emit(RunState.START, lifecycle.endedBy(ticket, cause), request, byStart = true)
                return
            }
            if (replacing && cancelled) {
                Service.stopService()
                runTime = 0
            }
            emit(RunState.STOP, lifecycle.endedBy(ticket, cause), request, byStart = true)
        }
    }

    private suspend fun enterPending(
        ticket: Long,
        cause: RunCause,
        pending: Boolean,
        request: Long?,
        rebuild: Boolean,
    ): Boolean = runLock.withLock {
        if (!pending) dropStaleStartLocked()
        val replacing = !pending && rebuild && runState == RunState.START
        val ready = !lifecycle.isCancelled(ticket) && when {
            pending -> runState == RunState.PENDING
            replacing -> true
            else -> runState == RunState.STOP
        }
        if (ready) {
            pendingReplacing = replacing
            emit(RunState.PENDING, cause, request, byStart = true)
        } else if (pending && runState == RunState.PENDING) {
            pendingReplacing = false
            // Stopped meanwhile: the core's listeners stop and the state goes back.
            closeCoreListeners("start-cancelled")
            emit(RunState.STOP, lifecycle.endedBy(ticket, cause), request, byStart = true)
        }
        ready
    }

    // A stop requested while the consent dialog was open has cancelled the ticket.
    private suspend fun commitStartLocked(ticket: Long, cause: RunCause, options: VpnOptions?, request: Long?): Boolean {
        val replacing = pendingReplacing
        pendingReplacing = false
        var started = false
        try {
            if (!lifecycle.isCancelled(ticket) && options != null) {
                runTime = startRemote(options, previous = runTime, replacing = replacing)
                started = runTime != 0L
                if (started) {
                    RecoveryJob.schedule()
                    GlobalState.application.saveTunnelAccessControl(options.accessControlProps)
                } else {
                    Service.startError()?.let(RunToasts::startFailed)
                }
            } else if (replacing && lifecycle.isCancelled(ticket)) {
                Service.stopService()
                runTime = 0
            }
        } finally {
            if (rebuildRecovery.startDisarms(started)) RecoveryJob.cancel()
            if (started) {
                emit(RunState.START, cause, request, byStart = true)
            } else if (replacing && !lifecycle.isCancelled(ticket) && options == null) {
                emit(RunState.START, lifecycle.endedBy(ticket, cause), request, byStart = true)
            } else {
                emit(RunState.STOP, lifecycle.endedBy(ticket, cause), request, byStart = true)
            }
        }
        return started
    }

    // Says why the tunnel did not start (the core could not open it, say): to
    // the app when it is there, else in a toast.
    @Volatile
    var startFailureListener: ((String) -> Unit)? = null

    // [rebuild]: Dart's start follows, and recovery stays armed until it settles.
    private fun stopService(cause: RunCause, request: Long? = null, rebuild: Boolean = false) {
        lifecycle.cancelStarts(cause)
        // A stop from Dart ends a restore too, even with nothing running yet.
        tunnelPhase.cancelRestore()
        lifecycle.launch {
            runLock.withLock {
                if (rebuildRecovery.stopDisarms(rebuild)) RecoveryJob.cancel()
                val stopPendingReplace = runState == RunState.PENDING && pendingReplacing
                if (runState != RunState.START && !stopPendingReplace) {
                    return@launch
                }
                pendingReplacing = false
                try {
                    emit(RunState.PENDING, cause, request)
                    // Only a stop known to have happened is STOP: one :remote did not
                    // confirm is asked about once more (a fresh :remote, bound if the
                    // old one died, runs nothing). Still unknown, or still running, it
                    // stays START: the person can stop again, and a network-rule
                    // rebuild waiting for STOP gives up rather than start over it.
                    val after = Service.stopService() ?: run {
                        Service.bind()
                        Service.queryRunTime()
                    }
                    if (after == 0L) {
                        runTime = 0
                        emit(RunState.STOP, cause, request)
                    } else {
                        GlobalState.log("Stop not confirmed by :remote; the tunnel is taken as running")
                    }
                } finally {
                    if (runState == RunState.PENDING) emit(RunState.START, cause, request)
                }
            }
        }
    }
}

// No reply is not a failed start: the start may still land, so it is cancelled
// behind itself to leave both processes stopped. On an in-place rebuild, a
// timed-out query is accepted only when :remote reports a newer runTime.
private suspend fun startRemote(options: VpnOptions, previous: Long, replacing: Boolean): Long {
    Service.startService(options, previous)?.let { return it }
    val current = Service.queryRunTime()
    val confirmed = current != null && current != 0L
    if (confirmed && (!replacing || current > previous)) return current
    Service.stopService()
    return 0L
}

// Whether this check (State.engineStartCheck) refuses a start of [cause]: a
// rule's start the rules no longer want; any other start goes on.
private fun ((Long) -> Boolean)?.refuses(cause: RunCause): Boolean {
    if (cause !is RunCause.Engine || this?.invoke(cause.decision) != false) return false
    GlobalState.log("network-rules: decision ${cause.decision} no longer wants its start")
    return true
}
