package io.github.oviron.flint

import android.net.VpnService
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.RemoteDeathStep
import io.github.oviron.flint.common.stepAfterRemoteDeath
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.common.LifecycleSequencer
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
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.withLock

// A restore that has not settled by then stops being shown as one.
private const val RESTORE_PHASE_MS = 30_000L

enum class RunState {
    START, PENDING, STOP
}

// The locks of the UI process and their order. A coroutine holding one takes
// only a lock below it; work that needs another lock is launched apart
// (LifecycleSequencer.launch), and a launched coroutine waiting for a lock does
// not hold its parent's.
//   ProfileApplier.hotMutex: one hot switch at a time.
//     → ConfigApplyLock.mutex: config.yaml, the applied profile and the core's
//       answer, for the app's apply, a start without the app and a hot switch.
//   State.runLock (LifecycleSequencer.lock): starts and stops. Never held together
//     with ConfigApplyLock.mutex: a start sets up the core in a coroutine of its
//     own (HeadlessStart), and the setup commits the start in another.
//   NetworkRulesController.mutex: the controller's own fields; a leaf, never
//     held across a State call or another lock.
//   ProfileApplier.hotSeq is no lock: a counter that drops a hot switch
//     superseded before its turn.
object State {

    internal val lifecycle = LifecycleSequencer(GlobalState)

    private val runLock = lifecycle.lock

    // A tunnel that dies on every start pauses instead of looping.
    private val recoveryBudget = RecoveryBudget(maxAttempts = 3, windowMs = 10 * 60_000L)

    // Written under runLock; ServicePlugin reads it without.
    @Volatile
    var runTime: Long = 0

    // A UI process restarted without Flutter still needs the tile's profile name and collapse choice.
    @Volatile
    var sharedState: SharedState = GlobalState.application.sharedState
        set(value) {
            field = value
            VpnWidget.refresh()
        }

    val runStateFlow: MutableStateFlow<RunState> = MutableStateFlow(RunState.STOP)

    // What a tunnel that is not up yet waits for: Android's consent, or a restore after a drop.
    val tunnelPhaseFlow: MutableStateFlow<TunnelPhase> = MutableStateFlow(TunnelPhase.NONE)
    private val tunnelPhase = TunnelPhaseTracker(onRestoreFailed = RecoveryNotice::show) {
        tunnelPhaseFlow.tryEmit(it)
    }

    init {
        GlobalState.launch {
            runStateFlow.collect {
                VpnWidget.refresh()
                if (it == RunState.START) RecoveryNotice.cancel()
                if (tileRefreshes(pending = it == RunState.PENDING)) TileService.refresh()
                tunnelPhase.runStateChanged(
                    started = it == RunState.START,
                    pending = it == RunState.PENDING,
                )
            }
        }
    }

    var flutterEngine: FlutterEngine? = null

    val appPlugin: AppPlugin?
        get() = flutterEngine?.plugin<AppPlugin>()

    val tilePlugin: TilePlugin?
        get() = flutterEngine?.plugin<TilePlugin>()

    // Entry points go through here so requests reach the lock, or Dart, in the order they were made.
    fun request(action: suspend State.() -> Unit) {
        lifecycle.launch { action() }
    }

    suspend fun handleToggleAction(fromTile: Boolean = false) {
        // A UI process started without Flutter reads STOP until it asks the service.
        if (flutterEngine == null) handleSyncState()
        var action: (suspend () -> Unit)?
        runLock.withLock {
            dropStaleStartLocked()
            action = when (runStateFlow.value) {
                RunState.PENDING -> null
                RunState.START -> suspend { handleStopServiceAction(fromTile) }
                RunState.STOP -> suspend { handleStartServiceAction(fromTile) }
            }
        }
        action?.invoke()
    }

    suspend fun handleSyncState() {
        runLock.withLock {
            // Only startService leaves PENDING outside the lock, while it waits for VPN consent.
            if (runStateFlow.value == RunState.PENDING) return
            // Neither call throws; no answer reads as 0, a stopped tunnel.
            Service.bind()
            runTime = Service.getRunTime()
            runStateFlow.tryEmit(if (runTime == 0L) RunState.STOP else RunState.START)
        }
    }

