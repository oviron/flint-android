package io.github.oviron.flint.common

import android.content.Intent
import android.os.IBinder
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.filterNotNull
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout
import java.util.concurrent.atomic.AtomicBoolean

class ServiceDelegate<T>(
    private val intent: Intent,
    private val onServiceDisconnected: ((String) -> Unit)? = null,
    // Every unbind, asked for or not: calls still waiting on the service
    // will get no reply through it (a regular unbind runs no disconnect).
    private val onUnbound: (() -> Unit)? = null,
    private val interfaceCreator: (IBinder) -> T,
) : CoroutineScope by CoroutineScope(SupervisorJob() + Dispatchers.Default) {

    private val _bindingState = AtomicBoolean(false)

    private var _serviceState = MutableStateFlow<Pair<T?, String>?>(null)

    val serviceState: StateFlow<Pair<T?, String>?> = _serviceState

    // bind and unbind come from any thread (a caller, the binding's own
    // coroutine on a disconnect): the lock keeps one binding job at a time.
    private val lock = Any()
    private var job: Job? = null

    private fun handleBind(data: Pair<IBinder?, String>) {
        data.first?.let {
            _serviceState.value = Pair(interfaceCreator(it), data.second)
        } ?: run {
            _serviceState.value = Pair(null, data.second)
            unbind()
            onServiceDisconnected?.invoke(data.second)
            _bindingState.set(false)
        }
    }

    fun bind() = synchronized(lock) {
        if (_bindingState.compareAndSet(false, true)) {
            job?.cancel()
            job = null
            _serviceState.value = null
            job = launch {
                try {
                    GlobalState.application.bindServiceFlow(intent).collect { handleBind(it) }
                } catch (e: CancellationException) {
                    throw e
                } catch (e: Exception) {
                    // Nothing was bound, so nothing disconnected: calls fail at once
                    // with why instead of each waiting out its timeout, and the next
                    // bind tries again.
                    GlobalState.log("Bind failed: $e")
                    _serviceState.value = Pair(null, e.message ?: "bind failed")
                    _bindingState.set(false)
                }
            }
        }
    }

    suspend inline fun <R> useService(
        timeoutMillis: Long = 5000, crossinline block: suspend (T) -> R
    ): Result<R> = useBound(serviceState, timeoutMillis, block)

    fun unbind() {
        synchronized(lock) {
            if (_bindingState.compareAndSet(true, false)) {
                job?.cancel()
                job = null
                _serviceState.value = null
            }
        }
        onUnbound?.invoke()
    }

    // For a delegate that is done with for good: unbinds it and ends its scope,
    // which would otherwise outlive it. unbind alone keeps it for a later bind.
    fun close() {
        unbind()
        cancel()
    }
}

// Runs [block] on the service once [state] has bound it. A null that [block]
// returns is its answer, not an unbound service: only a missing binder fails.
// A caller cancelled meanwhile stops; a service not bound in time is a failure.
@PublishedApi
internal suspend inline fun <T, R> useBound(
    state: StateFlow<Pair<T?, String>?>,
    timeoutMillis: Long,
    crossinline block: suspend (T) -> R,
): Result<R> = runCatchingCancellable {
    withTimeout(timeoutMillis) {
        val (service, reason) = state.filterNotNull().first()
        if (service == null) throw IllegalStateException(reason)
        withContext(Dispatchers.Default) { block(service) }
    }
}
