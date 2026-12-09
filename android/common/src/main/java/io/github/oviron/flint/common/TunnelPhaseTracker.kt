package io.github.oviron.flint.common

// What a tunnel that is not up yet waits for, beyond PENDING: the VPN consent dialog, or a
// restore after the tunnel died.
enum class TunnelPhase { NONE, CONSENT, RESTORING }

// A restore ends when the tunnel is up, when its start failed (PENDING then STOP), when the
// person stops it, or on its own timeout. Consent shows over a restore and gives it back.
// [onRestoreFailed] hears only of a start that failed.
class TunnelPhaseTracker(
    private val onRestoreFailed: () -> Unit = {},
    private val onChange: (TunnelPhase) -> Unit,
) {
    private var consent = false
    private var restore = 0L
    private var restoring = false
    private var sawPending = false

    var phase = TunnelPhase.NONE
        private set

    @Synchronized
    fun consentAsked() {
        consent = true
        publish()
    }

    @Synchronized
    fun consentAnswered() {
        consent = false
        publish()
    }

    // Returns the restore's id for its timeout.
    @Synchronized
    fun restoreStarted(): Long {
        restoring = true
        sawPending = false
        publish()
        return ++restore
    }

    @Synchronized
    fun restoreTimedOut(id: Long) {
        if (id != restore) return
        endRestore()
    }

    @Synchronized
    fun cancelRestore() = endRestore()

    @Synchronized
    fun runStateChanged(started: Boolean, pending: Boolean) {
        if (!restoring) return
        when {
            pending -> sawPending = true
            started -> endRestore()
            sawPending -> {
                endRestore()
                onRestoreFailed()
            }
        }
    }

    private fun endRestore() {
        restoring = false
        sawPending = false
        publish()
    }

    private fun publish() {
        val next = when {
            consent -> TunnelPhase.CONSENT
            restoring -> TunnelPhase.RESTORING
            else -> TunnelPhase.NONE
        }
        if (next == phase) return
        phase = next
        onChange(next)
    }
}
