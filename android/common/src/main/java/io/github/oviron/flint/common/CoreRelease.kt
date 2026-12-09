package io.github.oviron.flint.common

// How a stop goes with the core, in order: take no new connections, take
// the tunnel down, then close the connections still open, so none can be
// opened again through a tunnel still up. Done in :remote itself, the one
// path of every stop (the app, the tile, a network rule), so a port-only
// client is not left talking through the proxy port.
suspend fun stopWithCore(
    call: suspend (method: String) -> Unit,
    stopService: suspend () -> Unit,
) {
    call("stopListener")
    stopService()
    call("closeAllConnections")
}
