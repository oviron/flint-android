package io.github.oviron.flint

import io.github.oviron.flint.common.CoreAsk
import io.github.oviron.flint.common.CoreConfigApplier
import io.github.oviron.flint.common.CorePorts
import io.github.oviron.flint.common.Delivery
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.common.deliveryOf
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.quickSetupRefusal
import io.github.oviron.flint.common.setupConfigRefusal
import io.github.oviron.flint.models.SetupParams
import java.io.File
import java.util.concurrent.atomic.AtomicBoolean

// The core applies config.yaml through here when the app does not ask itself:
// a start without the app and a network rule's switch.
internal object CoreApply {
    val applier = CoreConfigApplier(
        scope = GlobalState,
        readConfig = { File(GlobalState.application.filesDir, PendingConfig.NAME).readText() },
        ports = object : CorePorts {
            override fun owned() = CorePort.owned()

            override fun record(ports: Set<Int>) = CorePort.record(ports)
        },
        log = GlobalState::log,
    )

    // Inits the core with config.yaml in [home], with the picks in [params].
    fun quickSetup(home: File, params: SetupParams?): CoreAsk {
        val initParams = mapOf("home-dir" to home.path, "version" to android.os.Build.VERSION.SDK_INT)
        return CoreAsk(
            name = "quick setup",
            send = { onReply ->
                delivered { entered ->
                    Service.quickSetup(gson.toJson(initParams), gson.toJson(params), null, onReply, entered)
                }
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
            send = { onReply -> delivered { entered -> Service.invokeAction(envelope, onReply, entered) } },
            refusal = ::setupConfigRefusal,
        )
    }

    private suspend fun delivered(call: suspend (entered: () -> Unit) -> Result<Unit>): Delivery {
        val entered = AtomicBoolean(false)
        val result = call { entered.set(true) }
        return deliveryOf(result, entered.get())
    }
}
