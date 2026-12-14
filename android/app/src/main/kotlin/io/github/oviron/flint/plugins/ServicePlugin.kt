package io.github.oviron.flint.plugins

import android.content.Context
import io.github.oviron.flint.RunState
import io.github.oviron.flint.Service
import io.github.oviron.flint.State
import io.github.oviron.flint.common.Components
import io.github.oviron.flint.common.PendingCalls
import io.github.oviron.flint.invokeMethodOnMainThread
import io.github.oviron.flint.models.SharedState
import io.github.oviron.flint.common.gson
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.filter
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Semaphore
import kotlinx.coroutines.sync.withPermit

// Method-name constants, mirrored on the Dart side in
// lib/plugins/method_names.dart. Renames here MUST land in the same PR
// as the Dart-side rename, or the bridge silently breaks.
private object ServiceMethod {
    const val INIT = "init"
    const val SHUTDOWN = "shutdown"
    const val INVOKE_ACTION = "invokeAction"
    const val GET_RUN_TIME = "getRunTime"
    const val SYNC_STATE = "syncState"
    const val START = "start"
    const val STOP = "stop"
    // Dart's name for it; it kills :remote for a library swap (Service.killForLibrarySwap).
    const val REQUEST_STOP = "requestStop"
    const val EVENT = "event"
    const val CRASH = "crash"
    const val RUN_STATE = "runState"
    const val TUNNEL_PHASE = "tunnelPhase"
    const val START_FAILED = "startFailed"
}

