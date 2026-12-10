package io.github.oviron.flint

import io.github.oviron.flint.common.ProcessDiedException
import io.github.oviron.flint.common.ServiceDelegate
import io.github.oviron.flint.common.awaitAnswer
import io.github.oviron.flint.common.formatString
import io.github.oviron.flint.common.intent
import io.github.oviron.flint.service.IAckInterface
import io.github.oviron.flint.service.ICallbackInterface
import io.github.oviron.flint.service.IEventInterface
import io.github.oviron.flint.service.IRemoteInterface
import io.github.oviron.flint.service.IResultInterface
import io.github.oviron.flint.service.IVoidInterface
import io.github.oviron.flint.service.RemoteService
import io.github.oviron.flint.service.models.NotificationParams
import io.github.oviron.flint.service.models.VpnOptions

object Service {
    // Start loads the core and retries establish(), stop tears the tunnel down; 5 s is not enough on slow devices.
    private const val RUN_STATE_TIMEOUT_MS = 15_000L
    private const val TUNNEL_QUERY_MS = 2_000L

    private val delegate by lazy {
        ServiceDelegate<IRemoteInterface>(
            RemoteService::class.intent, ::handleServiceDisconnected
        ) {
            IRemoteInterface.Stub.asInterface(it)
        }
    }

    var onServiceDisconnected: ((String) -> Unit)? = null

    // The plugin goes first: Dart must drop the dead core before a recovery start reaches it.
    // Headless runs have no plugin, and their tunnel still needs recovering.
    private fun handleServiceDisconnected(message: String) {
        onServiceDisconnected?.invoke(message)
        State.request { handleRemoteDied() }
    }

    fun bind() {
        delegate.bind()
    }

    fun unbind() {
        delegate.unbind()
    }

    // A live binder to :remote in this process; no call, no bind.
    val isConnected: Boolean
        get() = delegate.serviceState.value?.first?.asBinder()?.isBinderAlive == true

    // What :remote finds running (RemoteService.tunnelUp); false when it did not answer.
    suspend fun isTunnelUp(): Boolean =
        delegate.useService(TUNNEL_QUERY_MS) { it.isTunnelUp }.getOrNull() == true

    // [entered] runs once a binder takes the call, so a caller can tell a call that
    // never left from one that timed out on its way (deliveryOf).
    suspend fun invokeAction(
        data: String,
        cb: ((result: String) -> Unit)?,
        entered: () -> Unit = {},
    ): Result<Unit> {
        val res = mutableListOf<ByteArray>()
        return delegate.useService {
            entered()
            it.invokeAction(
                data, object : ICallbackInterface.Stub() {
                    override fun onResult(
                        result: ByteArray?, isSuccess: Boolean, ack: IAckInterface?
                    ) {
                        res.add(result ?: byteArrayOf())
                        ack?.onAck()
                        if (isSuccess) {
                            cb?.let { cb ->
                                cb(res.formatString())
                            }
                        }
                    }
                })
        }
    }

    suspend fun quickSetup(
        initParamsString: String,
        setupParamsString: String,
        onStarted: (() -> Unit)?,
        onResult: ((result: String) -> Unit)?,
        entered: () -> Unit = {},
    ): Result<Unit> {
        val res = mutableListOf<ByteArray>()
        return delegate.useService {
            entered()
            it.quickSetup(
                initParamsString,
                setupParamsString,
                object : ICallbackInterface.Stub() {
                    override fun onResult(
                        result: ByteArray?, isSuccess: Boolean, ack: IAckInterface?
                    ) {
                        res.add(result ?: byteArrayOf())
                        ack?.onAck()
                        if (isSuccess) {
                            onResult?.let { cb ->
                                cb(res.formatString())
                            }
                        }
                    }
                },
                object : IVoidInterface.Stub() {
                    override fun invoke() {
                        onStarted?.let { onStarted ->
                            onStarted()
                        }
                    }
                }
            )
        }
    }

    suspend fun setEventListener(
        cb: ((result: String?) -> Unit)?
    ): Result<Unit> {
        val results = HashMap<String, MutableList<ByteArray>>()
        return delegate.useService {
            it.setEventListener(
                when (cb != null) {
                    true -> object : IEventInterface.Stub() {
                        override fun onEvent(
                            id: String, data: ByteArray?, isSuccess: Boolean, ack: IAckInterface?
                        ) {
                            if (results[id] == null) {
                                results[id] = mutableListOf()
                            }
                            results[id]?.add(data ?: byteArrayOf())
                            ack?.onAck()
                            if (isSuccess) {
                                cb(results[id]?.formatString())
                                results.remove(id)
                            }
                        }
                    }

                    false -> null
                })
        }
    }

    suspend fun updateNotificationParams(
        params: NotificationParams
    ): Result<Unit> {
        return delegate.useService {
            it.updateNotificationParams(params)
        }
    }

    // The answer of one call to :remote; fails at once when :remote dies first
    // (a library swap or a geo import kills it), else the stop it was answering
    // held the run lock for the whole timeout.
    private suspend fun IRemoteInterface.awaitResult(
        block: (IResultInterface) -> Unit
    ): Long = asBinder().awaitAnswer { answer ->
        block(object : IResultInterface.Stub() {
            override fun onResult(time: Long) = answer(time)
        })
    }

    // null when :remote did not answer in time; 0 when it answered that the start failed.
    suspend fun startService(options: VpnOptions, runTime: Long): Long? {
        return delegate.useService(RUN_STATE_TIMEOUT_MS) {
            it.awaitResult { callback ->
                it.startService(options, runTime, callback)
            }
        }.getOrNull()
    }

    // The run time after the stop: 0 once :remote confirmed it, or died before it
    // answered (the tunnel runs in it, so it is gone too); null when :remote did
    // not answer in time or was not bound, which confirms nothing.
    suspend fun stopService(): Long? {
        return delegate.useService(RUN_STATE_TIMEOUT_MS) {
            it.awaitResult { callback ->
                it.stopService(callback)
            }
        }.getOrElse { if (it is ProcessDiedException) 0L else null }
    }

    suspend fun getRunTime(): Long = queryRunTime() ?: 0L

    // null when :remote did not answer, which is not the same as a stopped tunnel.
    suspend fun queryRunTime(): Long? = delegate.useService { it.runTime }.getOrNull()

    // Library hot-swap: tell :remote to kill itself so the next bind reloads the
    // (possibly new) core .so. The binder call may die mid-transact as the process
    // exits, so any DeadObjectException is expected and swallowed.
    suspend fun requestStop() {
        runCatching { delegate.useService { it.requestStop() } }
    }

    // Why :remote's last start failed; null when it did not or did not answer.
    suspend fun startError(): String? = delegate.useService { it.startError }.getOrNull()

    // LoadedCore JSON from :remote; null when it did not answer.
    suspend fun loadedCore(): String? = delegate.useService { it.loadedCore }.getOrNull()
}
