package io.github.oviron.flint

import android.app.Activity
import android.os.Bundle
import io.github.oviron.flint.common.QuickAction
import io.github.oviron.flint.common.action

class TempActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        when (intent.action) {
            QuickAction.START.action -> State.request { handleStartServiceAction() }
            QuickAction.STOP.action -> State.request { handleStopServiceAction() }
            QuickAction.TOGGLE.action -> State.request { handleToggleAction() }
        }
        finish()
    }
}
