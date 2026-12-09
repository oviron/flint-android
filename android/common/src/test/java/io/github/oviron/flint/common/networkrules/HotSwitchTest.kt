package io.github.oviron.flint.common.networkrules

import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class HotSwitchTest {
    // What the core runs, as the steps below leave it.
    private var running = "A"

    private fun install(config: String): Boolean {
        running = config
        return true
    }

    @Test
    fun theBakedProfileIsTakenWhenTheCoreAcceptsIt() = runBlocking {
        val result = switchWithFallback(
            listOf("B", "B-previous"),
            ::install,
            apply = { it == "B" },
            restorePrevious = { install("A") },
        )
        assertEquals("B", result.switchedTo)
        assertEquals("B", running)
    }

    @Test
    fun aRefusedScriptFallsBackToThePreviousScript() = runBlocking {
        val tried = mutableListOf<String>()
        val result = switchWithFallback(
            listOf("B", "B-previous"),
            ::install,
            apply = { tried += it; it == "B-previous" },
            restorePrevious = { install("A") },
        )
        assertEquals(listOf("B", "B-previous"), tried)
        assertEquals("B-previous", result.switchedTo)
        assertEquals("B-previous", running)
    }

    @Test
    fun whenNothingIsTakenThePreviousConfigComesBack() = runBlocking {
        val result = switchWithFallback(
            listOf("B", "B-previous"),
            ::install,
            apply = { false },
            restorePrevious = { install("A") },
        )
        assertNull(result.switchedTo)
        assertTrue(result.keptPrevious)
        assertEquals("A", running)
    }

    @Test
    fun noAnswerStopsTheStep() = runBlocking {
        var restored = false
        val result = switchWithFallback(
            listOf("B", "B-previous"),
            ::install,
            apply = { null },
            restorePrevious = { restored = true; true },
        )
        assertTrue(result.unanswered)
        assertFalse(restored)
        assertEquals("B", running)
    }

    @Test
    fun withNothingToGoBackToTheSwitchFails() = runBlocking {
        val result = switchWithFallback(
            listOf("B"),
            ::install,
            apply = { false },
            restorePrevious = null,
        )
        assertNull(result.switchedTo)
        assertFalse(result.keptPrevious)
    }
}
