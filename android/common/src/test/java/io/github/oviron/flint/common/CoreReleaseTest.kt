package io.github.oviron.flint.common

import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Test

class CoreReleaseTest {

    @Test
    fun `the connections close after the tunnel is down`() {
        val steps = mutableListOf<String>()
        runBlocking {
            stopWithCore(call = { steps.add(it) }, stopService = { steps.add("tunnel down") })
        }
        assertEquals(listOf("stopListener", "tunnel down", "closeAllConnections"), steps)
    }
}
