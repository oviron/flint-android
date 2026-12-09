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

    @Test
    fun `a profile network rules switch to is read for its port and the LAN`() {
        val yaml = "mixed-port: 7891\nallow-lan: true\nproxies:\n  - {name: a, port: 443}\n"
        assertEquals(7891, mixedPortOf(yaml))
        assertTrue(allowLanOf(yaml))
        // Only the top level counts: a server's port is not the core's.
        assertEquals(0, mixedPortOf("proxies:\n  - name: a\n    mixed-port: 1\n"))
        assertFalse(allowLanOf("allow-lan: false\n"))
        assertEquals("*", bindAddressOf(yaml))
        assertEquals("0.0.0.0", bindAddressOf("bind-address: 0.0.0.0\n"))
        assertEquals("::", bindAddressOf("bind-address: '::'\n"))
        assertEquals("*", bindAddressOf("bind-address: \"*\"\n"))
    }

    @Test
    fun `a switch by network rules keeps the claim with what the core runs`() = runTest {
        // The app's config holds 7890; a rule switches to a profile on 7891.
        val owned = setOf(7890)
        val free = mayListen(7891, lan = false, owned = owned) { _, _ -> true }
        assertEquals(setOf(7891), portsAfterConfig(7891, taken = !free, took = true))
        // Another program holds 7891: the core runs the profile without it.
        val held = mayListen(7891, lan = false, owned = owned) { _, _ -> false }
        assertEquals(emptySet<Int>(), portsAfterConfig(7891, taken = !held, took = true))
        // Refused, the core runs its defaults, which open no port.
        assertEquals(emptySet<Int>(), portsAfterConfig(7891, taken = false, took = false))
        // No answer: nothing is known, the claim stays.
        assertEquals(null, portsAfterConfig(7891, taken = false, took = null))
        // The profile on our own port: no try, still ours.
        var probed = 0
        assertTrue(mayListen(7890, lan = false, owned = owned) { _, _ -> probed++; false })
        assertEquals(0, probed)
    }

    @Test
    fun `a tile start of «Только порт» goes on only if the core answers`() {
        // Run 19: the LAN on, IPv6 held elsewhere; the core's bind failed.
        assertFalse(portStarts(verify = true, answers = false))
        assertTrue(portStarts(verify = true, answers = true))
        // With the VPN the port is a side door.
        assertTrue(portStarts(verify = false, answers = false))
    }

    @Test
    fun `a tile start tries and checks the port of the file it loads`() = runTest {
        // After a lost hot change to 7891 the app wrote the port that worked back.
        val yaml = "mixed-port: 7890\nallow-lan: false\nbind-address: '*'\n"
        assertEquals(CorePortAt(7890, false, "*"), corePortAt(yaml, fallbackPort = 7891))
        // A file without a port: the setting.
        assertEquals(7891, corePortAt("proxies: []\n", fallbackPort = 7891).port)
        // Ours, and the holder of 7891 gone: the start goes on.
        val at = corePortAt(yaml, fallbackPort = 7891)
        assertTrue(mayListen(at.port, at.lan, owned = setOf(7890), bindAddress = at.bindAddress) { _, _ -> false })
        assertTrue(portStarts(verify = true, answers = true))
    }
}
