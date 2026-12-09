package io.github.oviron.flint

import android.app.ActivityManager
import android.content.Context
import androidx.core.content.edit
import io.github.oviron.flint.common.CorePortClaim
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.ownedPorts

// The claim on the core's ports, kept where the app and the tile both read it.
object CorePort {
    private const val PREFS = "core_port"
    private const val PID = "pid"
    private const val PORTS = "ports"

    private val prefs
        get() = GlobalState.application.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun remotePid(): Int? {
        val app = GlobalState.application
        val manager = app.getSystemService(ActivityManager::class.java) ?: return null
        return manager.runningAppProcesses
            ?.firstOrNull { it.processName == "${app.packageName}:remote" }
            ?.pid
    }

    /** The ports our running core holds; none when none is known. */
    fun owned(): Set<Int> {
        val claim = prefs.takeIf { it.contains(PID) }?.let { saved ->
            val ports = saved.getStringSet(PORTS, emptySet()).orEmpty()
            CorePortClaim(saved.getInt(PID, 0), ports.mapNotNull { it.toIntOrNull() }.toSet())
        }
        return ownedPorts(claim, remotePid())
    }

    /** The core now holds [ports]. */
    fun record(ports: Set<Int>) {
        val pid = remotePid()
        prefs.edit {
            clear()
            val kept = ports.filter { it > 0 }
            if (pid != null && kept.isNotEmpty()) {
                putInt(PID, pid)
                putStringSet(PORTS, kept.map { it.toString() }.toSet())
            }
        }
    }
}
