package io.github.oviron.flint

import android.app.Activity
import android.os.Bundle
import io.github.oviron.flint.common.QuickAction
import io.github.oviron.flint.common.RunCause
import io.github.oviron.flint.common.action

class TempActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        when (intent.action) {
            QuickAction.START.action -> State.request { handleStartServiceAction(RunCause.User) }
            QuickAction.STOP.action -> State.request { handleStopServiceAction(RunCause.User) }
            QuickAction.TOGGLE.action -> State.request { handleToggleAction(RunCause.User) }
        }
        finish()
    }
}
