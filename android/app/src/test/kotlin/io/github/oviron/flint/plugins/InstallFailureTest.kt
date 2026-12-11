package io.github.oviron.flint.plugins

import android.content.pm.PackageInstaller
import org.junit.Assert.assertEquals
import org.junit.Test

// The installer's failures the person can act on reach Dart as their own
// reasons (UpdatePlugin.mapInstallError); the rest stay install_failed.
class InstallFailureTest {
    @Test
    fun `each installer failure has the reason it stands for`() {
        val cases = mapOf(
            PackageInstaller.STATUS_FAILURE_BLOCKED to "install_blocked",
            PackageInstaller.STATUS_FAILURE_STORAGE to "install_storage",
            PackageInstaller.STATUS_FAILURE_INCOMPATIBLE to "install_incompatible",
            PackageInstaller.STATUS_FAILURE_CONFLICT to "install_conflict",
            PackageInstaller.STATUS_FAILURE to "install_failed",
            PackageInstaller.STATUS_FAILURE_INVALID to "install_failed",
            PackageInstaller.STATUS_FAILURE_TIMEOUT to "install_failed",
            -42 to "install_failed",
        )
        for ((status, code) in cases) {
            assertEquals("status $status", code, UpdateInstallReceiver.installFailure(status).first)
        }
    }

    @Test
    fun `the log message names the status`() {
        assertEquals(
            "Install failed (${PackageInstaller.STATUS_FAILURE_BLOCKED}): blocked",
            UpdateInstallReceiver.installFailure(PackageInstaller.STATUS_FAILURE_BLOCKED).second,
        )
    }
}
