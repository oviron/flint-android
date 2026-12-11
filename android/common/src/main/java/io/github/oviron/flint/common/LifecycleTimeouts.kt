package io.github.oviron.flint.common

// How long the app and :remote wait for each other on a start or a stop. They
// hang together: :remote has to answer before the app stops waiting, or a slow
// start that worked reads as one that never answered. Change them here only.
object LifecycleTimeouts {
    // The app's wait for :remote to answer a start or a stop: the core loads,
    // the tunnel comes down.
    const val RUN_STATE_MS = 15_000L

    // Room :remote keeps to send its answer after its own wait ends.
    const val REPLY_MARGIN_MS = 3_000L

    // :remote's wait for the service it starts (VpnService, CommonService): the
    // app's wait less the room to answer, so it follows any change to that one.
    const val SERVICE_START_MS = RUN_STATE_MS - REPLY_MARGIN_MS

    // A question about the tunnel: one binder call, no core call.
    const val TUNNEL_QUERY_MS = 2_000L

    // A recovery that has not settled by then stops being shown as one: it
    // binds :remote again, then runs a start.
    const val RESTORE_PHASE_MS = 2 * RUN_STATE_MS
}
