package io.github.oviron.flint

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.VpnService
import android.os.PowerManager
import android.provider.Settings
import androidx.core.content.edit
import androidx.core.net.toUri
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.RemoteDeathStep
import io.github.oviron.flint.common.stepAfterRemoteDeath
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.common.LifecycleSequencer
import io.github.oviron.flint.common.CorePortAt
import io.github.oviron.flint.common.corePortAt
import io.github.oviron.flint.common.LocalPort
import io.github.oviron.flint.common.mayListen
import io.github.oviron.flint.common.portStarts
import io.github.oviron.flint.common.portsAfter
import io.github.oviron.flint.common.RecoveryBudget
import io.github.oviron.flint.common.TunnelPhase
import io.github.oviron.flint.common.TunnelPhaseTracker
import io.github.oviron.flint.common.shouldShowStartToast
import io.github.oviron.flint.common.tileRefreshes
import io.github.oviron.flint.common.tileRefreshesOnRefusedStart
import io.github.oviron.flint.common.shouldShowTileActionToast
import io.github.oviron.flint.models.SharedState
import io.github.oviron.flint.plugins.AppPlugin
import io.github.oviron.flint.plugins.TilePlugin
import io.github.oviron.flint.service.models.NotificationParams
import io.github.oviron.flint.service.models.VpnOptions
import io.github.oviron.flint.common.gson
import io.flutter.embedding.engine.FlutterEngine
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import java.io.File

private const val NATIVE_PREFS = "native_state"
private const val BATTERY_EXEMPTION_ASKED = "battery_exemption_asked"

// Asked once, when the app says so: after the first check of a started tunnel, so
// the system dialog does not cover it. OEM battery savers otherwise kill the tunnel.
fun requestBatteryExemptionOnce(activity: Activity) {
    val app = GlobalState.application
    val prefs = app.getSharedPreferences(NATIVE_PREFS, Context.MODE_PRIVATE)
    if (prefs.getBoolean(BATTERY_EXEMPTION_ASKED, false)) return
    val power = app.getSystemService(PowerManager::class.java) ?: return
    if (power.isIgnoringBatteryOptimizations(app.packageName)) return
    val intent = Intent(
        Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
        "package:${app.packageName}".toUri(),
    )
    activity.runOnUiThread {
        runCatching { activity.startActivity(intent) }
            .onSuccess { prefs.edit { putBoolean(BATTERY_EXEMPTION_ASKED, true) } }
            .onFailure { GlobalState.log("Battery exemption request failed: $it") }
    }
}

// A restore that has not settled by then stops being shown as one.
private const val RESTORE_PHASE_MS = 30_000L

enum class RunState {
    START, PENDING, STOP
}


object State {

    private val lifecycle = LifecycleSequencer(GlobalState)

    private val runLock = lifecycle.lock

    // A tunnel that dies on every start pauses instead of looping.
    private val recoveryBudget = RecoveryBudget(maxAttempts = 3, windowMs = 10 * 60_000L)

    var runTime: Long = 0

    // A UI process restarted without Flutter still needs the tile's profile name and collapse choice.
    @Volatile
    var sharedState: SharedState = GlobalState.application.sharedState
        set(value) {
            field = value
            VpnWidget.refresh()
        }

    // Staged by NetworkRulesController before a headless start so a cold boot
    // picks up the target profile's proxy selections, not the last profile's.
    @Volatile
    var pendingSelectedMap: Map<String, String>? = null

    @Volatile
    var pendingProfileName: String? = null

    val runStateFlow: MutableStateFlow<RunState> = MutableStateFlow(RunState.STOP)

    // What a tunnel that is not up yet waits for: Android's consent, or a restore after a drop.
    val tunnelPhaseFlow: MutableStateFlow<TunnelPhase> = MutableStateFlow(TunnelPhase.NONE)
    private val tunnelPhase = TunnelPhaseTracker { tunnelPhaseFlow.tryEmit(it) }

    init {
        GlobalState.launch {
            runStateFlow.collect {
                VpnWidget.refresh()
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
            try {
                Service.bind()
                runTime = Service.getRunTime()
                val runState = when (runTime == 0L) {
                    true -> RunState.STOP
                    false -> RunState.START
                }
                runStateFlow.tryEmit(runState)
            } catch (_: Exception) {
                runStateFlow.tryEmit(RunState.STOP)
            }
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

    // Answered from this process alone: when it already holds a live :remote with
    // the tunnel up, there is nothing to recover and nothing worth binding for.
    val isTunnelAlive: Boolean
        get() = runStateFlow.value == RunState.START && Service.isConnected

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
            pendingSelectedMap = null
            pendingProfileName = null
            tilePlugin?.handleStart(restoring)
            return
        }
        runLock.withLock {
            dropStaleStartLocked()
            if (runStateFlow.value != RunState.STOP) {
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
                tilePlugin?.handleStop()
                return
            }
            // A stop during PENDING still cancels the start that is waiting to commit.
            if (runStateFlow.value == RunState.STOP) {
                return
            }
            if (shouldShowTileActionToast(fromTile, sharedState.quickTileCollapsePanel)) {
                GlobalState.application.showToast(sharedState.stopTip)
            }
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
                val saved = GlobalState.application.sharedState
                sharedState = pendingProfileName?.let { saved.copy(currentProfileName = it) } ?: saved
                pendingProfileName = null
                setupAndStart(fromTile, ticket, restoring)
            }
        }
    }

