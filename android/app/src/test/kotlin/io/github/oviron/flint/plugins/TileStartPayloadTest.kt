package io.github.oviron.flint.plugins

import io.github.oviron.flint.common.RunCause
import org.junit.Assert.assertEquals
import org.junit.Test

// A network rule's start without a profile switch reaches Dart as the tile's
// does; it carries its decision's number, so Dart drops it once a later
// decision does not want the VPN on (EngineDecisions.startStands).
class TileStartPayloadTest {
    @Test
    fun `a network rule's start carries its decision's number`() {
        assertEquals(
            mapOf("restoring" to false, "request" to 3L, "decision" to 9L),
            tileStartPayload(restoring = false, request = 3, cause = RunCause.Engine(9)),
        )
    }

    @Test
    fun `any other start carries none`() {
        for (cause in listOf(RunCause.Tile, RunCause.User, RunCause.System)) {
            assertEquals(
                mapOf("restoring" to true, "request" to 4L, "decision" to null),
                tileStartPayload(restoring = true, request = 4, cause = cause),
            )
        }
    }
}
