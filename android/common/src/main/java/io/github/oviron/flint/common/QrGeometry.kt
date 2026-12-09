package io.github.oviron.flint.common

private const val FULL_TURN = 360
private const val QUARTER_TURN = 90

/** A centered crop of a camera frame: its left and top corner and its size, in pixels. */
data class FrameCrop(val left: Int, val top: Int, val width: Int, val height: Int)

/**
 * The part of [frame] under the scan window, which covers [windowX] of the
 * upright picture's width and [windowY] of its height and sits in its
 * center. The frame turned by [rotationDegrees] is the upright picture, so a
 * frame on its side takes the two shares the other way round.
 */
fun centeredCrop(
    frame: FrameCrop,
    rotationDegrees: Int,
    windowX: Double,
    windowY: Double,
): FrameCrop {
    val sideways = rotationDegrees % (2 * QUARTER_TURN) != 0
    val shareX = (if (sideways) windowY else windowX).coerceIn(0.0, 1.0)
    val shareY = (if (sideways) windowX else windowY).coerceIn(0.0, 1.0)
    val w = (frame.width * shareX).toInt().coerceIn(1, frame.width)
    val h = (frame.height * shareY).toInt().coerceIn(1, frame.height)
    return FrameCrop(frame.left + (frame.width - w) / 2, frame.top + (frame.height - h) / 2, w, h)
}

/**
 * Clockwise quarter turns that make the camera preview upright on a display
 * turned by [displayDegrees] from its natural orientation.
 *
 * A surface that applies the camera's transform ([handlesRotation]) already
 * shows the picture upright in the natural orientation, so only the display's
 * turn is undone. Otherwise the raw frame is turned by the sensor's angle for
 * that display, [sensorDegrees].
 */
fun previewQuarterTurns(handlesRotation: Boolean, displayDegrees: Int, sensorDegrees: Int): Int {
    val degrees = if (handlesRotation) FULL_TURN - displayDegrees else sensorDegrees
    return Math.floorMod(degrees, FULL_TURN) / QUARTER_TURN
}

/**
 * The power of two a [width] x [height] picture is sampled down by so that
 * its longer side is at most [maxSide].
 */
fun sampleSizeFor(width: Int, height: Int, maxSide: Int): Int {
    var sample = 1
    while (maxOf(width, height) / sample > maxSide) sample *= 2
    return sample
}
