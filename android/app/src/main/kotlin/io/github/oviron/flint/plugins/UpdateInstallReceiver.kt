package io.github.oviron.flint.plugins

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import androidx.core.content.IntentCompat

// The installer's word on the session UpdatePlugin committed.
class UpdateInstallReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != InstallSessionRegistry.ACTION_INSTALL_RESULT) return
        val sessionId = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1)
        if (!InstallSessionRegistry.isActiveSession(sessionId)) return

        val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
        when (status) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> handleUserAction(context, sessionId, intent)
            PackageInstaller.STATUS_SUCCESS ->
                InstallSessionRegistry.complete(sessionId, InstallOutcome.Installed)
            PackageInstaller.STATUS_FAILURE_ABORTED -> handleAborted(sessionId, intent)
            else -> {
                val (code, fallback) = installFailure(status)
                val detail: String = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
                    ?.takeIf { it.isNotBlank() } ?: fallback
                InstallSessionRegistry.complete(sessionId, InstallOutcome.Failed(code, detail))
            }
        }
    }

    private fun handleUserAction(context: Context, sessionId: Int, intent: Intent) {
        val confirmIntent: Intent? = IntentCompat.getParcelableExtra(intent, Intent.EXTRA_INTENT, Intent::class.java)
        val installer = context.packageManager.packageInstaller
        if (confirmIntent == null) {
            runCatching { installer.abandonSession(sessionId) }
            InstallSessionRegistry.complete(
                sessionId,
                InstallOutcome.Failed("install_failed", "Installer returned no confirmation intent"),
            )
            return
        }
        val activity = InstallSessionRegistry.resumedActivity()
        if (activity != null) {
            launchConfirmIntent(activity, installer, sessionId, confirmIntent)
        } else {
            // Defer until the Activity resumes so Android BAL never drops the prompt silently.
            InstallSessionRegistry.storePendingConfirm(sessionId, confirmIntent)
        }
    }

    private fun handleAborted(sessionId: Int, intent: Intent) {
        // Extra is available starting from Android 16 QPR2 (API 36.1); checking by
        // extra presence handles both API 36.1 and API 37+ while staying a no-op on older APIs.
        if (intent.hasExtra(PackageInstaller.EXTRA_DEVELOPER_VERIFICATION_FAILURE_REASON)) {
            val reason = intent.getIntExtra(
                PackageInstaller.EXTRA_DEVELOPER_VERIFICATION_FAILURE_REASON,
                PackageInstaller.DEVELOPER_VERIFICATION_FAILED_REASON_UNKNOWN,
            )
            val (kind, fallback) = verificationFailure(reason)
            val detail: String = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
                ?.takeIf { it.isNotBlank() } ?: fallback
            // The message is English and for the log; the app words the reason itself.
            InstallSessionRegistry.complete(
                sessionId,
                InstallOutcome.Failed("verification_blocked", detail, mapOf("reason" to kind)),
            )
            return
        }
        InstallSessionRegistry.complete(sessionId, InstallOutcome.Cancelled)
    }

    companion object {
        // The reason Dart reads (UpdatePlugin.mapInstallError) for a failure of
        // the installer, and the message for the log. Those the person can act
        // on are told apart: a device policy or verifier that blocked it, no
        // room, a build this phone cannot run, a package it conflicts with.
        internal fun installFailure(status: Int): Pair<String, String> {
            val (code, what) = when (status) {
                PackageInstaller.STATUS_FAILURE_BLOCKED -> "install_blocked" to "blocked"
                PackageInstaller.STATUS_FAILURE_STORAGE -> "install_storage" to "storage"
                PackageInstaller.STATUS_FAILURE_INCOMPATIBLE -> "install_incompatible" to "incompatible"
                PackageInstaller.STATUS_FAILURE_CONFLICT -> "install_conflict" to "conflict"
                else -> "install_failed" to null
            }
            return code to if (what == null) "Install failed ($status)" else "Install failed ($status): $what"
        }

        // Why developer verification failed, as the Dart side reads it
        // (UpdatePlugin.mapInstallError), and the message for the log.
        internal fun verificationFailure(reason: Int): Pair<String, String> = when (reason) {
            PackageInstaller.DEVELOPER_VERIFICATION_FAILED_REASON_NETWORK_UNAVAILABLE ->
                "network" to "Developer verification requires a network connection"
            PackageInstaller.DEVELOPER_VERIFICATION_FAILED_REASON_DEVELOPER_BLOCKED ->
                "blocked" to "Install blocked by Android developer verification"
            else -> "unknown" to "Android developer verification failed ($reason)"
        }
    }
}