class ServicePlugin : FlutterPlugin, MethodChannel.MethodCallHandler,
    CoroutineScope by CoroutineScope(SupervisorJob() + Dispatchers.Default) {
    private lateinit var flutterMethodChannel: MethodChannel
    private var appContext: Context? = null
    @Volatile
    private var attached = false
    private var runStateJob: Job? = null
    private val pendingCalls = PendingCalls<String>()

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        appContext = flutterPluginBinding.applicationContext
        attached = true
        flutterMethodChannel = MethodChannel(
            flutterPluginBinding.binaryMessenger, "${Components.PACKAGE_NAME}/service"
        )
        flutterMethodChannel.setMethodCallHandler(this)
        State.startFailureListener = { error ->
            launchAttachedMain { flutterMethodChannel.invokeMethod(ServiceMethod.START_FAILED, error) }
        }
    }

    override fun onDetachedFromEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        attached = false
        State.startFailureListener = null
        appContext = null
        pendingCalls.failAll()
        runStateJob?.cancel()
        runStateJob = null
        flutterMethodChannel.setMethodCallHandler(null)
    }

    private fun launchAttachedMain(action: suspend () -> Unit) {
        launch(Dispatchers.Main) {
            if (attached) action()
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) = when (call.method) {
        ServiceMethod.INIT -> handleInit(result)
        ServiceMethod.SHUTDOWN -> handleShutdown(result)
        ServiceMethod.INVOKE_ACTION -> handleInvokeAction(call, result)
        ServiceMethod.GET_RUN_TIME -> handleGetRunTime(result)
        ServiceMethod.SYNC_STATE -> handleSyncState(call, result)
        ServiceMethod.START -> handleStart(call, result)
        ServiceMethod.STOP -> handleStop(call, result)
        ServiceMethod.REQUEST_STOP -> handleRequestStop(result)
        else -> result.notImplemented()
    }

    private fun handleRequestStop(result: MethodChannel.Result) {
        launch {
            Service.killForLibrarySwap()
            launchAttachedMain { result.success(true) }
        }
    }

    private fun handleInvokeAction(call: MethodCall, result: MethodChannel.Result) {
        val data = call.arguments<String>()
        if (data == null) {
            result.error("NULL_ARG", "invokeAction expects a String payload", null)
            return
        }
        // null is Dart's "no reply": a call :remote cannot answer, or an unbind, gets it at once.
        // Its session, taken now: a shutdown that comes before it is sent ends it.
        val session = Service.session
        val call = pendingCalls.register { launchAttachedMain { result.success(it) } }
        launch {
            Service.invokeAction(data, call, failed = { call(null) }, sendIf = call::sendIfOpen, session = session)
                .onFailure { call(null) }
        }
    }

    private fun handleShutdown(result: MethodChannel.Result) {
        Service.unbind()
        result.success(true)
    }

    // The argument is the call's number, or {request, rebuild} when rebuilding
    // a running VPN in place without tearing down the old TUN first.
    private fun handleStart(call: MethodCall, result: MethodChannel.Result) {
        val (request, rebuild) = when (val args = call.arguments) {
            is Number -> args.toLong() to false
            is Map<*, *> -> (args["request"] as? Number)?.toLong() to (args["rebuild"] == true)
            else -> null to false
        }
        State.handleStartService(request, rebuild = rebuild)
        result.success(true)
    }

    private fun handleStop(call: MethodCall, result: MethodChannel.Result) {
        // {request, rebuild}: [rebuild] when Dart's start follows.
        State.handleStopService(
            call.argument<Number>("request")?.toLong(),
            rebuild = call.argument<Boolean>("rebuild") == true,
        )
        result.success(true)
    }

    val semaphore = Semaphore(10)

    fun handleSendEvent(value: String?) {
        launchAttachedMain {
            semaphore.withPermit {
                flutterMethodChannel.invokeMethod(ServiceMethod.EVENT, value)
            }
        }
    }

    private fun onServiceDisconnected(message: String) {
        pendingCalls.failAll()
        if (attached) {
            flutterMethodChannel.invokeMethodOnMainThread<Any>(ServiceMethod.CRASH, message)
        }
    }

    private fun handleSyncState(call: MethodCall, result: MethodChannel.Result) {
        val data = call.arguments<String>()
        if (data == null) {
            result.error("NULL_ARG", "syncState expects a String payload", null)
            return
        }
        State.sharedState = gson.fromJson(data, SharedState::class.java)
        launch {
            State.syncState()
            launchAttachedMain { result.success("") }
        }
    }


    // The service owns run state; Dart mirrors it. Without this push Dart only
    // learned about a start/stop it initiated itself, so a tile toggle, a revoke
    // or a failed profile apply left the UI disagreeing with the tile.
    // PENDING is not pushed: Dart would read it as stopped in the middle of a start.
    private fun startRunStatePush() {
        runStateJob?.cancel()
        runStateJob = launch {
            launch {
                // «Waiting for Android's permission» / «Restoring…» on Home.
                State.tunnelPhaseFlow.collect {
                    launchAttachedMain {
                        flutterMethodChannel.invokeMethod(
                            ServiceMethod.TUNNEL_PHASE,
                            it.name.lowercase(),
                        )
                    }
                }
            }
            // With the number of Dart's call it settles, if any: news of an
            // earlier call is told from the answer to the last.
            State.runStateFlow.filter { it.state != RunState.PENDING }.collect {
                val runTime = if (it.state == RunState.START) State.runTime else 0L
                launchAttachedMain {
                    flutterMethodChannel.invokeMethod(
                        ServiceMethod.RUN_STATE,
                        mapOf("runTime" to runTime, "request" to it.request, "start" to it.byStart),
                    )
                }
            }
        }
    }

    fun handleInit(result: MethodChannel.Result) {
        Service.bind()
        launch {
            Service.setEventListener {
                handleSendEvent(it)
            }.onSuccess {
                launchAttachedMain { result.success("") }
            }.onFailure {
                launchAttachedMain { result.success(it.message) }
            }
        }
        Service.onServiceDisconnected = ::onServiceDisconnected
        // A regular unbind (shutdown at a core restart) runs no disconnect handler.
        Service.onUnbound = pendingCalls::failAll
        startRunStatePush()
    }

    private fun handleGetRunTime(result: MethodChannel.Result) {
        launch {
            State.handleSyncState()
            launchAttachedMain { result.success(State.runTime) }
        }
    }
}
