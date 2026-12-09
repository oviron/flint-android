package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Test

private val FULL = FrameCrop(0, 0, 1280, 720)

class QrGeometryTest {

    @Test
    fun `an upright frame is cut in its center`() {
        assertEquals(FrameCrop(320, 90, 640, 540), centeredCrop(FULL, 0, 0.5, 0.75))
    }

    @Test
    fun `a frame on its side takes the window the other way round`() {
        // Upright it is 720 wide and 1280 tall: half of 720 is 360 rows here.
        assertEquals(FrameCrop(160, 180, 960, 360), centeredCrop(FULL, 90, 0.5, 0.75))
        assertEquals(FrameCrop(160, 180, 960, 360), centeredCrop(FULL, 270, 0.5, 0.75))
    }

    @Test
    fun `a window past the frame takes all of it and never nothing`() {
        assertEquals(FrameCrop(0, 0, 1280, 720), centeredCrop(FULL, 0, 1.4, 2.0))
        assertEquals(FrameCrop(639, 359, 1, 1), centeredCrop(FULL, 0, 0.0, -1.0))
    }

    @Test
    fun `the window is cut from the visible part of the frame`() {
        // The screen shows only the middle 960 columns of the frame.
        assertEquals(
            FrameCrop(400, 90, 480, 540),
            centeredCrop(FrameCrop(160, 0, 960, 720), 0, 0.5, 0.75),
        )
    }

    @Test
    fun `a surface with the camera's transform undoes only the display's turn`() {
        assertEquals(0, previewQuarterTurns(true, 0, 90))
        assertEquals(3, previewQuarterTurns(true, 90, 0))
        assertEquals(2, previewQuarterTurns(true, 180, 270))
        assertEquals(1, previewQuarterTurns(true, 270, 180))
    }

    @Test
    fun `a raw surface turns the frame by the sensor's angle`() {
        assertEquals(1, previewQuarterTurns(false, 0, 90))
        assertEquals(0, previewQuarterTurns(false, 90, 0))
        assertEquals(3, previewQuarterTurns(false, 0, 270))
    }

    @Test
    fun `a picture is sampled down by powers of two to fit`() {
        assertEquals(1, sampleSizeFor(2048, 1000, 2048))
        assertEquals(2, sampleSizeFor(2049, 1000, 2048))
        assertEquals(2, sampleSizeFor(3000, 4000, 2048))
        assertEquals(4, sampleSizeFor(8000, 1000, 2048))
        assertEquals(8, sampleSizeFor(9000, 1000, 2048))
    }
}
