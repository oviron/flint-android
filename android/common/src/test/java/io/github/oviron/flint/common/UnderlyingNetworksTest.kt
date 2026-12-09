package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class UnderlyingNetworksTest {
    @Test
    fun `another wifi is another network`() {
        val networks = UnderlyingNetworks()
        assertEquals("100", networks.available(100))
        // Told again, as on every change of its capabilities.
        assertNull(networks.available(100))
        assertEquals("", networks.lost(100))
        assertEquals("101", networks.available(101))
    }

    @Test
    fun `the identity now is there for one who asks late`() {
        val networks = UnderlyingNetworks()
        assertEquals("", networks.current())
        networks.available(100)
        assertEquals("100", networks.current())
    }

    @Test
    fun `a network told twice or lost unknown changes nothing`() {
        val networks = UnderlyingNetworks()
        networks.available(7)
        assertNull(networks.lost(8))
        assertEquals("3,7", networks.available(3))
    }
}
