package io.github.oviron.flint.service.modules

import android.app.Service
import android.os.PowerManager
import androidx.core.content.getSystemService
import io.github.oviron.flint.common.modules.Module
import io.github.oviron.flint.common.screenOnFlow
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch

// Owns the tunnel PARTIAL_WAKE_LOCK and holds it only while it earns its keep:
// held while the screen is on, for a grace period once it goes off, released
// at once on Doze. There is no WifiLock: the low-latency mode works only with
// the screen on and the app in the foreground, which the :remote tunnel
// process never is.
class WakeLockModule(private val service: Service) : Module() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    private val policy = TunnelWakePolicy(
        lock = SystemWakeLock(service.getSystemService<PowerManager>()),
        isDeviceIdle = { service.getSystemService<PowerManager>()?.isDeviceIdleMode ?: true },
    )

    override fun onInstall() {
        scope.launch { policy.follow(service.screenOnFlow()) }
    }

    override fun onUninstall() {
        scope.cancel()
        policy.close()
    }
}

internal interface TunnelWakeLock {
    // Holds the lock for [timeoutMs] from now, the earlier timeout replaced.
    fun hold(timeoutMs: Long)

    fun release()
}

// Every hold has a timeout, so the grace needs no timer of its own: the lock
// lapses by itself. A screen-off the receiver never delivered, or a release
// that never ran, cannot keep the CPU awake past the timeout either.
internal class TunnelWakePolicy(
    private val lock: TunnelWakeLock,
    private val isDeviceIdle: () -> Boolean,
) {
    // Screen events come from the collector, close from the module loader's
    // thread: the lock keeps an event already under way from holding the wake
    // lock again after close released it.
    private val guard = Any()
    private var closed = false

    fun onScreen(isScreenOn: Boolean) = synchronized(guard) {
        if (closed) return
        when {
            isScreenOn -> lock.hold(SCREEN_ON_MS)
            isDeviceIdle() -> lock.release()
            else -> lock.hold(GRACE_MS)
        }
    }

    suspend fun follow(screen: Flow<Boolean>) = screen.collect(::onScreen)

    fun close() = synchronized(guard) {
        closed = true
        lock.release()
    }

    companion object {
        // Long enough to finish what was running when the screen went off (a
        // download, a sync) without keeping the CPU awake for minutes of an
        // idle pocket; a wake lock held past this is battery spent on nothing.
        const val GRACE_MS = 20_000L

        // A screen that is on keeps the CPU awake anyway; this only bounds a
        // hold whose screen-off never arrived. Each screen-on starts it again.
        const val SCREEN_ON_MS = 30 * 60_000L
    }
}

private class SystemWakeLock(powerManager: PowerManager?) : TunnelWakeLock {
    // Not reference counted: a second hold moves the timeout instead of stacking.
    private val wakeLock = powerManager
        ?.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "Flint::VpnTunnel")
        ?.apply { setReferenceCounted(false) }

    override fun hold(timeoutMs: Long) {
        wakeLock?.acquire(timeoutMs)
    }

    override fun release() {
        wakeLock?.takeIf { it.isHeld }?.release()
    }
}
