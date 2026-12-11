package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.RunCause
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.async
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

// A run state the engine brought about is never a toggle by hand, and one it
// did not bring about always is: no time window decides it.
class ManualOverrideByCauseTest {
    private val engine = RunCause.Engine(decision = 3)

    @Test
    fun `a slow engine start is not taken for manual`() {
        // The rule wants the VPN on; its start fails late and settles STOP.
        assertNull(overrideAfterTransition(null, running = false, desired = true, cause = engine))
        // Or lands late: nothing to override either.
        assertNull(overrideAfterTransition(null, running = true, desired = true, cause = engine))
        // An override in place stays as it is.
        assertEquals(
            ManualOverride.PROFILE,
            overrideAfterTransition(ManualOverride.PROFILE, running = false, desired = true, cause = engine),
        )
    }

    @Test
    fun `a manual tap right after an engine action is taken as manual`() {
        // The engine started the tunnel a moment ago; the person stops it from the tile.
        assertEquals(
            ManualOverride.VPN_OFF,
            overrideAfterTransition(null, running = false, desired = true, cause = RunCause.Tile),
        )
        assertEquals(
            ManualOverride.VPN_ON,
            overrideAfterTransition(null, running = true, desired = false, cause = RunCause.User),
        )
    }

    // Disconnect in Android's VPN dialog, or another VPN app taking over, is an
    // explicit off: the rules do not bring the VPN back (and with the app open,
    // Android's consent dialog with it) until the network changes.
    @Test
    fun `a revoke is an off by hand`() {
        assertEquals(
            ManualOverride.VPN_OFF,
            overrideAfterTransition(null, running = false, desired = true, cause = RunCause.Revoke),
        )
    }

    // Whatever the rule wants: leaving the VPN as it is, a later launch with
    // auto-start must not bring it back (and Android's consent dialog); and an
    // earlier VPN_ON on a network that keeps it off gives way to the off.
    @Test
    fun `a revoke is an off by hand whatever the decision`() {
        for (desired in listOf(true, false, null)) {
            for (current in listOf(null, ManualOverride.VPN_ON, ManualOverride.PROFILE)) {
                assertEquals(
                    "$desired $current",
                    ManualOverride.VPN_OFF,
                    overrideAfterTransition(current, running = false, desired = desired, cause = RunCause.Revoke),
                )
            }
        }
    }

    // A sync with :remote found the tunnel gone, without knowing why: no change
    // by hand is made of it (a revoke reported for it sets its own).
    @Test
    fun `a stop a sync found overrides nothing`() {
        assertNull(overrideAfterTransition(null, running = false, desired = true, cause = RunCause.FoundGone))
        assertEquals(
            ManualOverride.VPN_ON,
            overrideAfterTransition(ManualOverride.VPN_ON, running = false, desired = false, cause = RunCause.FoundGone),
        )
    }

    @Test
    fun `a crash right after the engine's start overrides nothing`() {
        // :remote dies once the rule turned the VPN on: STOP, then a recovery START.
        assertNull(overrideAfterTransition(null, running = false, desired = true, cause = RunCause.System))
        assertNull(overrideAfterTransition(null, running = true, desired = true, cause = RunCause.System))
        // Nor does a boot, a sync with :remote or a restore against the rule.
        assertNull(overrideAfterTransition(null, running = true, desired = false, cause = RunCause.System))
        // And what the person set stays.
        assertEquals(
            ManualOverride.VPN_ON,
            overrideAfterTransition(ManualOverride.VPN_ON, running = false, desired = false, cause = RunCause.System),
        )
    }

    private class FakeTunnel(
        val up: Boolean = true,
        val stops: Boolean = true,
        // Completed when the tunnel is down; the service may take a while.
        val down: CompletableDeferred<Unit> = CompletableDeferred(Unit),
    ) : RebuildTarget {
        val calls = mutableListOf<Pair<String, RunCause>>()
        val stopped = CompletableDeferred<Unit>()

        override fun isUpWithoutApp() = up

        override suspend fun stop(cause: RunCause) {
            calls += "stop" to cause
            stopped.complete(Unit)
        }

        override suspend fun awaitStopped(timeoutMs: Long): Boolean {
            down.await()
            return stops
        }

        override suspend fun start(cause: RunCause) {
            calls += "start" to cause
        }
    }

    @Test
    fun `restartWithProfile's stop and start are the engine's`() = runTest {
        val tunnel = FakeTunnel()
        var staged = false
        val result = rebuildTunnel(tunnel, engine, stopTimeoutMs = 20_000) { staged = true; true }

        assertEquals(Rebuild.RESTARTED, result)
        assertEquals(listOf("stop" to engine, "start" to engine), tunnel.calls)
        assertEquals(true, staged)
    }

    @Test
    fun `a rebuild leaves a tunnel it cannot or should not restart`() = runTest {
        val down = FakeTunnel(up = false)
        assertEquals(Rebuild.LEFT, rebuildTunnel(down, engine, 20_000) { true })
        assertEquals(emptyList<Pair<String, RunCause>>(), down.calls)

        val stuck = FakeTunnel(stops = false)
        assertEquals(Rebuild.NOT_STOPPED, rebuildTunnel(stuck, engine, 20_000) { error("not staged") })
        assertEquals(listOf("stop" to engine), stuck.calls)

        val superseded = FakeTunnel()
        assertEquals(Rebuild.SUPERSEDED, rebuildTunnel(superseded, engine, 20_000) { false })
        assertEquals(listOf("stop" to engine), superseded.calls)
    }

    @Test
    fun `once stopped, the start follows even if the caller is cancelled`() = runTest {
        val tunnel = FakeTunnel(down = CompletableDeferred())
        val rebuild = async { rebuildTunnel(tunnel, engine, 20_000) { true } }
        tunnel.stopped.await()
        // A network change cancels the decision that asked for the rebuild.
        rebuild.cancel()
        tunnel.down.complete(Unit)
        advanceUntilIdle()

        assertEquals(listOf("stop" to engine, "start" to engine), tunnel.calls)
    }
}
