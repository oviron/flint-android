package io.github.oviron.flint.service

import io.github.oviron.flint.common.ServiceDelegate
import io.github.oviron.flint.service.models.NotificationParams
import io.github.oviron.flint.service.models.VpnOptions
import kotlinx.coroutines.flow.MutableStateFlow

object State {
    @Volatile
    var options: VpnOptions? = null
    var notificationParamsFlow: MutableStateFlow<NotificationParams?> = MutableStateFlow(
        NotificationParams()
    )

    @Volatile
    var runTime: Long = 0L

    // Why the last start failed; null after one that worked.
    @Volatile
    var startError: String? = null

    // True while RemoteService brings a service up itself; anything else that creates one is the system.
    @Volatile
    var starting = false

    var delegate: ServiceDelegate<IBaseService>? = null
}
