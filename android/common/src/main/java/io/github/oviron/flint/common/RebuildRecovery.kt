package io.github.oviron.flint.common

// Whether a stop or a start that did not come up disarms recovery. The app
// rebuilds a tunnel with a stop and a start of its own: until that start
// settles, recovery stays armed, so a UI process that dies in between leaves
// the tunnel to recovery instead of off.
class RebuildRecovery {
    private var rebuilding = false

    // [rebuild]: the app's start follows this stop.
    @Synchronized
    fun stopDisarms(rebuild: Boolean): Boolean {
        rebuilding = rebuild
        return !rebuild
    }

    // A start settled; one of a rebuild that did not come up leaves nothing to recover.
    @Synchronized
    fun startDisarms(started: Boolean): Boolean {
        val disarms = rebuilding && !started
        rebuilding = false
        return disarms
    }
}
