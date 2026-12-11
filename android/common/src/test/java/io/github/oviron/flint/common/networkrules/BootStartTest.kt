package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.networkrules.NetworkDecision.LEAVE_AS_IS
import io.github.oviron.flint.common.networkrules.NetworkDecision.START
import io.github.oviron.flint.common.networkrules.NetworkDecision.STOP
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

// "Connect at boot" with network rules on: the boot's wish for the VPN waits
// for the rules' first decision, which starts it where it leaves the VPN as it
// is, starts it itself where it wants it on, and keeps it off where it does.
class BootStartTest {
    private class Store : BootStart.Store {
        override var wishBoot: Long? = null
    }

    private val store = Store()
    private var boot = 6L
    private val bootStart = BootStart(store) { boot }

    @Test
    fun `the first decision leaving the VPN as it is starts it`() {
        assertFalse(bootStart.wanted())
        assertTrue(bootStart.decided(LEAVE_AS_IS))
    }

    @Test
    fun `the first decision that keeps it off drops the wish`() {
        bootStart.wanted()
        assertFalse(bootStart.decided(STOP))
        assertNull(store.wishBoot)
        assertFalse(bootStart.decided(LEAVE_AS_IS))
    }

    // A rule that wants it on starts it itself, with its profile; one held
    // back for a profile the app could not build does not, nor does the boot.
    @Test
    fun `a first decision that starts it, or holds its start, needs no boot start`() {
        bootStart.wanted()
        assertFalse(bootStart.decided(START))
        assertNull(store.wishBoot)
        val held = BootStart(Store()) { boot }
        held.wanted()
        assertFalse(held.decided(START, held = true))
    }

    @Test
    fun `a wish from an earlier boot never fires`() {
        store.wishBoot = 5
        assertFalse(bootStart.decided(LEAVE_AS_IS))
        assertNull(store.wishBoot)
        // This boot's own, heard late, still meets the first decision.
        assertTrue(bootStart.wanted())
    }

    @Test
    fun `the wish is carried out once`() {
        bootStart.wanted()
        assertTrue(bootStart.decided(LEAVE_AS_IS))
        assertFalse(bootStart.decided(LEAVE_AS_IS))
        assertFalse(bootStart.wanted())
    }

    // The two boot receivers race: the rules' service may decide before
    // "connect at boot" is heard. The wish then meets that first decision.
    @Test
    fun `a wish heard after the first decision is carried out against it`() {
        assertFalse(bootStart.decided(LEAVE_AS_IS))
        assertTrue(bootStart.wanted())
        assertNull(store.wishBoot)
        assertFalse(bootStart.wanted())

        val started = BootStart(Store()) { boot }
        assertFalse(started.decided(START))
        assertFalse(started.wanted())
    }

    // Recorded for its boot, so the process may go between the two.
    @Test
    fun `the wish is kept for its boot`() {
        bootStart.wanted()
        assertEquals(6L, store.wishBoot)
        assertTrue(BootStart(store) { boot }.decided(LEAVE_AS_IS))
    }
}
