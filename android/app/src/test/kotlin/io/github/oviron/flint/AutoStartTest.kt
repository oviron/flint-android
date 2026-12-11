package io.github.oviron.flint

import android.content.Intent
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

// "Connect at boot" starts the tunnel at boot and after an update, network
// rules on or off: waiting for the rules' first decision could wait forever (a
// boot in airplane mode reports no network). Where a rule then wants another
// profile or the VPN off, the engine replays its decision once that start has
// settled (DecisionReconciler).
class AutoStartTest {
    @Test
    fun `a boot or an update starts the tunnel`() {
        for (action in BOOT_ACTIONS) assertTrue(action, startsAtBoot(action))
    }

    @Test
    fun `nothing else starts it`() {
        assertFalse(startsAtBoot(Intent.ACTION_SCREEN_ON))
        assertFalse(startsAtBoot(null))
    }
}
