package io.github.oviron.flint.service

import io.github.oviron.flint.common.ServiceDelegate
import io.github.oviron.flint.service.models.NotificationParams
import io.github.oviron.flint.service.models.VpnOptions
import kotlinx.coroutines.flow.MutableStateFlow
import java.util.concurrent.atomic.AtomicReference

// What :remote runs for the app: the options of the start that runs, its run
// time, why the last start failed, and the service that runs it. One per
// process, owned by RemoteService (RemoteService.session); the services it
// starts and their modules live in the same process and read it there.
// Starts and stops change it under RemoteService's lifecycle lock; a service
// lost on its own arrives on any thread, so each field stands alone and the
// bound service changes only by compare-and-set.
internal class RemoteSession {
    @Volatile
    var options: VpnOptions? = null

    val notificationParams = MutableStateFlow<NotificationParams?>(NotificationParams())

    @Volatile
    var runTime: Long = 0L

    // Why the last start failed; null after one that worked.
    @Volatile
    var startError: String? = null

    // True while RemoteService brings a service up itself; anything else that creates one is the system.
    @Volatile
    var starting = false

    private val bound = AtomicReference<ServiceDelegate<IBaseService>?>(null)

    val delegate: ServiceDelegate<IBaseService>?
        get() = bound.get()

    // Makes [next] the service of the run; the one it replaces is let go.
    fun replace(next: ServiceDelegate<IBaseService>?) {
        bound.getAndSet(next)?.takeIf { it !== next }?.close()
    }

    // [which] lost its service (revoke, system kill, crash): the run is over,
    // unless a newer start replaced it already. False when it was not the current one.
    fun lost(which: ServiceDelegate<IBaseService>): Boolean {
        if (!bound.compareAndSet(which, null)) return false
        which.close()
        runTime = 0
        return true
    }

    fun tunnelUp(ownVpnNetworkUp: () -> Boolean): Boolean = tunnelUp(
        runTime,
        delegate?.serviceState?.value?.first,
        vpn = options?.enable == true,
        ownVpnNetworkUp,
    )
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
