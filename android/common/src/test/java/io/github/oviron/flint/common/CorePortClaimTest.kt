package io.github.oviron.flint.common

import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CorePortClaimTest {
    @Test
    fun `the claim holds for the process that made it`() {
        val claim = CorePortClaim(pid = 4021, ports = setOf(7890, 7891))
        assertEquals(setOf(7890, 7891), ownedPorts(claim, remotePid = 4021))
        // The process died and another one runs: its ports are not known to be ours.
        assertEquals(emptySet<Int>(), ownedPorts(claim, remotePid = 4388))
        assertEquals(emptySet<Int>(), ownedPorts(claim, remotePid = null))
        assertEquals(emptySet<Int>(), ownedPorts(null, remotePid = 4021))
    }

    @Test
    fun `a tile start after the app opened the port takes it as ours`() = runTest {
        // The app's config at launch found 7890 free and the core took it.
        val owned = ownedPorts(CorePortClaim(pid = 4021, ports = setOf(7890)), remotePid = 4021)
        var probed = 0
        assertTrue(mayListen(7890, lan = false, owned = owned) { _, _ -> probed++; false })
        assertEquals(0, probed)
    }

    @Test
    fun `a tile start after a port change with the app off tries the new port`() = runTest {
        // Off, the port went 7890 -> 7891: the core holds 7890 alone and opens 7891 next.
        val owned = ownedPorts(CorePortClaim(pid = 4021, ports = setOf(7890)), remotePid = 4021)
        // Another program took 7891 meanwhile: refused.
        assertFalse(mayListen(7891, lan = false, owned = owned) { _, _ -> false })
        // Free, the start moves the core there: 7891 alone is ours.
        assertTrue(mayListen(7891, lan = false, owned = owned) { _, _ -> true })
        assertEquals(setOf(7891), portsAfter(7891, taken = false))
    }

    @Test
    fun `after the process died the port is tried again`() = runTest {
        val owned = ownedPorts(CorePortClaim(pid = 4021, ports = setOf(7890)), remotePid = 4388)
        assertFalse(mayListen(7890, lan = false, owned = owned) { _, _ -> false })
        assertTrue(mayListen(7890, lan = false, owned = owned) { _, _ -> true })
    }

    @Test
    fun `a taken port or none leaves nothing ours`() {
        assertEquals(emptySet<Int>(), portsAfter(7890, taken = true))
        assertEquals(emptySet<Int>(), portsAfter(0, taken = false))
    }
}
