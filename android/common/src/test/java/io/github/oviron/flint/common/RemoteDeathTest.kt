package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Test

class RemoteDeathTest {

    @Test
    fun `a running tunnel is brought back while the budget allows`() {
        val budget = RecoveryBudget(maxAttempts = 3, windowMs = 600_000L)
        val steps = (1..4).map { n ->
            stepAfterRemoteDeath(wasRunning = true) { budget.tryAcquire(now = n * 1_000L) }
        }
        assertEquals(
            listOf(
                RemoteDeathStep.RECOVER,
                RemoteDeathStep.RECOVER,
                RemoteDeathStep.RECOVER,
                RemoteDeathStep.PAUSED,
            ),
            steps,
        )
    }

    @Test
    fun `a tunnel stopped by hand is not brought back and spends no budget`() {
        var asked = 0
        val step = stepAfterRemoteDeath(wasRunning = false) {
            asked++
            true
        }
        assertEquals(RemoteDeathStep.NOTHING, step)
        assertEquals(0, asked)
    }
}
