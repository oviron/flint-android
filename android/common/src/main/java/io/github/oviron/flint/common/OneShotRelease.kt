package io.github.oviron.flint.common

// Releases something once, however often and from wherever it is asked: a
// broadcast receiver is unregistered by the flow that registered it and may
// already be gone with the service that held it, which Android reports as
// IllegalArgumentException("Receiver not registered").
class OneShotRelease(private val release: () -> Unit) {
    private var released = false

    // True when this call released it; a second call, or a release the
    // system already did, does nothing.
    @Synchronized
    fun run(): Boolean {
        if (released) return false
        released = true
        return try {
            release()
            true
        } catch (_: IllegalArgumentException) {
            false
        }
    }
}
