package io.github.oviron.flint

import io.github.oviron.flint.common.RunCause
import org.junit.Assert.assertEquals
import org.junit.Test

// :remote says its service went. A revoke (Disconnect in Android's VPN dialog,
// another VPN app taking over) is an explicit off, the person's; any other end
// (the system took the service down) is Android's or Flint's, after which the
// tunnel may be brought back.
class ServiceDestroyedTest {
    @Test
    fun `a revoke ends the tunnel as the person's off`() {
        assertEquals(RunCause.Revoke, destroyedBy(revoked = true))
    }

    @Test
    fun `any other end is the system's`() {
        assertEquals(RunCause.System, destroyedBy(revoked = false))
    }
}
