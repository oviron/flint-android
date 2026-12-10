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
import io.github.oviron.flint.common.Logger
import io.github.oviron.flint.common.MemoryTrimGate
import io.github.oviron.flint.common.ServiceDelegate
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.common.buildHostLogAction
import io.github.oviron.flint.common.chunkedForAidl
import io.github.oviron.flint.common.intent
import io.github.oviron.flint.common.isOwnVpnNetwork
import io.github.oviron.flint.common.stopWithCore
import io.github.oviron.flint.common.telemetry.TelemetryFiles
import io.github.oviron.flint.service.State.delegate
import io.github.oviron.flint.service.models.NotificationParams
import io.github.oviron.flint.service.models.VpnOptions
import io.github.oviron.libmihomo.Clash
import io.github.oviron.libmihomo.InvokeInterface
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withTimeoutOrNull
import org.json.JSONObject
import java.io.File
import java.util.UUID
import kotlin.coroutines.resume

// Core load plus establish() retries; stays under the app's 15 s wait so a slow start still reports back.
private const val START_TIMEOUT_MS = 12_000L

class RemoteService : Service(),
    CoroutineScope by CoroutineScope(SupervisorJob() + Dispatchers.Default) {

    // The app waits for each reply, so requests only overlap after it gave up on one.
    private val lifecycle = LifecycleSequencer(this)

    // onTrimMemory arrives on the main thread; a Go GC there would stall it.
    private val memoryTrim = MemoryTrimGate {
        launch { if (Clash.isLoaded()) Clash.forceGC() }
    }

    override fun onCreate() {
        super.onCreate()
        LibraryLoader.load(this)
        armCrashOutput()
        registerComponentCallbacks(memoryTrim)
        // :remote owns libclash.so → direct JNI, no IPC.
        // Guard against unloaded Clash so log calls don't amplify a failed init
        // into a service-killing crash loop.
        Logger.installRemoteForward { level, tag, payload ->
            if (!Clash.isLoaded()) return@installRemoteForward
            Clash.invokeAction(buildHostLogAction(level, tag, payload)) { _ -> }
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
        Clash.invokeAction(action) { _ -> }
    }

    private fun handleStopService(result: IResultInterface) {
        lifecycle.cancelStarts()
        lifecycle.launch {
            lifecycle.lock.withLock {
                val core = Clash.isLoaded()
                stopWithCore(
                    call = { if (core) callCore(it) },
                    stopService = {
                        delegate?.useService { service ->
                            service.stop()
                            delegate?.unbind()
                        }
                    },
                )
                delegate = null
                State.runTime = 0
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
                Clash.invokeAction(action) { if (cont.isActive) cont.resume(Unit) }
            }
        }
    }

    private fun handleServiceDisconnected(message: String) {
        GlobalState.log("Background service disconnected: $message")
        delegate = null
        // The tunnel is gone (revoke, system kill, crash). Leaving runTime set
        // makes getRunTime() — the state every consumer treats as the truth —
        // report a tunnel that no longer exists.
        State.runTime = 0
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
                State.options = options
                val nextIntent = when (options.enable) {
                    true -> VpnService::class.intent
                    false -> CommonService::class.intent
                }
                delegate?.unbind()
                delegate = ServiceDelegate(nextIntent, ::handleServiceDisconnected) { binder ->
                    when (binder) {
                        is VpnService.LocalBinder -> binder.getService()
                        is CommonService.LocalBinder -> binder.getService()
                        else -> throw IllegalArgumentException("Invalid binder type")
                    }
                }
                State.starting = true
                val error = startDelegate()
                State.startError = error
                val started = error == null
                if (!started) {
                    delegate?.unbind()
                    delegate = null
                    State.runTime = 0
                    result.onResult(0)
                    return@withLock
                }
                State.runTime = when (runTime != 0L) {
                    true -> runTime
                    false -> System.currentTimeMillis()
                }
                result.onResult(State.runTime)
            }
        }
    }

    // Starts the bound service: null when it started, else why not.
    private suspend fun startDelegate(): String? = try {
        delegate?.bind()
        val outcome = delegate?.useService(START_TIMEOUT_MS) { service ->
            service.start()
        }
        if (outcome == null) NO_START else outcome.getOrElse { it.message ?: NO_START }
    } finally {
        State.starting = false
    }

    private val binder = object : IRemoteInterface.Stub() {
        override fun invokeAction(data: String, callback: ICallbackInterface) {
            Clash.invokeAction(data) {
                launch {
                    runCatching {
                        val chunks = it?.chunkedForAidl() ?: listOf()
                        for ((index, chunk) in chunks.withIndex()) {
                            suspendCancellableCoroutine { cont ->
                                callback.onResult(
                                    chunk,
                                    index == chunks.lastIndex,
                                    object : IAckInterface.Stub() {
                                        override fun onAck() {
                                            cont.resume(Unit)
                                        }
                                    },
                                )
                            }
                        }
                    }
                }
            }
        }

        override fun quickSetup(
            initParamsString: String,
            setupParamsString: String,
            callback: ICallbackInterface,
            onStarted: IVoidInterface
        ) {
            Clash.quickSetup(initParamsString, setupParamsString) {
                launch {
                    runCatching {
                        val chunks = it?.chunkedForAidl() ?: listOf()
                        for ((index, chunk) in chunks.withIndex()) {
                            suspendCancellableCoroutine { cont ->
                                callback.onResult(
                                    chunk,
                                    index == chunks.lastIndex,
                                    object : IAckInterface.Stub() {
                                        override fun onAck() {
                                            cont.resume(Unit)
                                        }
                                    },
                                )
                            }
                        }
                    }
                }
            }
            onStarted()
        }

        override fun updateNotificationParams(params: NotificationParams?) {
            State.notificationParamsFlow.tryEmit(params)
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
            GlobalState.log("RemoveEventListener ${eventListener == null}")
            when (eventListener != null) {
                true -> Clash.setEventListener { event ->
                    launch {
                        runCatching {
                            val id = UUID.randomUUID().toString()
                            val chunks = event?.chunkedForAidl() ?: listOf()
                            for ((index, chunk) in chunks.withIndex()) {
                                suspendCancellableCoroutine { cont ->
                                    eventListener.onEvent(
                                        id,
                                        chunk,
                                        index == chunks.lastIndex,
                                        object : IAckInterface.Stub() {
                                            override fun onAck() {
                                                cont.resume(Unit)
                                            }
                                        },
                                    )
                                }
                            }
                        }
                    }
                }

                false -> Clash.setEventListener(null as InvokeInterface?)
            }
        }

        override fun getRunTime(): Long {
            return State.runTime
        }

        override fun isTunnelUp(): Boolean = tunnelUp()

        // Library hot-swap: kill :remote so the next bind reloads the (possibly new) core
        // .so via a fresh onCreate. The caller stops the VpnService first, so no foreground
        // tunnel is orphaned. Killing the process is the only reliable cross-OEM way to drop
        // an already-mapped JNI .so (it cannot be unloaded in-process).
        override fun requestStop() {
            GlobalState.log("requestStop: killing :remote for library swap")
            Process.killProcess(Process.myPid())
        }

        override fun getLoadedCore(): String = LoadedCore.describe(this@RemoteService)

        override fun getStartError(): String? = State.startError
    }

    // More than the run time: the service that runs it is alive, and for the VPN the
    // system still has our VPN network (gone on a revoke, a crash of the tunnel or
    // an establish that did not hold). One binder call to the system, no core call.
    private fun tunnelUp(): Boolean {
        if (State.runTime == 0L) return false
        val service = delegate?.serviceState?.value?.first ?: return false
        if (service.destroyed) return false
        return State.options?.enable != true || ownVpnNetworkUp()
    }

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

    override fun onBind(intent: Intent?): IBinder {
        return binder
    }

    override fun onDestroy() {
        GlobalState.log("Remote service destroy")
        unregisterComponentCallbacks(memoryTrim)
        super.onDestroy()
    }
}

private const val CORE_CALL_MS = 2_000L

private const val NO_START = "the service did not start"
