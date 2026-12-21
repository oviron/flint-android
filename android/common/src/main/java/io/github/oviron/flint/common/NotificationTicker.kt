package io.github.oviron.flint.common

import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.filter
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.mapNotNull
import kotlinx.coroutines.flow.merge
import kotlinx.coroutines.flow.onStart

// Emits params whenever a visible notification refresh is due. The ticker only
// runs while the screen is on — with it off nobody can read the traffic text,
// and an always-on tick would wake the service process all night. A single
// onStart emission still guarantees the initial startForeground update, and a
// params change (start/stop, profile switch) refreshes even with the screen off.
@OptIn(ExperimentalCoroutinesApi::class)
fun <P : Any> notificationRefreshFlow(
    screenOn: Flow<Boolean>,
    params: Flow<P?>,
    tickMillis: Long,
    isScreenInteractive: () -> Boolean = { true },
): Flow<P> {
    // Tick independently of ACTION_SCREEN_ON delivery (OEM freezers can delay
    // screen-on broadcasts to :remote); skip refreshes while non-interactive.
    // coroutine delay does not wake a sleeping CPU.
    val screenEdge = screenOn.distinctUntilChanged().filter { it }.map { Unit }
    val periodic = tickerFlow(tickMillis, tickMillis).filter { isScreenInteractive() }
    val ticks = merge(screenEdge, periodic).onStart { emit(Unit) }
    return combine(ticks, params) { _, p -> p }.mapNotNull { it }
}
