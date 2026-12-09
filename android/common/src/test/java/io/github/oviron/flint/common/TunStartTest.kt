package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class TunStartTest {
    @Test
    fun `an older core answers nothing and has started`() {
        assertNull(tunStartError(Unit))
        assertNull(tunStartError(null))
        assertNull(tunStartError(true))
        assertNull(tunStartError(""))
    }

    @Test
    fun `an error the core answers fails the start`() {
        assertEquals("bind: no device", tunStartError("bind: no device"))
        assertEquals("the core refused it", tunStartError(false))
    }
}
