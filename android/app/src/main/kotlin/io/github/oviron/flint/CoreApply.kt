package io.github.oviron.flint

import io.github.oviron.flint.common.CoreAsk
import io.github.oviron.flint.common.CoreConfigApplier
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.quickSetupRefusal
import io.github.oviron.flint.common.setupConfigRefusal
import io.github.oviron.flint.models.SetupParams
import java.io.File

// The core applies config.yaml through here when the app does not ask itself:
// a start without the app and a network rule's switch.
internal object CoreApply {
    val applier = CoreConfigApplier(
        scope = GlobalState,
        readConfig = { File(GlobalState.application.filesDir, PendingConfig.NAME).readText() },
        ownedPorts = CorePort::owned,
        recordPorts = CorePort::record,
        log = GlobalState::log,
    )

    // Inits the core with config.yaml in [home]. [selected], a staged headless
    // start's picks, stands in for the saved ones.
    fun quickSetup(home: File, params: SetupParams?, selected: Map<String, String>?): CoreAsk {
        val initParams = mapOf("home-dir" to home.path, "version" to android.os.Build.VERSION.SDK_INT)
        val effective = if (selected != null && params != null) params.copy(selectedMap = selected) else params
        return CoreAsk(
            name = "quick setup",
            send = { onReply ->
                Service.quickSetup(gson.toJson(initParams), gson.toJson(effective), onStarted = null, onResult = onReply)
            },
            refusal = ::quickSetupRefusal,
        )
    }

    // Has the running core apply config.yaml again, with [selectedMap] for its picks.
    fun setupConfig(id: String, selectedMap: Map<String, String>): CoreAsk {
        val data = gson.toJson(mapOf("selected-map" to selectedMap))
        val envelope = gson.toJson(mapOf("id" to id, "method" to "setupConfig", "data" to data))
        return CoreAsk(
            name = "setupConfig $id",
            send = { onReply -> Service.invokeAction(envelope, onReply) },
            refusal = ::setupConfigRefusal,
        )
    }
}
