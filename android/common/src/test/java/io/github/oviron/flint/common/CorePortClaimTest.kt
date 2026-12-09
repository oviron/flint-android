package io.github.oviron.flint.common

import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class CorePortClaimTest {
    @Test
    fun `the claim holds for the process that made it`() {
        val claim = CorePortClaim(pid = 4021, port = 7890)
        assertEquals(7890, ownedPort(claim, remotePid = 4021))
        // The process died and another one runs: its port is not known to be ours.
        assertNull(ownedPort(claim, remotePid = 4388))
        assertNull(ownedPort(claim, remotePid = null))
        assertNull(ownedPort(null, remotePid = 4021))
    }

    @Test
    fun `a tile start after the app opened the port takes it as ours`() = runTest {
        // The app's start at launch found 7890 free and the core took it.
        val owned = ownedPort(CorePortClaim(pid = 4021, port = 7890), remotePid = 4021)
        var probed = 0
        assertTrue(mayListen(7890, lan = false, owned = owned) { _, _ -> probed++; false })
        assertEquals(0, probed)
    }

    @Test
    fun `after the process died the port is tried again`() = runTest {
        val owned = ownedPort(CorePortClaim(pid = 4021, port = 7890), remotePid = 4388)
        assertFalse(mayListen(7890, lan = false, owned = owned) { _, _ -> false })
        assertTrue(mayListen(7890, lan = false, owned = owned) { _, _ -> true })
    }

    @Test
    fun `another port than ours is tried`() = runTest {
        var asked: Pair<Int, Boolean>? = null
        assertFalse(mayListen(7891, lan = true, owned = 7890) { p, l -> asked = p to l; false })
        assertEquals(7891 to true, asked)
    }
}
