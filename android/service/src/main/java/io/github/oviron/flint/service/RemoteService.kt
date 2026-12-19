package io.github.oviron.flint.service

import android.annotation.SuppressLint
import android.app.Service
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.os.IBinder
import android.os.Process
import androidx.core.content.getSystemService
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.LifecycleSequencer
import io.github.oviron.flint.common.LifecycleTimeouts
import io.github.oviron.flint.common.awaitAnswer
import io.github.oviron.flint.common.Logger
import io.github.oviron.flint.common.MemoryTrimGate
import io.github.oviron.flint.common.ServiceDelegate
import io.github.oviron.flint.common.SessionGate
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.common.buildHostLogAction
import io.github.oviron.flint.common.chunkedForAidl
import io.github.oviron.flint.common.sendChunks
import io.github.oviron.flint.common.intent
import io.github.oviron.flint.common.isOwnVpnNetwork
import io.github.oviron.flint.common.stopWithCore
import io.github.oviron.flint.common.telemetry.TelemetryFiles
import io.github.oviron.flint.service.models.NotificationParams
import io.github.oviron.flint.service.models.VpnOptions
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withTimeoutOrNull
import org.json.JSONObject
import java.io.File
import java.util.UUID
import kotlin.coroutines.resume

class RemoteService : Service(),
    CoroutineScope by CoroutineScope(SupervisorJob() + Dispatchers.Default) {

    companion object {
        // The process's one session: the services RemoteService starts read it too.
        internal val session = RemoteSession()

        // Which of the app's sessions are over. The process's, not this
        // service's: a regular restart of the core keeps :remote and may make a
        // new RemoteService, while a call of the old session is still on its way.
        private val appSessions = SessionGate()
    }

    // The app waits for each reply, so requests only overlap after it gave up on one.
    private val lifecycle = LifecycleSequencer(this)

    // onTrimMemory arrives on the main thread; a Go GC there would stall it.
    private val memoryTrim = MemoryTrimGate {
        launch {
            val core = CoreRegistry.current
            if (core.isLoaded()) core.forceGc()
        }
    }

    override fun onCreate() {
        super.onCreate()
        LibraryLoader.load(this)
        armCrashOutput()
        registerComponentCallbacks(memoryTrim)
        // :remote owns the native core -> direct JNI, no IPC.
        // Guard against unloaded core so log calls don't amplify a failed init
        // into a service-killing crash loop.
        Logger.installRemoteForward { level, tag, payload ->
            val core = CoreRegistry.current
            if (!core.isLoaded()) return@installRemoteForward
            core.invokeAction(buildHostLogAction(level, tag, payload)) { _ -> }
        }
    }

    // The core writes a fatal panic to crash.log beside debug.log once it knows
    // that folder. Dart sets it when the app opens; a start from the tile or at
    // boot has no Dart, so :remote sets it first. The same path again is a no-op
    // in the core, so Dart's later call changes nothing.
    private fun armCrashOutput() {
        val dir = TelemetryFiles.logDirectory(this) ?: return
        dir.mkdirs()
        val action = JSONObject().apply {
            put("id", "logpath-${UUID.randomUUID()}")
            put("method", "setLogFilePath")
            put("data", File(dir, SharedFiles.DEBUG_LOG).absolutePath)
        }.toString()
        CoreRegistry.current.invokeAction(action) { _ -> }
    }

    private fun handleStopService(result: IResultInterface) {
        lifecycle.cancelStarts()
        lifecycle.launch {
            lifecycle.lock.withLock {
                val core = CoreRegistry.current.isLoaded()
                stopWithCore(
                    call = { if (core) callCore(it) },
                    stopService = { session.delegate?.useService { service -> service.stop() } },
                )
                session.end()
                result.onResult(0)
            }
        }
    }

    // One core action with no data; waits for its answer, at most a while.
    private suspend fun callCore(method: String) {
        val action = JSONObject().apply {
            put("id", "stop-$method-${UUID.randomUUID()}")
            put("method", method)
            put("data", "")
        }.toString()
        withTimeoutOrNull(CORE_CALL_MS) {
            suspendCancellableCoroutine { cont ->
                CoreRegistry.current.invokeAction(action) { if (cont.isActive) cont.resume(Unit) }
            }
        }
    }

    // The tunnel is gone (revoke, system kill, crash). Leaving runTime set
    // makes getRunTime() — the state every consumer treats as the truth —
    // report a tunnel that no longer exists.
    private fun handleServiceDisconnected(which: ServiceDelegate<IBaseService>, message: String) {
        val current = session.lost(which)
        GlobalState.log("Background service disconnected${if (current) "" else " (replaced)"}: $message")
    }

    private fun serviceDelegate(options: VpnOptions): ServiceDelegate<IBaseService> {
        val intent = if (options.enable) VpnService::class.intent else CommonService::class.intent
        lateinit var created: ServiceDelegate<IBaseService>
        created = ServiceDelegate(intent, { handleServiceDisconnected(created, it) }) { binder ->
            when (binder) {
                is VpnService.LocalBinder -> binder.getService()
                is CommonService.LocalBinder -> binder.getService()
                else -> throw IllegalArgumentException("Invalid binder type")
            }
        }
        return created
    }

    private fun handleStartService(options: VpnOptions, runTime: Long, result: IResultInterface) {
        val ticket = lifecycle.startTicket()
        lifecycle.launch {
            lifecycle.lock.withLock {
                // A stop that arrived after this start, while it waited for the lock, wins.
                if (lifecycle.isCancelled(ticket)) {
                    result.onResult(0)
                    return@withLock
                }
                val reusable = session.reusableVpnDelegate(options.enable)
                val previousRunTime = session.runTime
                session.options = options
                val delegate = reusable ?: serviceDelegate(options).also(session::replace)
                session.starting = true
                var error = startDelegate()
                // On an in-place rebuild, advance runTime so Dart and State recognize a new
                // tunnel generation and refresh tunnel-apps.json instead of looping rebuilds.
                val started = when {
                    reusable != null -> maxOf(System.currentTimeMillis(), previousRunTime + 1)
                    runTime != 0L -> runTime
                    else -> System.currentTimeMillis()
                }
                // A service lost while it started ended the run already.
                if (error == null && !session.started(delegate, started)) error = LOST_WHILE_STARTING
                session.startError = error
                if (error != null) {
                    session.end()
                    result.onResult(0)
                    return@withLock
                }
                result.onResult(started)
            }
        }
    }

    // Starts the bound service: null when it started, else why not.
    private suspend fun startDelegate(): String? = try {
        val delegate = session.delegate
        delegate?.bind()
        val outcome = delegate?.useService(LifecycleTimeouts.SERVICE_START_MS) { service ->
            service.start()
        }
        if (outcome == null) NO_START else outcome.getOrElse { it.message ?: NO_START }
    } finally {
        session.starting = false
    }

    private val binder = object : IRemoteInterface.Stub() {
        override fun invokeAction(data: String, session: Long, callback: ICallbackInterface) {
            appSessions.runIfCurrent(session) {
                CoreRegistry.current.invokeAction(data) {
                    sendChunked("invokeAction", it, callback.asBinder(), callback::onFailed, callback::onResult)
                }
            } ?: superseded("invokeAction", session, callback)
        }

        override fun quickSetup(
            initParamsString: String,
            setupParamsString: String,
            session: Long,
            callback: ICallbackInterface,
            onStarted: IVoidInterface
        ) {
            appSessions.runIfCurrent(session) {
                CoreRegistry.current.quickSetup(initParamsString, setupParamsString) {
                    sendChunked("quickSetup", it, callback.asBinder(), callback::onFailed, callback::onResult)
                }
            }?.also { onStarted() } ?: superseded("quickSetup", session, callback)
        }

        override fun endSession(session: Long) = appSessions.end(session)

        override fun updateNotificationParams(params: NotificationParams?) {
            session.notificationParams.value = params
        }


        override fun startService(
            options: VpnOptions,
            runtime: Long,
            result: IResultInterface,
        ) {
            GlobalState.log("remote startService")
            handleStartService(options, runtime, result)
        }

        override fun stopService(result: IResultInterface) {
            handleStopService(result)
        }

        override fun setEventListener(eventListener: IEventInterface?) {
            GlobalState.log(if (eventListener == null) "Event listener removed" else "Event listener set")
            when (eventListener != null) {
                true -> CoreRegistry.current.setEventListener { event ->
                    val id = UUID.randomUUID().toString()
                    sendChunked("event", event, eventListener.asBinder(), failed = {}) { chunk, last, ack ->
                        eventListener.onEvent(id, chunk, last, ack)
                    }
                }

                false -> CoreRegistry.current.setEventListener(null)
            }
        }

        override fun getRunTime(): Long = session.runTime

        override fun isTunnelUp(): Boolean = session.tunnelUp(::ownVpnNetworkUp)

        // Library hot-swap: kill :remote so the next bind reloads the (possibly new) core
        // .so via a fresh onCreate. The caller stops the VpnService first, so no foreground
        // tunnel is orphaned. Killing the process is the only reliable cross-OEM way to drop
        // an already-mapped JNI .so (it cannot be unloaded in-process).
        override fun killForLibrarySwap() {
            GlobalState.log("Killing :remote for a library swap")
            Process.killProcess(Process.myPid())
        }

        override fun getLoadedCore(): String = LoadedCore.describe(this@RemoteService)

        override fun getStartError(): String? = session.startError
    }

    // A call of a session the app ended: not run; the app already answered it.
    private fun superseded(what: String, session: Long, callback: ICallbackInterface) {
        GlobalState.log("$what of an ended session ($session) not run")
        runCatching { callback.onFailed("superseded: the app's session $session ended") }
    }

    // Whether the system has our VPN network: one binder call to it, no core call.
    // ownerUid is read only from Android 11 on: isOwnVpnNetwork checks the version.
    @SuppressLint("NewApi")
    private fun ownVpnNetworkUp(): Boolean {
        val connectivity = getSystemService<ConnectivityManager>() ?: return true
        val uid = Process.myUid()
        @Suppress("DEPRECATION") // allNetworks: the one call that lists a VPN network not in use by this process.
        return connectivity.allNetworks.any { network ->
            val caps = connectivity.getNetworkCapabilities(network) ?: return@any false
            isOwnVpnNetwork(
                Build.VERSION.SDK_INT,
                caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN),
                { caps.ownerUid },
                uid,
            )
        }
    }

    // Sends [data] to the app in chunks a binder call can carry, each once the app
    // acked the one before. The app's death ends the wait at once (awaitAnswer)
    // instead of leaving the coroutine waiting for an ack that never comes. A
    // reply that does not go whole, this service's scope cancelled included,
    // is answered to the app as [failed], so its call does not wait out its
    // timeout; a dead app is not news here, its death is reported apart.
    private fun sendChunked(
        what: String,
        data: String?,
        app: IBinder,
        failed: (String) -> Unit,
        send: (chunk: ByteArray, last: Boolean, ack: IAckInterface) -> Unit,
    ) {
        if (data == null) return
        launch {
            sendChunks(
                data.chunkedForAidl(),
                send = { chunk, last ->
                    app.awaitAnswer<Unit> { acked ->
                        send(chunk, last, object : IAckInterface.Stub() {
                            override fun onAck() = acked(Unit)
                        })
                    }
                },
            ) { reason ->
                if (!app.isBinderAlive) return@sendChunks
                GlobalState.log("$what: $reason")
                // Oneway: it does not wait; a binder that died meanwhile only throws.
                runCatching { failed(reason) }
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder {
        return binder
    }

    override fun onDestroy() {
        GlobalState.log("Remote service destroy")
        unregisterComponentCallbacks(memoryTrim)
        // Its log lines went to the core through this service; its coroutines
        // (replies in flight, core GCs) end with it.
        Logger.clearRemoteForward()
        cancel()
        super.onDestroy()
    }
}

private const val CORE_CALL_MS = 2_000L

private const val NO_START = "the service did not start"

private const val LOST_WHILE_STARTING = "the service went away while it started"
