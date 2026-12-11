package io.github.oviron.flint.plugins

import android.app.Activity
import android.content.Intent
import android.content.IntentSender
import android.content.pm.PackageInstaller
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleOwner
import io.github.oviron.flint.common.Components
import kotlinx.coroutines.CompletableDeferred

// The one update install that may run at a time: its PackageInstaller session,
// the answer UpdatePlugin waits for, and a confirmation the installer asked
// for while no activity was in front to show it.
internal sealed class InstallOutcome {
    data object Installed : InstallOutcome()
    data object Cancelled : InstallOutcome()
    data class Failed(
        val code: String,
        val message: String,
        val details: Any? = null,
    ) : InstallOutcome()
}

internal data class PendingConfirm(val sessionId: Int, val intent: Intent)

internal object InstallSessionRegistry {
    const val ACTION_INSTALL_RESULT = "${Components.PACKAGE_NAME}.action.INSTALL_RESULT"

    private val lock = Any()
    private var activeSessionId: Int = -1
    private var activeDeferred: CompletableDeferred<InstallOutcome>? = null
    private var pendingConfirm: PendingConfirm? = null
    private var activityProvider: (() -> Activity?)? = null

    fun setActivityProvider(provider: (() -> Activity?)?) {
        synchronized(lock) {
            activityProvider = provider
        }
    }

    fun tryBegin(installer: PackageInstaller): CompletableDeferred<InstallOutcome>? {
        synchronized(lock) {
            val existing = activeDeferred
            if (existing != null) {
                val stale = activeSessionId != -1 && installer.getSessionInfo(activeSessionId) == null
                if (!stale) return null
                existing.complete(InstallOutcome.Cancelled)
                activeDeferred = null
                activeSessionId = -1
                pendingConfirm = null
            }
            val deferred = CompletableDeferred<InstallOutcome>()
            activeDeferred = deferred
            activeSessionId = -1
            pendingConfirm = null
            return deferred
        }
    }

    fun isActive(deferred: CompletableDeferred<InstallOutcome>): Boolean = synchronized(lock) {
        activeDeferred === deferred && !deferred.isCompleted
    }

    fun attachSession(deferred: CompletableDeferred<InstallOutcome>, sessionId: Int): Boolean {
        synchronized(lock) {
            if (activeDeferred !== deferred || deferred.isCompleted) return false
            activeSessionId = sessionId
            return true
        }
    }

    fun commitIfActive(
        deferred: CompletableDeferred<InstallOutcome>,
        session: PackageInstaller.Session,
        intentSender: IntentSender,
    ): Boolean = synchronized(lock) {
        if (activeDeferred !== deferred || deferred.isCompleted) return false
        session.commit(intentSender)
        true
    }

    fun storePendingConfirm(sessionId: Int, confirmIntent: Intent): Boolean {
        synchronized(lock) {
            if (activeSessionId != sessionId) return false
            pendingConfirm = PendingConfirm(sessionId, confirmIntent)
            return true
        }
    }

    fun takePendingConfirm(): PendingConfirm? = synchronized(lock) {
        pendingConfirm.also { pendingConfirm = null }
    }

    fun complete(sessionId: Int, outcome: InstallOutcome) {
        val deferred: CompletableDeferred<InstallOutcome>? = synchronized(lock) {
            if (activeSessionId != sessionId) return
            activeSessionId = -1
            pendingConfirm = null
            activeDeferred.also { activeDeferred = null }
        }
        deferred?.complete(outcome)
    }

    fun completeDirect(deferred: CompletableDeferred<InstallOutcome>, outcome: InstallOutcome) {
        synchronized(lock) {
            if (activeDeferred === deferred) {
                activeSessionId = -1
                pendingConfirm = null
                activeDeferred = null
            }
        }
        deferred.complete(outcome)
    }

    fun cancelActive(installer: PackageInstaller?, clearProvider: Boolean) {
        val sessionToAbandon: Int
        val deferred: CompletableDeferred<InstallOutcome>?
        synchronized(lock) {
            sessionToAbandon = activeSessionId
            activeSessionId = -1
            pendingConfirm = null
            if (clearProvider) activityProvider = null
            deferred = activeDeferred
            activeDeferred = null
        }
        if (sessionToAbandon != -1 && installer != null) {
            runCatching { installer.abandonSession(sessionToAbandon) }
        }
        deferred?.complete(InstallOutcome.Cancelled)
    }

    fun isActiveSession(sessionId: Int): Boolean = synchronized(lock) {
        activeSessionId != -1 && activeSessionId == sessionId
    }

    fun resumedActivity(): Activity? = synchronized(lock) {
        val activity = activityProvider?.invoke() ?: return null
        val owner = activity as? LifecycleOwner ?: return activity
        if (owner.lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED)) activity else null
    }
}

internal fun launchConfirmIntent(
    activity: Activity,
    installer: PackageInstaller,
    sessionId: Int,
    confirmIntent: Intent,
) {
    if (installer.getSessionInfo(sessionId) == null) {
        InstallSessionRegistry.complete(sessionId, InstallOutcome.Cancelled)
        return
    }
    runCatching { activity.startActivity(confirmIntent) }.onFailure { error ->
        runCatching { installer.abandonSession(sessionId) }
        InstallSessionRegistry.complete(
            sessionId,
            InstallOutcome.Failed("install_failed", error.message ?: "Failed to launch installer"),
        )
    }
}
