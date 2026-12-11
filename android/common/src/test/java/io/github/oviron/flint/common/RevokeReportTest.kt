package io.github.oviron.flint.common

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

// Disconnect in Android's VPN dialog: :remote reports a revoke for the run it
// ended. Opening the app or the shade right then syncs the run state with
// :remote, which may already read nothing running; the report then comes for
// a run the app knows as ended. Either way round it is the person's off.
class RevokeReportTest {
    @Test
    fun `a revoke reported before the sync is the person's off`() {
        assertTrue(revokeEnds(session = 100, runTime = 100, ended = 0))
    }

    @Test
    fun `a revoke reported after the sync found the run gone is too`() {
        assertTrue(revokeEnds(session = 100, runTime = 0, ended = 100))
    }

    @Test
    fun `a report for another run is not`() {
        // An earlier run's, after a new one started.
        assertFalse(revokeEnds(session = 90, runTime = 100, ended = 0))
        assertFalse(revokeEnds(session = 90, runTime = 0, ended = 100))
        // One that names no run.
        assertFalse(revokeEnds(session = 0, runTime = 0, ended = 0))
    }
}
