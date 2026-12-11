package io.github.oviron.flint

import android.content.Intent
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

// "Connect at boot" with network rules on: the rules own on and off. Their
// service starts at boot too (NetworkRulesBootReceiver) and its first decision
// starts the tunnel with the profile it picks, where it wants it on. A start
// of the receiver's own would race it with the profile that ran before, as the
// app's auto-start does not (it waits for the rules' decision).
class AutoStartTest {
    @Test
    fun `a boot starts the tunnel itself only with the rules off`() {
        for (action in BOOT_ACTIONS) {
            assertTrue(action, startsAtBoot(action, rulesOn = false))
            assertFalse(action, startsAtBoot(action, rulesOn = true))
        }
    }

    @Test
    fun `nothing else starts it`() {
        assertFalse(startsAtBoot(Intent.ACTION_SCREEN_ON, rulesOn = false))
        assertFalse(startsAtBoot(null, rulesOn = false))
    }
}
