package io.github.oviron.flint

import io.github.oviron.flint.common.GlobalState
import android.os.SystemClock
import io.github.oviron.flint.common.ProcessDiedException
import io.github.oviron.flint.common.SessionClock
import io.github.oviron.flint.common.ServiceDelegate
import io.github.oviron.flint.common.awaitAnswer
import io.github.oviron.flint.common.LifecycleTimeouts.RUN_STATE_MS
import io.github.oviron.flint.common.LifecycleTimeouts.TUNNEL_QUERY_MS
import io.github.oviron.flint.common.ChunkAssembler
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
    private val delegate by lazy {
        ServiceDelegate<IRemoteInterface>(
            RemoteService::class.intent, ::handleServiceDisconnected, { onUnbound?.invoke() },
        ) {
            IRemoteInterface.Stub.asInterface(it)
        }
    }

    var onServiceDisconnected: ((String) -> Unit)? = null

    // Every unbind, the regular one at a core restart included: calls waiting
    // for :remote's reply will not get it.
    var onUnbound: (() -> Unit)? = null

    // The plugin goes first: Dart must drop the dead core before a recovery start reaches it.
    // Headless runs have no plugin, and their tunnel still needs recovering.
    private fun handleServiceDisconnected(message: String) {
        onServiceDisconnected?.invoke(message)
        State.request { handleRemoteDied() }
    }

    fun bind() {
        delegate.bind()
    }

    // This process's sessions with :remote (SessionGate): one per binding,
    // numbered above any an earlier process of the app used.
    private val sessions = SessionClock { SystemClock.elapsedRealtimeNanos() }

    // The session a call is asked in; take it when the call is asked, not
    // when it is sent.
    val session: Long get() = sessions.current

    // Ends the session: :remote runs none of its calls that arrive later, a
    // call that left before the unbind and was answered as unanswered
    // included. One-way on the binder still bound, so this never waits.
    fun unbind() {
        val ended = sessions.current
        sessions.next()
        delegate.serviceState.value?.first?.let { runCatching { it.endSession(ended) } }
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
    // [failed]: :remote said the reply will not come whole. [sendIf] runs the
    // send once a binder is there, or not at all (PendingCall.sendIfOpen): a
    // call answered while it waited for the binder is not sent afterwards.
    // The send goes on the binder useService handed over, never one bound later.
    // [session]: the session the call was asked in (Service.session then).
    suspend fun invokeAction(
        data: String,
        cb: ((result: String) -> Unit)?,
        entered: () -> Unit = {},
        failed: (reason: String) -> Unit = {},
        sendIf: (send: () -> Unit) -> Boolean = { it(); true },
        session: Long = this.session,
    ): Result<Unit> {
        return delegate.useService { service ->
            sendIf {
                entered()
                service.invokeAction(data, session, replyTo(cb, failed))
            }
        }.map { }
    }

    // Gathers the reply's chunks and hands it over whole, or says it will not come.
    private fun replyTo(cb: ((result: String) -> Unit)?, failed: (reason: String) -> Unit) =
        object : ICallbackInterface.Stub() {
            private val res = mutableListOf<ByteArray>()

            override fun onResult(result: ByteArray?, last: Boolean, ack: IAckInterface?) {
                res.add(result ?: byteArrayOf())
                ack?.onAck()
                if (last) cb?.invoke(res.formatString())
            }

            override fun onFailed(reason: String) = failed(reason)
        }

    suspend fun quickSetup(
        initParamsString: String,
        setupParamsString: String,
        onStarted: (() -> Unit)?,
        onResult: ((result: String) -> Unit)?,
        entered: () -> Unit = {},
        session: Long = this.session,
    ): Result<Unit> {
        val res = mutableListOf<ByteArray>()
        return delegate.useService {
            entered()
            it.quickSetup(
                initParamsString,
                setupParamsString,
                session,
                object : ICallbackInterface.Stub() {
                    override fun onResult(
                        result: ByteArray?, last: Boolean, ack: IAckInterface?
                    ) {
                        res.add(result ?: byteArrayOf())
                        ack?.onAck()
                        if (last) {
                            onResult?.let { cb ->
                                cb(res.formatString())
                            }
                        }
                    }

                    // Its caller waits with a timeout of its own (CoreConfigApplier).
                    override fun onFailed(reason: String) = GlobalState.log("quickSetup: $reason")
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
        // Events arrive at once on binder threads, each in chunks.
        val events = ChunkAssembler()
        return delegate.useService {
            it.setEventListener(
                when (cb != null) {
                    true -> object : IEventInterface.Stub() {
                        override fun onEvent(
                            id: String, data: ByteArray?, last: Boolean, ack: IAckInterface?
                        ) {
                            val whole = events.add(id, data ?: byteArrayOf(), last)
                            ack?.onAck()
                            whole?.let { chunks -> cb(chunks.formatString()) }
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
        return delegate.useService(RUN_STATE_MS) {
            it.awaitResult { callback ->
                it.startService(options, runTime, callback)
            }
        }.getOrNull()
    }

    // The run time after the stop: 0 once :remote confirmed it, or died before it
    // answered (the tunnel runs in it, so it is gone too); null when :remote did
    // not answer in time or was not bound, which confirms nothing.
    suspend fun stopService(): Long? {
        return delegate.useService(RUN_STATE_MS) {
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
    suspend fun killForLibrarySwap() {
        runCatching { delegate.useService { it.killForLibrarySwap() } }
    }

    // Why :remote's last start failed; null when it did not or did not answer.
    suspend fun startError(): String? = delegate.useService { it.startError }.getOrNull()

    // LoadedCore JSON from :remote; null when it did not answer.
    suspend fun loadedCore(): String? = delegate.useService { it.loadedCore }.getOrNull()
}
