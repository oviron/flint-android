package io.github.oviron.flint.plugins

import android.content.pm.PackageInstaller
import org.junit.Assert.assertEquals
import org.junit.Test

class UpdateInstallReceiverTest {
    @Test
    fun `each developer verification failure names its reason for the app`() {
        val kind = { reason: Int -> UpdateInstallReceiver.verificationFailure(reason).first }
        assertEquals(
            "network",
            kind(PackageInstaller.DEVELOPER_VERIFICATION_FAILED_REASON_NETWORK_UNAVAILABLE),
        )
        assertEquals(
            "blocked",
            kind(PackageInstaller.DEVELOPER_VERIFICATION_FAILED_REASON_DEVELOPER_BLOCKED),
        )
        assertEquals(
            "unknown",
            kind(PackageInstaller.DEVELOPER_VERIFICATION_FAILED_REASON_UNKNOWN),
        )
    }
}
