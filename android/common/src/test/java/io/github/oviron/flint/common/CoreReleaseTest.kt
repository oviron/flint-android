package io.github.oviron.flint.common

import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Test

class CoreReleaseTest {

    @Test
    fun `a stop closes the port before the connections`() {
        val calls = mutableListOf<String>()
        runBlocking { releaseCore { calls.add(it) } }
        assertEquals(listOf("stopListener", "closeAllConnections"), calls)
    }
}
