package io.github.oviron.flint

import android.app.ActivityManager
import android.content.Context
import androidx.core.content.edit
import io.github.oviron.flint.common.CorePortClaim
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.ownedPort

// The claim on the core's port, kept where the app and the tile both read it.
object CorePort {
    private const val PREFS = "core_port"
    private const val PID = "pid"
    private const val PORT = "port"

    private val prefs
        get() = GlobalState.application.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun remotePid(): Int? {
        val app = GlobalState.application
        val manager = app.getSystemService(ActivityManager::class.java) ?: return null
        return manager.runningAppProcesses
            ?.firstOrNull { it.processName == "${app.packageName}:remote" }
            ?.pid
    }

    /** The port our running core holds; null when none is known. */
    fun owned(): Int? {
        val claim = prefs.takeIf { it.contains(PID) }?.let {
            CorePortClaim(it.getInt(PID, 0), it.getInt(PORT, 0))
        }
        return ownedPort(claim, remotePid())
    }

    /** The core now holds [port] (found free, or ours), or none (null). */
    fun record(port: Int?) {
        val pid = remotePid()
        prefs.edit {
            if (port == null || port <= 0 || pid == null) {
                clear()
            } else {
                putInt(PID, pid)
                putInt(PORT, port)
            }
        }
    }
}
