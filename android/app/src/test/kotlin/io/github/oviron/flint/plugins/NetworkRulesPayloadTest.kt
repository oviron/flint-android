package io.github.oviron.flint.plugins

import io.github.oviron.flint.common.networkrules.NetworkDecision
import io.github.oviron.flint.common.networkrules.NetworkRuleType
import io.github.oviron.flint.networkrules.NetworkRulesStatus
import org.junit.Assert.assertEquals
import org.junit.Test

// A Wi-Fi rule hands Dart a profile switch whose start waits for the switch;
// the phone moves meanwhile to cellular, whose rule keeps the VPN off. With the
// tunnel already down there is nothing to stop, but Dart must still hear that
// decision, numbered after the switch's, to drop the start (EngineDecisions).
class NetworkRulesPayloadTest {
    @Test
    fun `a switch carries the number of the decision it belongs to`() {
        assertEquals(
            mapOf("profileId" to 5L, "request" to 10L, "start" to true, "number" to 4L),
            switchPayload(profileId = 5, request = 10, start = true, number = 4),
        )
    }

    @Test
    fun `a decision that keeps the VPN off is told with its number`() {
        val stop = NetworkRulesStatus(
            NetworkRuleType.CELLULAR,
            null,
            NetworkDecision.STOP,
            "rule 2 matched on cellular -> STOP",
            ruleId = 2,
            override = null,
            number = 5,
        )
        val payload = statusPayload(stop)
        assertEquals("STOP", payload["decision"])
        assertEquals(5L, payload["number"])
    }
}
