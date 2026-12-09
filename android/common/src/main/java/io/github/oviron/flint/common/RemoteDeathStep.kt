package io.github.oviron.flint.common

// What follows the death of :remote.
enum class RemoteDeathStep {
    // The tunnel was not running (stopped by hand, revoked): nothing to bring back.
    NOTHING,

    // The tunnel was running: start it again, which binds the restarted :remote,
    // loads the core and applies the last profile.
    RECOVER,

    // Too many recoveries lately: leave it stopped and say so.
    PAUSED,
}

// The watchdog brings back only a tunnel the person left running, and only a few
// times in a while (DECISIONS: «Восстановление VPN не воюет с пользователем»).
fun stepAfterRemoteDeath(wasRunning: Boolean, budget: () -> Boolean): RemoteDeathStep = when {
    !wasRunning -> RemoteDeathStep.NOTHING
    budget() -> RemoteDeathStep.RECOVER
    else -> RemoteDeathStep.PAUSED
}
