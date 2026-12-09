package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class TileFeedbackTest {

    @Test
    fun `non-tile callers always keep the toast`() {
        assertEquals(true, shouldShowTileActionToast(fromTile = false, collapsePanel = true))
        assertEquals(true, shouldShowTileActionToast(fromTile = false, collapsePanel = false))
    }

    @Test
    fun `a tile tap keeps the toast only when the panel collapses`() {
        assertEquals(true, shouldShowTileActionToast(fromTile = true, collapsePanel = true))
        assertEquals(false, shouldShowTileActionToast(fromTile = true, collapsePanel = false))
    }

    @Test
    fun `a restore of a tunnel that died starts without a toast`() {
        for (fromTile in listOf(false, true)) {
            for (collapse in listOf(false, true)) {
                assertEquals(false, shouldShowStartToast(fromTile, collapse, restoring = true))
                assertEquals(
                    shouldShowTileActionToast(fromTile, collapse),
                    shouldShowStartToast(fromTile, collapse, restoring = false),
                )
            }
        }
    }

    @Test
    fun `a tile is refreshed for a settled state only`() {
        assertEquals(true, tileRefreshes(pending = false))
        assertEquals(false, tileRefreshes(pending = true))
    }

    @Test
    fun `a refused start settles the tile as off at once`() {
        assertEquals(true, tileRefreshesOnRefusedStart())
    }

    @Test
    fun `subtitle shows the profile name only while running`() {
        assertEquals("Work", tileSubtitle("Work", isRunning = true))
        assertNull(tileSubtitle("Work", isRunning = false))
    }

    @Test
    fun `subtitle hides a blank profile name even while running`() {
        assertNull(tileSubtitle("", isRunning = true))
        assertNull(tileSubtitle("   ", isRunning = true))
    }
}
