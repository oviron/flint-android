package io.github.oviron.flint.common.modules

import io.github.oviron.flint.common.GlobalState

interface ModuleLoaderScope {
    fun <T : Module> install(module: T): T
}

interface ModuleLoader {
    // Installs the modules [moduleLoader] lists, in order, on the caller's
    // thread: they are installed when it returns, and the first that fails
    // throws to the caller (a start the system refuses to put in the
    // foreground fails the start this way).
    fun load()

    // Uninstalls what load installed, the last first, a module whose install
    // failed included.
    fun cancel()
}

// The modules [block] lists, made afresh for each load. A loader belongs to one
// service: load and cancel hold its lock, so a cancel never lands in the middle
// of a load and each runs once per load (the service's RunGate orders its
// start with its teardown on top of this; onDestroy cancels outside the gate).
fun moduleLoader(block: ModuleLoaderScope.() -> Unit): ModuleLoader = object : ModuleLoader {
    private val lock = Any()
    private val installed = mutableListOf<Module>()
    private var loaded = false

    override fun load() {
        synchronized(lock) { loadLocked() }
    }

    private fun loadLocked() {
        if (loaded) return
        loaded = true
        val modules = mutableListOf<Module>()
        object : ModuleLoaderScope {
            override fun <T : Module> install(module: T): T = module.also(modules::add)
        }.block()
        for (module in modules) {
            installed += module
            module.install()
        }
    }

    override fun cancel() {
        synchronized(lock) { cancelLocked() }
    }

    private fun cancelLocked() {
        if (!loaded) return
        loaded = false
        // One that fails must not keep the rest, or the teardown after it, from running.
        installed.asReversed().forEach { module ->
            runCatching { module.uninstall() }
                .onFailure { GlobalState.log("${module.javaClass.simpleName} uninstall failed: $it") }
        }
        installed.clear()
    }
}
