package io.github.oviron.flint.common.networkrules

import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class HotSwitchTest {
    // config.yaml, as the steps below leave it.
    private var file = "A"
    private var before: String? = null

    private fun install(config: String): Boolean {
        before = file
        file = config
        return true
    }

    private val settled = mutableListOf<Boolean?>()

    private fun settle(took: Boolean?) {
        settled += took
        if (took != true) file = before!!
        before = null
    }

    @Test
    fun theBakedProfileIsTakenWhenTheCoreAcceptsIt() = runBlocking {
        val result = switchWithFallback(listOf("B", "B-previous"), ::install, apply = { it == "B" }, ::settle)
        assertEquals("B", result.switchedTo)
        assertEquals("B", file)
    }

    @Test
    fun aRefusedScriptFallsBackToThePreviousScript() = runBlocking {
        val tried = mutableListOf<String>()
        val result = switchWithFallback(
            listOf("B", "B-previous"),
            ::install,
            apply = { tried += it; it == "B-previous" },
            ::settle,
        )
        assertEquals(listOf("B", "B-previous"), tried)
        assertEquals("B-previous", result.switchedTo)
        assertEquals("B-previous", file)
    }

    @Test
    fun whenNothingIsTakenTheFileHoldsWhatRuns() = runBlocking {
        val result = switchWithFallback(listOf("B", "B-previous"), ::install, apply = { false }, ::settle)
        assertNull(result.switchedTo)
        assertFalse(result.unanswered)
        assertEquals("A", file)
    }

    @Test
    fun noAnswerStopsTheStepAndPutsTheFileBack() = runBlocking {
        val tried = mutableListOf<String>()
        val result = switchWithFallback(
            listOf("B", "B-previous"),
            ::install,
            apply = { tried += it; null },
            ::settle,
        )
        assertTrue(result.unanswered)
        assertEquals(listOf("B"), tried)
        // Settled as unanswered, so what the core runs is marked unknown.
        assertEquals(listOf<Boolean?>(null), settled)
        assertEquals("A", file)
    }
}
