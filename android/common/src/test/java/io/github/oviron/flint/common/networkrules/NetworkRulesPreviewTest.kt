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

    private val homeFirst = listOf(mapOf("id" to 7, "tier" to 2))

    @Test
    fun matchedRuleAndItsDecision() {
        assertEquals(
            mapOf("decision" to "STOP", "ruleId" to 7, "order" to homeFirst),
            NetworkRulesPreview.answer(mirror, "WIFI", "home"),
        )
    }

    @Test
    fun noRuleFallsToTheDefault() {
        assertEquals(
            mapOf("decision" to "START", "ruleId" to null, "order" to homeFirst),
            NetworkRulesPreview.answer(mirror, "CELLULAR", null),
        )
    }

    @Test
    fun unknownTypeIsNoNetwork() {
        assertEquals(
            mapOf("decision" to "START", "ruleId" to null, "order" to homeFirst),
            NetworkRulesPreview.answer(mirror, "SATELLITE", "Home"),
        )
    }

    @Test
    fun unreadableMirrorTurnsTheRulesOff() {
        assertEquals(
            mapOf("decision" to "LEAVE_AS_IS", "ruleId" to null, "order" to emptyList<Any>()),
            NetworkRulesPreview.answer("{", "WIFI", "Home"),
        )
    }

    private fun rule(id: Int, priority: Int, conditions: String, enabled: Boolean = true, match: String = "all") =
        """{"id": $id, "match": "$match", "actionVpn": "turnOn", "priority": $priority,
            "enabled": $enabled, "conditions": [$conditions]}"""

    // The app lists and numbers the rules in the order this engine checks them,
    // and lets rules of one tier trade places: it keeps no order of its own.
    @Test
    fun theOrderIsTheEnginesWithEachRulesTier() {
        val rules = listOf(
            rule(1, 0, """{"kind": "any_wifi"}"""),
            // An exact network comes first whatever its priority.
            rule(2, 9, """{"kind": "wifi_named", "ssid": "Home"}"""),
            // A disabled rule keeps its place.
            rule(3, 1, """{"kind": "any_cellular"}""", enabled = false),
            // A rule ranks by its most specific condition, a pattern as an exact name.
            rule(
                4, 5,
                """{"kind": "any_cellular"}, {"kind": "wifi_named", "ssid": "Ho", "match": "prefix"}""",
                match = "any",
            ),
            // Not is generic, a profile gate specific.
            rule(5, 0, """{"kind": "not", "condition": {"kind": "wifi_named", "ssid": "Home"}}"""),
            rule(6, 3, """{"kind": "profile_is", "profileId": 3}"""),
            // Equal tiers go by priority, then id.
            rule(7, 0, """{"kind": "any_wifi"}"""),
        )
        // The rules off: the list keeps its order.
        val mirror = """{"enabled": false, "defaultAction": "leave", "rules": [${rules.joinToString()}]}"""
        assertEquals(
            listOf(6 to 2, 4 to 2, 2 to 2, 1 to 1, 5 to 1, 7 to 1, 3 to 1).map { (id, tier) ->
                mapOf("id" to id, "tier" to tier)
            },
            NetworkRulesPreview.answer(mirror, "NONE", null)["order"],
        )
    }
}
