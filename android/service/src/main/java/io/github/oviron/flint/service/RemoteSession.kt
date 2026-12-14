package io.github.oviron.flint.service

import io.github.oviron.flint.common.ServiceDelegate
import io.github.oviron.flint.service.models.NotificationParams
import io.github.oviron.flint.service.models.VpnOptions
import kotlinx.coroutines.flow.MutableStateFlow
import java.util.concurrent.atomic.AtomicReference

// What :remote runs for the app: the options of the start that runs, the
// service that runs it and its run time, and why the last start failed. One
// per process, owned by RemoteService (RemoteService.session); the services it
// starts and their modules live in the same process and read it there.
// Starts and stops change it under RemoteService's lifecycle lock; a service
// lost on its own arrives on any thread. The service and its run time are one
// value, swapped whole, so the loss of a service already replaced can never
// clear the run time of the start that replaced it.
internal class RemoteSession {
    @Volatile
    var options: VpnOptions? = null

    val notificationParams = MutableStateFlow<NotificationParams?>(NotificationParams())

    // Why the last start failed; null after one that worked.
    @Volatile
    var startError: String? = null

    // True while RemoteService brings a service up itself; anything else that creates one is the system.
    @Volatile
    var starting = false

    private data class Run(val delegate: ServiceDelegate<IBaseService>?, val runTime: Long)

    private val run = AtomicReference(Run(null, 0L))

    val delegate: ServiceDelegate<IBaseService>?
        get() = run.get().delegate

    // Returns the active VpnService delegate when both the running session and the
    // incoming start are VPN mode, allowing atomic make-before-break establish().
    fun reusableVpnDelegate(
        nextEnable: Boolean,
        currentService: (ServiceDelegate<IBaseService>) -> IBaseService? = { it.serviceState.value?.first },
        isVpnService: (IBaseService) -> Boolean = { it is VpnService },
    ): ServiceDelegate<IBaseService>? {
        if (!nextEnable || options?.enable != true) return null
        val existing = run.get().delegate ?: return null
        val service = currentService(existing)
        return existing.takeIf { service != null && !service.destroyed && isVpnService(service) }
    }

    val runTime: Long
        get() = run.get().runTime

    // Makes [next] the service of the run, the run time kept until the start
    // settles; the service it replaces is let go.
    fun replace(next: ServiceDelegate<IBaseService>) {
        val before = run.getAndUpdate { it.copy(delegate = next) }
        before.delegate?.takeIf { it !== next }?.close()
    }

    // The start of [which] went through at [runTime]; false when another start replaced it meanwhile.
    fun started(which: ServiceDelegate<IBaseService>, runTime: Long): Boolean =
        swapIf(which, Run(which, runTime))

    // A stop, or a start that failed: no service, no run.
    fun end() {
        run.getAndSet(Run(null, 0L)).delegate?.close()
    }

    // [which] lost its service (revoke, system kill, crash): the run is over,
    // unless a newer start replaced it already. False when it was not the current one.
    fun lost(which: ServiceDelegate<IBaseService>): Boolean {
        if (!swapIf(which, Run(null, 0L))) return false
        which.close()
        return true
    }

    private fun swapIf(which: ServiceDelegate<IBaseService>, next: Run): Boolean {
        while (true) {
            val current = run.get()
            if (current.delegate !== which) return false
            if (run.compareAndSet(current, next)) return true
        }
    }

    fun tunnelUp(ownVpnNetworkUp: () -> Boolean): Boolean {
        val now = run.get()
        return tunnelUp(
            now.runTime,
            now.delegate?.serviceState?.value?.first,
            vpn = options?.enable == true,
            ownVpnNetworkUp,
        )
    }
}

// More than the run time: the service that runs it is alive, and for the VPN the
// system still has our VPN network (gone on a revoke, a crash of the tunnel or
// an establish that did not hold).
internal fun tunnelUp(
    runTime: Long,
    service: IBaseService?,
    vpn: Boolean,
    ownVpnNetworkUp: () -> Boolean,
): Boolean = runTime != 0L && service != null && !service.destroyed && (!vpn || ownVpnNetworkUp())