    // A start waiting for consent stays PENDING: it binds a fresh :remote when it commits.
    suspend fun handleRemoteDied() {
        val lost = runLock.withLock {
            runTime = 0
            (runStateFlow.value == RunState.START).also {
                if (it) runStateFlow.tryEmit(RunState.STOP)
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
        val lost = runLock.withLock { runStateFlow.value == RunState.STOP && RecoveryJob.isArmed }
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
            delay(RESTORE_PHASE_MS)
            tunnelPhase.restoreTimedOut(restore)
        }
        handleStartServiceAction(restoring = true)
    }

    // A START left behind by a service that died unseen would reject every later start.
    private suspend fun dropStaleStartLocked() {
        if (runStateFlow.value != RunState.START) return
        Service.bind()
        runTime = Service.queryRunTime() ?: return
        if (runTime == 0L) runStateFlow.tryEmit(RunState.STOP)
    }

    // With Flutter attached, Dart queues the request and checks the state when it runs;
    // checking here would drop a start that follows a stop Dart has not run yet.
    // [restoring]: a recovery start, which shows no toast.
    suspend fun handleStartServiceAction(fromTile: Boolean = false, restoring: Boolean = false) {
        if (flutterEngine != null) {
            // Dart sets up the start itself; a staged headless start must not linger for a later one.
            StagedStart.clear()
            tilePlugin?.handleStart(restoring)
            return
        }
        runLock.withLock {
            dropStaleStartLocked()
            if (runStateFlow.value != RunState.STOP) {
                // Staged for this start, which does not happen: not for a later one.
                StagedStart.clear()
                return
            }
            startServiceWithPref(fromTile, restoring)
        }
    }

    // session is the run time a service-destroyed report belongs to; 0 when the stop is not such a report.
    suspend fun handleStopServiceAction(fromTile: Boolean = false, session: Long = 0L) {
        if (session == 0L) tunnelPhase.cancelRestore()
        runLock.withLock {
            val stale = session != 0L && session != runTime
            // A revoke disarms recovery; a late report about an earlier tunnel must not
            // stop or disarm the one running now. A fresh UI process knows no tunnel.
            if (session != 0L && (!stale || runStateFlow.value != RunState.START)) RecoveryJob.cancel()
            if (stale) return
            if (flutterEngine != null) {
                // A headless start still setting up is ours to cancel: Dart does not know it.
                lifecycle.cancelStarts()
                tilePlugin?.handleStop()
                return
            }
            // A profile staged for a start the stop cancels is not for a later one.
            StagedStart.clear()
            // A stop during PENDING still cancels the start that is waiting to commit.
            if (runStateFlow.value == RunState.STOP) {
                return
            }
            RunToasts.stopping(fromTile)
            handleStopService()
        }
    }

    fun handleStartService() {
        val ticket = lifecycle.startTicket()
        val appPlugin = flutterEngine?.plugin<AppPlugin>()
        if (appPlugin != null) {
            appPlugin.requestStartPermissions {
                startService(ticket)
            }
            return
        }
        startService(ticket)
    }

    private fun startServiceWithPref(fromTile: Boolean, restoring: Boolean) {
        val ticket = lifecycle.startTicket()
        lifecycle.launch {
            runLock.withLock {
                if (lifecycle.isCancelled(ticket) || runStateFlow.value != RunState.STOP) {
                    return@launch
                }
                // All of what was staged at once: a refused start later drops only
                // what is staged after this one.
                val staged = StagedStart.take().takeIf { it.hasConfig(GlobalState.application.filesDir) } ?: Staged()
                sharedState = withStaged(GlobalState.application.sharedState, staged)
                // PENDING from here: a second tap neither starts again nor reads the
                // tunnel as off, and a stop cancels this start. The core is waited
                // for outside runLock, as a stop must not wait for a start.
                runStateFlow.tryEmit(RunState.PENDING)
                lifecycle.launch {
                    // Every way out but the start itself goes back to STOP.
                    var starting = false
                    try {
                        starting = HeadlessStart.setUp(fromTile, ticket, restoring, staged)
                    } finally {
                        if (!starting) settleRefusedStart()
                    }
                }
            }
        }
    }

    // A start without the app that will not go on: back from PENDING, unless a stop
    // has settled the state since.
    internal fun settleRefusedStart() {
        if (runStateFlow.value == RunState.PENDING) runStateFlow.tryEmit(RunState.STOP)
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

    // [pending]: a start without the app, PENDING since it began setting up.
    internal fun startService(ticket: Long, pending: Boolean = false) {
        lifecycle.launch {
            if (!enterPending(ticket, pending)) return@launch
            var settled = false
            try {
                val options = sharedState.vpnOptions ?: return@launch
                // The consent dialog stays open as long as the user leaves it, so it is awaited
                // outside runLock; PENDING keeps other starts and stops out meanwhile.
                if (options.enable && !prepareVpn()) return@launch
                runLock.withLock {
                    settled = true
                    commitStartLocked(ticket, options)
                }
            } finally {
                // Once settled, a PENDING seen here belongs to a later stop.
                if (!settled && runStateFlow.value == RunState.PENDING) {
                    runStateFlow.tryEmit(RunState.STOP)
                }
            }
        }
    }

    private suspend fun enterPending(ticket: Long, pending: Boolean): Boolean = runLock.withLock {
        if (!pending) dropStaleStartLocked()
        val from = if (pending) RunState.PENDING else RunState.STOP
        val ready = !lifecycle.isCancelled(ticket) && runStateFlow.value == from
        if (ready) {
            runStateFlow.tryEmit(RunState.PENDING)
        } else if (pending && runStateFlow.value == RunState.PENDING) {
            // Stopped meanwhile: the core's port closes and the state goes back.
            closeCoreListeners("start-cancelled")
            runStateFlow.tryEmit(RunState.STOP)
        }
        ready
    }

    // A stop requested while the consent dialog was open has cancelled the ticket.
    private suspend fun commitStartLocked(ticket: Long, options: VpnOptions): Boolean {
        var started = false
        try {
            if (!lifecycle.isCancelled(ticket)) {
                runTime = startRemote(options)
                started = runTime != 0L
                if (started) {
                    RecoveryJob.schedule()
                    GlobalState.application.saveTunnelAccessControl(options.accessControlProps)
                } else {
                    Service.startError()?.let(RunToasts::startFailed)
                }
            }
        } finally {
            runStateFlow.tryEmit(if (started) RunState.START else RunState.STOP)
        }
        return started
    }

    // Says why the tunnel did not start (the core could not open it, say): to
    // the app when it is there, else in a toast.
    @Volatile
    var startFailureListener: ((String) -> Unit)? = null

    // No reply is not a failed start: the start may still land, so it is cancelled
    // behind itself to leave both processes stopped.
    private suspend fun startRemote(options: VpnOptions): Long {
        Service.startService(options, runTime)?.let { return it }
        Service.queryRunTime()?.takeIf { it != 0L }?.let { return it }
        Service.stopService()
        return 0L
    }

    fun handleStopService() {
        lifecycle.cancelStarts()
        // A stop from Dart ends a restore too, even with nothing running yet.
        tunnelPhase.cancelRestore()
        lifecycle.launch {
            runLock.withLock {
                RecoveryJob.cancel()
                if (runStateFlow.value != RunState.START) {
                    return@launch
                }
                try {
                    runStateFlow.tryEmit(RunState.PENDING)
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
                        runStateFlow.tryEmit(RunState.STOP)
                    } else {
                        GlobalState.log("Stop not confirmed by :remote; the tunnel is taken as running")
                    }
                } finally {
                    if (runStateFlow.value == RunState.PENDING) {
                        runStateFlow.tryEmit(RunState.START)
                    }
                }
            }
        }
    }
}
