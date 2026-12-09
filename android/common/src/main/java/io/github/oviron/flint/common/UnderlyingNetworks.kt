package io.github.oviron.flint.common

// The networks under the VPN by identity: another Wi-Fi of the same kind is
// another network, and the VPN's own coming and going is none of them.
class UnderlyingNetworks {
    private val handles = sortedSetOf<Long>()

    // The identity after [handle] came; null when it changed nothing.
    @Synchronized
    fun available(handle: Long): String? = if (handles.add(handle)) id() else null

    // The identity after [handle] went; null when it changed nothing.
    @Synchronized
    fun lost(handle: Long): String? = if (handles.remove(handle)) id() else null

    // The identity now, for one who starts listening late.
    @Synchronized
    fun current(): String = id()

    private fun id(): String = handles.joinToString(",")
}
