package io.github.oviron.flint.common.networkrules

import org.junit.Assert.assertEquals
import org.junit.Test

class NetworkRulesPreviewTest {

    // As Dart's encodeNetworkRulesMirror writes it: the home Wi-Fi turns the
    // VPN off, anything else follows the default, on.
    private val mirror = """
        {"version": 4, "enabled": true, "defaultAction": "turnOn",
         "activeProfileId": 3, "profiles": {},
         "rules": [
           {"id": 7, "name": "Home", "match": "all", "actionVpn": "turnOff",
            "priority": 0, "enabled": true,
            "conditions": [{"kind": "wifi_named", "ssid": "Home"}]}
         ]}
    """.trimIndent()

    @Test
    fun matchedRuleAndItsDecision() {
        assertEquals(
            mapOf("decision" to "STOP", "ruleId" to 7),
            NetworkRulesPreview.answer(mirror, "WIFI", "home"),
        )
    }

    @Test
    fun noRuleFallsToTheDefault() {
        assertEquals(
            mapOf("decision" to "START", "ruleId" to null),
            NetworkRulesPreview.answer(mirror, "CELLULAR", null),
        )
    }

    @Test
    fun unknownTypeIsNoNetwork() {
        assertEquals(
            mapOf("decision" to "START", "ruleId" to null),
            NetworkRulesPreview.answer(mirror, "SATELLITE", "Home"),
        )
    }

    @Test
    fun unreadableMirrorTurnsTheRulesOff() {
        assertEquals(
            mapOf("decision" to "LEAVE_AS_IS", "ruleId" to null),
            NetworkRulesPreview.answer("{", "WIFI", "Home"),
        )
    }
}
