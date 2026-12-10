package io.github.oviron.flint

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import io.github.oviron.flint.common.BroadcastAction
import io.github.oviron.flint.common.EXTRA_RUN_TIME
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.RunCause
import io.github.oviron.flint.common.action

class BroadcastReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        when (intent?.action) {
            BroadcastAction.SERVICE_CREATED.action -> {
                GlobalState.log("Receiver service created")
                State.request { handleStartServiceAction(RunCause.System) }
            }

            BroadcastAction.SERVICE_DESTROYED.action -> {
                GlobalState.log("Receiver service destroyed")
                val session = intent.getLongExtra(EXTRA_RUN_TIME, 0L)
                State.request { handleStopServiceAction(RunCause.System, session = session) }
            }
        }
    }
}
