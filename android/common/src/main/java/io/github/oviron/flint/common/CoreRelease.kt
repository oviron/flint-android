package io.github.oviron.flint.common

// What a stop asks of the core before the service goes, in order: take no
// new connections, then close those still open. Done in :remote itself, so
// a stop from the tile or a network rule, with no Flutter to ask it, leaves
// no client talking through the proxy port.
val coreStopMethods = listOf("stopListener", "closeAllConnections")

suspend fun releaseCore(call: suspend (method: String) -> Unit) {
    for (method in coreStopMethods) call(method)
}
