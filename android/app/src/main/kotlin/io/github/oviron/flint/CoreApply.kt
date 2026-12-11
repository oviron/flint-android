package io.github.oviron.flint

import io.github.oviron.flint.common.ConfigCoordinator
import io.github.oviron.flint.common.CoreAsk
import io.github.oviron.flint.common.CoreConfigApplier
import io.github.oviron.flint.common.CorePorts
import io.github.oviron.flint.common.Delivery
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.common.deliveryOf
import io.github.oviron.flint.common.fencedApplied
import io.github.oviron.flint.common.withGeneration
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.quickSetupRefusal
import io.github.oviron.flint.common.setupConfigRefusal
import io.github.oviron.flint.models.SetupParams
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.withTimeoutOrNull
import java.io.File
import java.util.concurrent.atomic.AtomicBoolean

// The UI process's way to the core for what it runs: every apply, the app's
// and those without it, is a turn of [coordinator] and asks the core through
// [applier].
internal object CoreApply {
    val applier = CoreConfigApplier(
        readConfig = { File(GlobalState.application.filesDir, PendingConfig.NAME).readText() },
        ports = object : CorePorts {
            override fun owned() = CorePort.owned()

            override fun record(ports: Set<Int>) = CorePort.record(ports)
        },
        log = GlobalState::log,
    )

    val coordinator = ConfigCoordinator(GlobalState.application.pendingConfig(), GlobalState, CorePort::record, ::fence)

    // Inits the core with config.yaml in [home], with the picks in [params],
    // as [generation].
    fun quickSetup(home: File, params: SetupParams?, generation: Long): CoreAsk {
        val initParams = mapOf("home-dir" to home.path, "version" to android.os.Build.VERSION.SDK_INT)
        val setup = withGeneration(gson.toJson(params ?: emptyMap<String, String>()), generation)
        return CoreAsk(
            name = "quick setup $generation",
            send = { onReply ->
                delivered { entered ->
                    Service.quickSetup(gson.toJson(initParams), setup, null, onReply, entered)
                }
            },
            refusal = ::quickSetupRefusal,
        )
    }

    // Has the running core apply config.yaml again as [generation], with
    // [selectedMap] for its picks.
    fun setupConfig(id: String, selectedMap: Map<String, String>, generation: Long): CoreAsk =
        action(id, "setupConfig", gson.toJson(mapOf("selected-map" to selectedMap)), generation)

    // The running core's [method] (setupConfig, updateConfig) with [data], the
    // JSON of its params as Dart's core calls send it, as [generation].
    fun action(id: String, method: String, data: String, generation: Long): CoreAsk {
        val numbered = withGeneration(data, generation)
        val envelope = gson.toJson(mapOf("id" to id, "method" to method, "data" to numbered))
        return CoreAsk(
            name = "$method $id",
            send = { onReply -> delivered { entered -> Service.invokeAction(envelope, onReply, entered) } },
            refusal = ::setupConfigRefusal,
        )
    }

    // Fences the core at [generation]: no apply numbered below it is taken
    // after this answer, and an apply in progress is waited for. The
    // generation the core runs; null without an answer.
    private suspend fun fence(generation: Long): Long? {
        Service.bind()
        val reply = CompletableDeferred<String>()
        val data = gson.toJson(mapOf("generation" to generation))
        val envelope = gson.toJson(mapOf("id" to "fence-$generation", "method" to "fenceConfig", "data" to data))
        if (Service.invokeAction(envelope, { reply.complete(it) }).isFailure) return null
        return withTimeoutOrNull(CoreConfigApplier.REPLY_TIMEOUT_MS) { reply.await() }?.let(::fencedApplied)
    }

    private suspend fun delivered(call: suspend (entered: () -> Unit) -> Result<Unit>): Delivery {
        val entered = AtomicBoolean(false)
        val result = call { entered.set(true) }
        return deliveryOf(result, entered.get())
    }
}
