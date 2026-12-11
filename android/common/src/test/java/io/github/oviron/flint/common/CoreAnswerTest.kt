package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class CoreAnswerTest {
    @Test
    fun `setupConfig is a yes only as code 0 with empty data`() {
        assertTrue(setupConfigTook("""{"id":"nr-1","code":0,"data":""}"""))
        assertFalse(setupConfigTook("""{"id":"nr-1","code":0,"data":"proxy group missing"}"""))
        assertFalse(setupConfigTook("""{"id":"nr-1","code":-1,"data":""}"""))
        assertFalse(setupConfigTook("""{"id":"nr-1"}"""))
        assertFalse(setupConfigTook("not json"))
        assertFalse(setupConfigTook(""))
    }

    @Test
    fun `quickSetup says why not, or nothing for a yes`() {
        assertNull(quickSetupRefusal(""))
        assertEquals("parse error", quickSetupRefusal("parse error"))
    }

    @Test
    fun `a refusal of a generation the core is past names where it is, in either reply shape`() {
        // setupConfig and updateConfig answer in an action's envelope, quickSetup with the text.
        assertEquals(9L, staleBound("""{"id":"nr-1","code":0,"data":"stale generation 5 ≤ 9"}"""))
        assertEquals(12L, staleBound("stale generation 5 < 12 (fenced)"))
        assertNull(staleBound("""{"id":"nr-1","code":0,"data":"proxy group missing"}"""))
        assertNull(staleBound("stale generation"))
        assertNull(staleBound(""))
    }

    @Test
    fun `a start in «Port only» needs its port, with the VPN it goes on regardless`() {
        val at = CorePortAt(7890, lan = false, bindAddress = "*")
        assertEquals(PortStart(7890, ours = true, at = at, verify = true), portStartOf(at, free = true, vpn = false))
        assertNull(portStartOf(at, free = false, vpn = false))
        assertEquals(PortStart(7890, ours = true, at = at, verify = false), portStartOf(at, free = true, vpn = true))
        // Taken, with the VPN: the start goes on, the port not ours.
        assertEquals(PortStart(7890, ours = false, at = at, verify = false), portStartOf(at, free = false, vpn = true))
    }
}
