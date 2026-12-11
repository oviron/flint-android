package io.github.oviron.flint

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import io.github.oviron.flint.common.BroadcastAction
import io.github.oviron.flint.common.EXTRA_REVOKED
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
                val cause = destroyedBy(intent.getBooleanExtra(EXTRA_REVOKED, false))
                State.request { handleStopServiceAction(cause, session = session) }
            }
        }
    }
}

// Who ended the service :remote says went: a revoke (Disconnect in Android's
// VPN dialog, another VPN app) is an explicit off, which the rules do not undo
// until the network changes; any other end is the system's, after which the
// tunnel may be brought back.
internal fun destroyedBy(revoked: Boolean): RunCause = if (revoked) RunCause.Revoke else RunCause.System
