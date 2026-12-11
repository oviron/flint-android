package io.github.oviron.flint

import android.app.Application
import android.content.Context
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.LogForwarder
import io.github.oviron.flint.common.Logger
import io.github.oviron.flint.common.buildHostLogAction
import io.github.oviron.flint.telemetry.Telemetry
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob

class Application : Application() {

    // :main has no libclash.so; its lines go over AIDL to :remote, where the
    // core's log file is. Before :remote is bound they are dropped, not queued
    // in a coroutine each that waits for a bind.
    private val logForwarder = LogForwarder(
        CoroutineScope(SupervisorJob() + Dispatchers.IO),
        connected = { Service.isConnected },
        capacity = LOG_BACKLOG,
    ) { line -> Service.invokeAction(line, null) }

    override fun attachBaseContext(base: Context?) {
        super.attachBaseContext(base)
        GlobalState.init(this)
        Logger.installRemoteForward { level, tag, payload ->
            logForwarder.offer(buildHostLogAction(level, tag, payload))
        }
    }

    // Every process (main and :remote) comes through here.
    override fun onCreate() {
        super.onCreate()
        Telemetry.init(this)
    }
}

// Lines waiting for a slow :remote; past this the oldest go.
private const val LOG_BACKLOG = 256