    suspend fun syncState() {
        Service.updateNotificationParams(
            NotificationParams(
                title = sharedState.currentProfileName,
                stopText = sharedState.stopText,
                pirateIcon = GlobalState.application.isPirateIconEnabled(),
                locale = sharedState.locale,
            )
        )
    }

    private suspend fun setupAndStart(fromTile: Boolean, ticket: Long, restoring: Boolean) {
        val claim = claimPort() ?: return
        Service.bind()
        syncState()
        if (shouldShowStartToast(fromTile, sharedState.quickTileCollapsePanel, restoring)) {
            GlobalState.application.showToast(sharedState.startTip)
        }
        val initParams = mutableMapOf<String, Any>()
        initParams["home-dir"] = GlobalState.application.filesDir.path
        initParams["version"] = android.os.Build.VERSION.SDK_INT
        val initParamsString = gson.toJson(initParams)
        val params = sharedState.setupParams
        val pending = pendingSelectedMap
        pendingSelectedMap = null
        val effectiveParams = if (pending != null && params != null) {
            params.copy(selectedMap = pending)
        } else {
            params
        }
        val setupParamsString = gson.toJson(effectiveParams)
        Service.quickSetup(
            initParamsString,
            setupParamsString,
            onStarted = null,
            onResult = {
                if (it.isEmpty()) {
                    lifecycle.launch { startOnPort(claim, ticket) }
                } else {
                    // Refused, the core runs its default config, which opens no port.
                    CorePort.record(emptySet())
                    GlobalState.application.showToast(it)
                }
            },
        )
    }

    // The port a start opens: [ours] when it was free or ours, [verify] for «Только
    // порт», whose start is the core answering on it.
    private data class PortStart(val port: Int, val ours: Boolean, val at: CorePortAt, val verify: Boolean)

    // The core opens its port with the config, so the port is tried first unless our
    // core holds it already (CorePort). «Только порт» is its port: one another program
    // holds is no start, said in a toast as the tile says a start. With the VPN the port
    // is a side door: the start goes on, and the port is not taken as ours.
    // Null for no start.
    private suspend fun claimPort(): PortStart? {
        val options = sharedState.vpnOptions ?: return PortStart(0, false, CorePortAt(0, false, "*"), verify = false)
        val (free, at) = withContext(Dispatchers.IO) {
            // The port, LAN and bind address of the very config quickSetup loads.
            val yaml = runCatching {
                File(GlobalState.application.filesDir, "config.yaml").readText()
            }.getOrDefault("")
            val at = corePortAt(yaml, fallbackPort = options.port)
            mayListen(at.port, at.lan, CorePort.owned(), at.bindAddress) to at
        }
        if (free || options.enable) return PortStart(at.port, free, at, verify = !options.enable)
        refusePort(at.port)
        return null
    }

    // The core took the config: «Только порт» runs only if the core answers on its port
    // (a bind the probe did not try, UDP or IPv6, may have failed); then the port is
    // ours if it was free, and the service starts.
    private suspend fun startOnPort(claim: PortStart, ticket: Long) {
        val answers = !claim.verify || claim.port <= 0 || withContext(Dispatchers.IO) {
            LocalPort.answers(claim.port, claim.at.lan, claim.at.bindAddress)
        }
        if (!portStarts(claim.verify, answers)) {
            CorePort.record(emptySet())
            refusePort(claim.port)
            return
        }
        CorePort.record(portsAfter(claim.port, taken = !claim.ours))
        startService(ticket)
    }

    private fun refusePort(port: Int) {
        GlobalState.log("port $port is taken by another program")
        if (tileRefreshesOnRefusedStart()) TileService.refresh()
        GlobalState.application.showToast(
            sharedState.portTakenTip.ifEmpty { "Port $port is taken" },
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

    private fun startService(ticket: Long) {
        lifecycle.launch {
            if (!enterPending(ticket)) return@launch
            var settled = false
            try {
                val options = sharedState.vpnOptions ?: return@launch
                // The consent dialog stays open as long as the user leaves it, so it is awaited
                // outside runLock; PENDING keeps other starts and stops out meanwhile.
                if (options.enable && !prepareVpn()) return@launch
                val started = runLock.withLock {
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

    private suspend fun enterPending(ticket: Long): Boolean = runLock.withLock {
        dropStaleStartLocked()
        val ready = !lifecycle.isCancelled(ticket) && runStateFlow.value == RunState.STOP
        if (ready) runStateFlow.tryEmit(RunState.PENDING)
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
                }
            }
        } finally {
            runStateFlow.tryEmit(if (started) RunState.START else RunState.STOP)
        }
        return started
    }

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
                    runTime = Service.stopService()
                    runStateFlow.tryEmit(RunState.STOP)
                } finally {
                    if (runStateFlow.value == RunState.PENDING) {
                        runStateFlow.tryEmit(RunState.START)
                    }
                }
            }
        }
    }
}



