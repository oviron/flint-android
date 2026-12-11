package io.github.oviron.flint.common.networkrules

import com.google.gson.JsonParser
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class NetworkRulesEngineTest {

    private fun rule(
        conditions: List<NetworkCondition>,
        action: NetworkRuleAction,
        priority: Int = 0,
        enabled: Boolean = true,
        id: Int = 0,
        name: String? = null,
        profileId: Long? = null,
        matchMode: NetworkMatchMode = NetworkMatchMode.ALL,
    ) = NetworkRule(
        id, name, conditions, action, priority, enabled, profileId, matchMode,
    )

    @Test
    fun emptyRulesNoMatch() {
        assertNull(
            NetworkRulesEngine.evaluate(emptyList(), NetworkSnapshot(NetworkRuleType.CELLULAR)),
        )
    }

    @Test
    fun disabledRuleSkipped() {
        val rules = listOf(
            rule(listOf(NetworkCondition.AnyCellular), NetworkRuleAction.TURN_ON, enabled = false),
        )
        assertNull(NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.CELLULAR)))
    }

    @Test
    fun wifiNamedCaseInsensitiveMatch() {
        val rules = listOf(rule(listOf(NetworkCondition.WifiNamed("Home")), NetworkRuleAction.TURN_OFF))
        assertEquals(
            NetworkRuleAction.TURN_OFF,
            NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.WIFI, "home")),
        )
    }

    @Test
    fun wifiNamedNoMatchWhenSsidNull() {
        val rules = listOf(rule(listOf(NetworkCondition.WifiNamed("Home")), NetworkRuleAction.TURN_OFF))
        assertNull(NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.WIFI, null)))
    }

    @Test
    fun namedWifiBeatsAnyWifiRegardlessOfPriority() {
        val rules = listOf(
            rule(listOf(NetworkCondition.AnyWifi), NetworkRuleAction.TURN_ON, priority = 0, name = "any"),
            rule(listOf(NetworkCondition.WifiNamed("Home")), NetworkRuleAction.TURN_OFF, priority = 10, name = "home"),
        )
        assertEquals(
            NetworkRuleAction.TURN_OFF,
            NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.WIFI, "Home")),
        )
    }

    @Test
    fun equalSpecificityFallsBackToPriority() {
        val rules = listOf(
            rule(listOf(NetworkCondition.AnyCellular), NetworkRuleAction.TURN_OFF, priority = 5),
            rule(listOf(NetworkCondition.AnyCellular), NetworkRuleAction.TURN_ON, priority = 0),
        )
        assertEquals(
            NetworkRuleAction.TURN_ON,
            NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.CELLULAR)),
        )
    }

    @Test
    fun anyEthernetMatches() {
        val rules = listOf(rule(listOf(NetworkCondition.AnyEthernet), NetworkRuleAction.TURN_ON))
        assertEquals(
            NetworkRuleAction.TURN_ON,
            NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.ETHERNET)),
        )
        assertNull(NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.CELLULAR)))
    }

    @Test
    fun resolveMatchingRuleWinsOverDefault() {
        val rules = listOf(rule(listOf(NetworkCondition.AnyCellular), NetworkRuleAction.TURN_ON))
        assertEquals(
            NetworkDecision.START,
            NetworkRulesEngine.resolve(rules, NetworkSnapshot(NetworkRuleType.CELLULAR), DefaultNetworkAction.TURN_OFF),
        )
    }

    @Test
    fun resolveNoMatchAppliesDefault() {
        assertEquals(
            NetworkDecision.LEAVE_AS_IS,
            NetworkRulesEngine.resolve(emptyList(), NetworkSnapshot(NetworkRuleType.CELLULAR), DefaultNetworkAction.LEAVE_AS_IS),
        )
        assertEquals(
            NetworkDecision.STOP,
            NetworkRulesEngine.resolve(emptyList(), NetworkSnapshot(NetworkRuleType.WIFI, "Cafe"), DefaultNetworkAction.TURN_OFF),
        )
    }

    @Test
    fun resolveDisabledMirrorIsNoop() {
        val mirror = RulesMirror(
            enabled = false,
            defaultAction = DefaultNetworkAction.TURN_ON,
            rules = listOf(rule(listOf(NetworkCondition.AnyCellular), NetworkRuleAction.TURN_ON)),
        )
        assertEquals(
            NetworkDecision.LEAVE_AS_IS,
            NetworkRulesEngine.resolve(mirror, NetworkSnapshot(NetworkRuleType.CELLULAR)),
        )
    }

    @Test
    fun codecParsesMirrorAndAppliesDecision() {
        val json = """
            {"version":1,"enabled":true,"defaultAction":"turnOff",
             "rules":[{"id":1,"name":"Home","actionVpn":"turnOff","priority":0,"enabled":true,
                       "conditions":[{"kind":"wifi_named","ssid":"Home"}]}]}
        """.trimIndent()
        val mirror = NetworkRulesCodec.parse(json)
        assertTrue(mirror.enabled)
        assertEquals(DefaultNetworkAction.TURN_OFF, mirror.defaultAction)
        assertEquals(1, mirror.rules.size)
        assertEquals(
            NetworkDecision.STOP,
            NetworkRulesEngine.resolve(mirror, NetworkSnapshot(NetworkRuleType.WIFI, "home")),
        )
    }

    @Test
    fun codecSkipsUnknownConditionKind() {
        val json = """
            {"enabled":true,"defaultAction":"leaveAsIs",
             "rules":[{"id":1,"actionVpn":"turnOn","priority":0,"enabled":true,
                       "conditions":[{"kind":"future_geofence","lat":1,"lon":2}]}]}
        """.trimIndent()
        val mirror = NetworkRulesCodec.parse(json)
        // Rule survives but with no usable conditions => never matches.
        assertEquals(1, mirror.rules.size)
        assertTrue(mirror.rules[0].conditions.isEmpty())
        assertEquals(
            NetworkDecision.LEAVE_AS_IS,
            NetworkRulesEngine.resolve(mirror, NetworkSnapshot(NetworkRuleType.WIFI, "x")),
        )
    }

    @Test
    fun codecReturnsDisabledOnMalformedJson() {
        val mirror = NetworkRulesCodec.parse("not json at all")
        assertEquals(NetworkRulesCodec.disabled, mirror)
    }

    @Test
    fun resolveFullCarriesProfileTarget() {
        val mirror = RulesMirror(
            enabled = true,
            defaultAction = DefaultNetworkAction.LEAVE_AS_IS,
            rules = listOf(
                rule(listOf(NetworkCondition.AnyCellular), NetworkRuleAction.LEAVE, profileId = 7),
            ),
            bundles = mapOf(7L to workBundle),
        )
        val res = NetworkRulesEngine.resolveFull(mirror, NetworkSnapshot(NetworkRuleType.CELLULAR))
        // vpn=LEAVE + default LEAVE_AS_IS => no VPN change, but the profile switches.
        assertEquals(NetworkDecision.LEAVE_AS_IS, res.decision)
        assertEquals(7L, res.profileId)
        assertEquals(mapOf("GLOBAL" to "us"), res.selectedMap)
        assertEquals("Work", res.profileName)
        assertEquals(workBundle.accessControl, res.accessControl)
        assertEquals(workBundle, res.bundle)
    }

    @Test
    fun aProfileWithoutABundleHasNoSettingsToSwitchWith() {
        val mirror = RulesMirror(
            enabled = true,
            defaultAction = DefaultNetworkAction.LEAVE_AS_IS,
            rules = listOf(rule(listOf(NetworkCondition.AnyCellular), NetworkRuleAction.TURN_ON, profileId = 8)),
            bundles = mapOf(7L to workBundle),
        )
        val res = NetworkRulesEngine.resolveFull(mirror, NetworkSnapshot(NetworkRuleType.CELLULAR))
        assertEquals(NetworkDecision.START, res.decision)
        assertEquals(8L, res.profileId)
        assertNull(res.bundle)
        assertNull(res.accessControl)
        assertEquals(emptyMap<String, String>(), res.selectedMap)
    }

    @Test
    fun aProfileTheAppCouldNotBuildSaysWhy() {
        val json = """
            {"enabled":true,"defaultAction":"leaveAsIs",
             "profiles":{"8":{"refused":"no proxy group","name":"Work"}},
             "rules":[{"id":1,"actionVpn":"turnOn","actionProfileId":8,"priority":0,"enabled":true,
                       "conditions":[{"kind":"any_cellular"}]}]}
        """.trimIndent()
        val mirror = NetworkRulesCodec.parse(json)
        assertTrue(mirror.bundles.isEmpty())
        assertEquals(mapOf(8L to ProfileRefusal("no proxy group", "Work")), mirror.refusals)
        val res = NetworkRulesEngine.resolveFull(mirror, NetworkSnapshot(NetworkRuleType.CELLULAR))
        assertEquals(8L, res.profileId)
        assertNull(res.bundle)
        assertEquals("no proxy group", res.refusal)
        assertEquals("Work", res.profileName)
    }

    @Test
    fun aStartForAProfileWithoutABundleDoesNotRun() {
        val unbuilt = NetworkResolution(NetworkDecision.START, 8L, emptyMap(), null, ruleId = 1)
        // Down: a start would bring the tunnel up on the profile before.
        assertNull(actuationOf(unbuilt, up = false))
        // A start without a profile, or with one built, runs as before.
        assertEquals(
            NetworkDecision.START,
            actuationOf(unbuilt.copy(profileId = null), up = false),
        )
        assertEquals(
            NetworkDecision.START,
            actuationOf(unbuilt.copy(bundle = workBundle), up = false),
        )
        // A stop is not held back by the profile.
        assertEquals(
            NetworkDecision.STOP,
            actuationOf(unbuilt.copy(decision = NetworkDecision.STOP), up = true),
        )
    }

    // Dart hears it, so a start an older decision handed over with another
    // profile's switch does not run in its place.
    @Test
    fun aStartForAProfileWithoutABundleIsHeld() {
        val unbuilt = NetworkResolution(NetworkDecision.START, 8L, emptyMap(), null, ruleId = 1)
        assertTrue(unbuilt.startHeld())
        assertFalse(unbuilt.copy(profileId = null).startHeld())
        assertFalse(unbuilt.copy(bundle = workBundle).startHeld())
        assertFalse(unbuilt.copy(decision = NetworkDecision.STOP).startHeld())
    }

    private val workBundle = ProfileBundle(
        dir = "7-1",
        accessControl = """{"enable":true,"mode":"acceptSelected","acceptList":["org.example.bank"]}""",
        revision = 1700,
        name = "Work",
        selectedMap = mapOf("GLOBAL" to "us"),
    )

    @Test
    fun resolveFullNoMatchHasNoProfile() {
        val res = NetworkRulesEngine.resolveFull(
            RulesMirror(true, DefaultNetworkAction.TURN_OFF, emptyList()),
            NetworkSnapshot(NetworkRuleType.WIFI, "x"),
        )
        assertEquals(NetworkDecision.STOP, res.decision)
        assertNull(res.profileId)
    }

    @Test
    fun codecReadsAProfileFromItsBundle() {
        val json = """
            {"version":4,"enabled":true,"defaultAction":"leaveAsIs","activeProfileId":3,
             "profiles":{"7":{"bundle":"7-1700","revision":1700,"name":"Work",
                              "selectedMap":{"GLOBAL":"us"},"previous":true,
                              "accessControl":{"enable":true,"mode":"acceptSelected","acceptList":["org.example.bank"]}}},
             "rules":[{"id":1,"actionVpn":"turnOn","actionProfileId":7,"priority":0,"enabled":true,
                       "conditions":[{"kind":"any_cellular"}]}]}
        """.trimIndent()
        val mirror = NetworkRulesCodec.parse(json)
        assertEquals(3L, mirror.activeProfileId)
        val res = NetworkRulesEngine.resolveFull(mirror, NetworkSnapshot(NetworkRuleType.CELLULAR))
        assertEquals(NetworkDecision.START, res.decision)
        assertEquals(7L, res.profileId)
        assertEquals("Work", res.profileName)
        assertEquals(mapOf("GLOBAL" to "us"), res.selectedMap)
        assertEquals(
            """{"enable":true,"mode":"acceptSelected","acceptList":["org.example.bank"]}""",
            res.accessControl,
        )
        assertEquals("7-1700", res.bundle?.dir)
        assertEquals(1700L, res.bundle?.revision)
        assertTrue(res.bundle!!.hasPrevious)
    }

    @Test
    fun codecLeavesOutABundleWithoutItsAppsOrWithAPathOut() {
        val json = """
            {"version":4,"enabled":true,"defaultAction":"leaveAsIs",
             "profiles":{"7":{"bundle":"7-1700","name":"Work"},
                         "8":{"bundle":"../8","accessControl":{"enable":false}},
                         "9":{"bundle":"9-1","accessControl":{"enable":false}}},
             "rules":[]}
        """.trimIndent()
        assertEquals(setOf(9L), NetworkRulesCodec.parse(json).bundles.keys)
    }

    @Test
    fun codecKeepsSnowflakeProfileIdsWhole() {
        val json = """
            {"version":2,"enabled":true,"defaultAction":"leaveAsIs","activeProfileId":333283346308141056,
             "rules":[{"id":1,"actionVpn":"turnOn","actionProfileId":333283346308141057,"priority":0,
                       "enabled":true,"conditions":[{"kind":"any_cellular"},
                       {"kind":"profile_is","profileId":333283346308141056}]}]}
        """.trimIndent()
        val mirror = NetworkRulesCodec.parse(json)
        assertEquals(333283346308141056L, mirror.activeProfileId)
        val res = NetworkRulesEngine.resolveFull(mirror, NetworkSnapshot(NetworkRuleType.CELLULAR))
        assertEquals(NetworkDecision.START, res.decision)
        assertEquals(333283346308141057L, res.profileId)
    }

    @Test
    fun profileGateMatchesOnlyActiveProfile() {
        val rules = listOf(
            rule(
                listOf(NetworkCondition.AnyCellular, NetworkCondition.ProfileIs(5)),
                NetworkRuleAction.TURN_OFF,
            ),
        )
        // cellular + active profile 5 -> match -> STOP
        assertEquals(
            NetworkDecision.STOP,
            NetworkRulesEngine.resolve(
                rules,
                NetworkSnapshot(NetworkRuleType.CELLULAR),
                DefaultNetworkAction.LEAVE_AS_IS,
                5,
            ),
        )
        // cellular + active profile 9 -> gate fails -> default LEAVE
        assertEquals(
            NetworkDecision.LEAVE_AS_IS,
            NetworkRulesEngine.resolve(
                rules,
                NetworkSnapshot(NetworkRuleType.CELLULAR),
                DefaultNetworkAction.LEAVE_AS_IS,
                9,
            ),
        )
    }

    @Test
    fun codecParsesProfileGate() {
        val json = """
            {"version":2,"enabled":true,"defaultAction":"leaveAsIs","activeProfileId":3,
             "rules":[{"id":1,"actionVpn":"turnOff","priority":0,"enabled":true,
                       "conditions":[{"kind":"any_cellular"},{"kind":"profile_is","profileId":3}]}]}
        """.trimIndent()
        val mirror = NetworkRulesCodec.parse(json)
        assertEquals(2, mirror.rules[0].conditions.size)
        // mirror.activeProfileId (3) == gate -> matches -> STOP
        assertEquals(
            NetworkDecision.STOP,
            NetworkRulesEngine.resolve(mirror, NetworkSnapshot(NetworkRuleType.CELLULAR)),
        )
    }

    @Test
    fun anyModeMatchesAnyCondition() {
        val rules = listOf(
            rule(
                listOf(NetworkCondition.WifiNamed("A"), NetworkCondition.WifiNamed("B")),
                NetworkRuleAction.TURN_ON,
                matchMode = NetworkMatchMode.ANY,
            ),
        )
        assertEquals(
            NetworkRuleAction.TURN_ON,
            NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.WIFI, "B")),
        )
        assertNull(NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.WIFI, "C")))
    }

    @Test
    fun codecDefaultsMatchModeToAll() {
        val json = """
            {"version":3,"enabled":true,"defaultAction":"leaveAsIs",
             "rules":[{"id":1,"actionVpn":"turnOff","priority":0,"enabled":true,
                       "conditions":[{"kind":"any_cellular"}]}]}
        """.trimIndent()
        val mirror = NetworkRulesCodec.parse(json)
        assertEquals(NetworkMatchMode.ALL, mirror.rules[0].matchMode)
    }

    @Test
    fun codecParsesAnyMatchMode() {
        val json = """
            {"version":3,"enabled":true,"defaultAction":"leaveAsIs",
             "rules":[{"id":1,"match":"any","actionVpn":"turnOn","priority":0,"enabled":true,
                       "conditions":[{"kind":"wifi_named","ssid":"A"},
                                     {"kind":"wifi_named","ssid":"B"}]}]}
        """.trimIndent()
        val mirror = NetworkRulesCodec.parse(json)
        assertEquals(NetworkMatchMode.ANY, mirror.rules[0].matchMode)
        assertEquals(
            NetworkDecision.START,
            NetworkRulesEngine.resolve(mirror, NetworkSnapshot(NetworkRuleType.WIFI, "B")),
        )
    }

    @Test
    fun wifiPrefixMatches() {
        val rules = listOf(
            rule(
                listOf(NetworkCondition.WifiNamed("Airport", WifiMatch.PREFIX)),
                NetworkRuleAction.TURN_ON,
            ),
        )
        assertEquals(
            NetworkRuleAction.TURN_ON,
            NetworkRulesEngine.evaluate(
                rules,
                NetworkSnapshot(NetworkRuleType.WIFI, "Airport Free"),
            ),
        )
        assertNull(
            NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.WIFI, "My Airport")),
        )
    }

    @Test
    fun notInvertsInner() {
        val rules = listOf(
            rule(
                listOf(
                    NetworkCondition.AnyWifi,
                    NetworkCondition.Not(NetworkCondition.WifiNamed("Home")),
                ),
                NetworkRuleAction.TURN_ON,
            ),
        )
        assertEquals(
            NetworkRuleAction.TURN_ON,
            NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.WIFI, "Cafe")),
        )
        assertNull(
            NetworkRulesEngine.evaluate(rules, NetworkSnapshot(NetworkRuleType.WIFI, "Home")),
        )
    }

    // A tunnel that looks off may still have a start on its way: one waiting
    // for consent or the notification permission, or one Dart has queued. The
    // stop is carried out all the same; with nothing to end it ends nothing.
    @Test
    fun aStopIsCarriedOutWhateverTheTunnelLooksLike() {
        assertEquals(NetworkDecision.STOP, actuation(NetworkDecision.STOP, up = true))
        assertEquals(NetworkDecision.STOP, actuation(NetworkDecision.STOP, up = false))
    }

    @Test
    fun startOnlyWhenTheTunnelIsDown() {
        assertEquals(NetworkDecision.START, actuation(NetworkDecision.START, up = false))
        assertNull(actuation(NetworkDecision.START, up = true))
        assertNull(actuation(NetworkDecision.LEAVE_AS_IS, up = false))
    }

    @Test
    fun `a start the rule wants goes with the profile switch handed to the app`() {
        // Config A loaded, the rule wants the VPN on with B: a start apart from
        // the switch could bring the tunnel up on A before B is applied.
        assertEquals(true, startGoesWithSwitch(switchHandedToApp = true, act = NetworkDecision.START))
        assertEquals(false, startGoesWithSwitch(switchHandedToApp = false, act = NetworkDecision.START))
        assertEquals(false, startGoesWithSwitch(switchHandedToApp = true, act = NetworkDecision.STOP))
        assertEquals(false, startGoesWithSwitch(switchHandedToApp = true, act = null))
    }

    @Test
    fun manualSwitchArmsOnlyAfterAForegroundApply() {
        val echoed = EngineProfile(id = 7, from = 6, echoed = true)
        // No prior foreground apply: unarmed, never a manual switch.
        assertNull(decideManualSwitch(active = 7, engine = null))
        // Active equals what the engine applied: not manual.
        assertNull(decideManualSwitch(active = 7, engine = echoed))
        // Null active (headless apply): unattributable, not manual.
        assertNull(decideManualSwitch(active = null, engine = echoed))
        // Divergent after Dart echoed the engine's pick: the user switched by hand.
        assertEquals(8L, decideManualSwitch(active = 8, engine = echoed))
    }

    @Test
    fun theEngineRunsAStartItselfUnlessHeldOrCarriedByTheSwitch() {
        val start = NetworkResolution(NetworkDecision.START, 8L, emptyMap(), null, bundle = workBundle)
        // Down, the app open: the switch to 8 carries the start.
        assertFalse(engineStartsItself(start, running = false, switchToApp = true))
        // Without the app, or up already (a switch without a start), its own.
        assertTrue(engineStartsItself(start, running = false, switchToApp = false))
        assertTrue(engineStartsItself(start, running = true, switchToApp = true))
        // No profile picked: its own; one the app could not build: held.
        assertTrue(engineStartsItself(start.copy(profileId = null), running = false, switchToApp = true))
        assertFalse(engineStartsItself(start.copy(bundle = null), running = false, switchToApp = false))
    }

    // A replay waits for a stop to land; the person may pick a profile
    // meanwhile, which the app writes to the mirror. That is a pick by hand
    // whether or not an apply of the engine's armed the detection, and the
    // replay must not switch it back.
    @Test
    fun aProfilePickedSinceTheDecisionIsThePersonsUnlessTheEngineHandedItOver() {
        // Decided with 6 running; 9 picked since, no apply of the engine's yet.
        assertTrue(pickedSince(decidedWith = 6, active = 9, engine = null))
        // The engine's own switch to 7, before and after the app echoed it.
        assertFalse(pickedSince(decidedWith = 6, active = 7, engine = engineProfileApplied(7, 6)))
        assertFalse(pickedSince(decidedWith = 6, active = 7, engine = EngineProfile(7, 6, echoed = true)))
        // Nothing changed, or no profile known.
        assertFalse(pickedSince(decidedWith = 6, active = 6, engine = null))
        assertFalse(pickedSince(decidedWith = 6, active = null, engine = null))
    }

    // The engine applied 6 and handed the app a switch to 7, queued behind it;
    // a later decision with no switch came, and the app dropped 7 in its turn.
    // 6 runs: no pick by hand, so the rules do not freeze on this network.
    @Test
    fun aDroppedSwitchIsExpectedNoMore() {
        val handed = engineProfileApplied(target = 7, active = 5, request = 9)
        // The app says 6 runs as it drops the switch to 7.
        val dropped = handed.dropped(request = 9, active = 6)
        assertNull(decideManualSwitch(active = 6, engine = dropped))
        // Detection stays armed against what runs: a later pick of 8 is the person's.
        assertEquals(8L, decideManualSwitch(active = 8, engine = dropped))
        // Another switch's drop leaves it; none, none.
        assertEquals(handed, handed.dropped(request = 8, active = 6))
        assertNull(null.dropped(request = 9, active = 6))
    }

    @Test
    fun anApplyDartHasNotEchoedIsNoManualPickHoweverLongItTakes() {
        // The engine handed profile 7 to Dart while 6 ran.
        val handed = engineProfileApplied(target = 7, active = 6)
        assertEquals(EngineProfile(id = 7, from = 6, echoed = false), handed)
        // The mirror still shows 6, a second or a minute later: not a pick.
        assertNull(decideManualSwitch(active = 6, engine = handed))
        assertEquals(handed, handed.seen(active = 6))
        // A profile that is neither is the person's.
        assertEquals(8L, decideManualSwitch(active = 8, engine = handed))
        // The echo arrives: from then on a change is the person's.
        val echoed = handed.seen(active = 7)
        assertEquals(true, echoed?.echoed)
        assertNull(decideManualSwitch(active = 7, engine = echoed))
        assertEquals(6L, decideManualSwitch(active = 6, engine = echoed))
        // Handed while the mirror already shows it: echoed at once.
        assertEquals(true, engineProfileApplied(target = 7, active = 7).echoed)
    }

    @Test
    fun aRollbackDartSettlesForTheEnginesSwitchIsNoManualPick() {
        // The engine hands B (7) to Dart with request 4 while A (6) runs; Dart applies
        // it, the mirror echoes B, then the core refuses B and Dart rolls back to A.
        val echoed = engineProfileApplied(target = 7, active = 6, request = 4).seen(active = 7)
        assertEquals(6L, decideManualSwitch(active = 6, engine = echoed))
        // Dart says where request 4 ended: A is the engine's outcome, not a pick.
        val settled = echoed.settled(request = 4, active = 6)
        assertNull(decideManualSwitch(active = 6, engine = settled))
        // A pick after that is the person's.
        assertEquals(8L, decideManualSwitch(active = 8, engine = settled))
        // Another request's word changes nothing.
        assertEquals(echoed, echoed.settled(request = 5, active = 6))
    }

    @Test
    fun aNewNetworkTakesTheActiveProfileAsItsBaseline() {
        val echoed = EngineProfile(id = 7, from = 6, echoed = true)
        // A switch made on the old network is not carried over as manual.
        val rebased = rebaseOnNetworkChange(echoed, active = 8)
        assertEquals(EngineProfile(id = 8, from = 8, echoed = true), rebased)
        assertNull(decideManualSwitch(active = 8, engine = rebased))
        // Dart has not echoed the engine's apply yet: keep waiting for it.
        val handed = EngineProfile(id = 7, from = 6, echoed = false)
        assertEquals(handed, rebaseOnNetworkChange(handed, active = 6))
        // Unarmed stays unarmed, and no active profile disarms.
        assertNull(rebaseOnNetworkChange(null, active = 8))
        assertNull(rebaseOnNetworkChange(echoed, active = null))
    }

    @Test
    fun manualToggleAgainstTheRulesOverridesInBothDirections() {
        // The rule says off, the person turns the tunnel on.
        assertEquals(ManualOverride.VPN_ON, overrideAfterManualToggle(null, running = true, desired = false))
        // The rule says on, the person turns it off.
        assertEquals(ManualOverride.VPN_OFF, overrideAfterManualToggle(null, running = false, desired = true))
        // A second flip against the rules takes the latest direction.
        assertEquals(
            ManualOverride.VPN_OFF,
            overrideAfterManualToggle(ManualOverride.PROFILE, running = false, desired = true),
        )
    }

    @Test
    fun aToggleBackToTheRulesHandsControlBack() {
        assertNull(overrideAfterManualToggle(ManualOverride.VPN_ON, running = false, desired = false))
        assertNull(overrideAfterManualToggle(ManualOverride.VPN_OFF, running = true, desired = true))
        // A manual profile pick stays pinned.
        assertEquals(
            ManualOverride.PROFILE,
            overrideAfterManualToggle(ManualOverride.PROFILE, running = true, desired = true),
        )
    }

    @Test
    fun withNoWishOfTheEngineAToggleOverridesNothing() {
        assertNull(engineDesire(NetworkDecision.LEAVE_AS_IS))
        assertEquals(true, engineDesire(NetworkDecision.START))
        assertEquals(false, engineDesire(NetworkDecision.STOP))
        assertNull(overrideAfterManualToggle(null, running = true, desired = null))
        assertEquals(
            ManualOverride.VPN_ON,
            overrideAfterManualToggle(ManualOverride.VPN_ON, running = false, desired = null),
        )
    }

    @Test
    fun resolveFullNamesTheMatchedRule() {
        val mirror = RulesMirror(
            enabled = true,
            defaultAction = DefaultNetworkAction.TURN_ON,
            rules = listOf(
                rule(listOf(NetworkCondition.AnyWifi), NetworkRuleAction.TURN_ON, priority = 0, id = 1),
                rule(listOf(NetworkCondition.WifiNamed("Home")), NetworkRuleAction.TURN_OFF, priority = 5, id = 2),
            ),
        )
        assertEquals(2, NetworkRulesEngine.resolveFull(mirror, NetworkSnapshot(NetworkRuleType.WIFI, "Home")).ruleId)
        assertNull(NetworkRulesEngine.resolveFull(mirror, NetworkSnapshot(NetworkRuleType.CELLULAR)).ruleId)
        assertNull(
            NetworkRulesEngine.resolveFull(
                mirror.copy(enabled = false),
                NetworkSnapshot(NetworkRuleType.WIFI, "Home"),
            ).ruleId,
        )
    }

    @Test
    fun goldenVectorsMatchAcrossEngines() {
        val text = javaClass.getResource("/network_rules_golden.json")!!.readText()
        val cases = JsonParser.parseString(text).asJsonObject.getAsJsonArray("cases")
        for (element in cases) {
            val case = element.asJsonObject
            val name = case.get("name").asString
            val mirror = NetworkRulesCodec.parse(case.toString())
            val snap = case.getAsJsonObject("snapshot")
            val snapshot = NetworkSnapshot(
                when (snap.get("type").asString) {
                    "wifi" -> NetworkRuleType.WIFI
                    "cellular" -> NetworkRuleType.CELLULAR
                    "ethernet" -> NetworkRuleType.ETHERNET
                    else -> NetworkRuleType.NONE
                },
                if (snap.has("ssid") && !snap.get("ssid").isJsonNull) snap.get("ssid").asString else null,
            )
            val expected = when (case.get("expect").asString) {
                "start" -> NetworkDecision.START
                "stop" -> NetworkDecision.STOP
                else -> NetworkDecision.LEAVE_AS_IS
            }
            assertEquals(name, expected, NetworkRulesEngine.resolve(mirror, snapshot))
        }
    }

    @Test
    fun codecParsesWifiMatchAndNot() {
        val json = """
            {"version":3,"enabled":true,"defaultAction":"leaveAsIs",
             "rules":[{"id":1,"actionVpn":"turnOn","priority":0,"enabled":true,
                       "conditions":[{"kind":"any_wifi"},
                                     {"kind":"not","condition":{"kind":"wifi_named","ssid":"Home"}},
                                     {"kind":"wifi_named","ssid":"Airport","match":"prefix"}]}]}
        """.trimIndent()
        val mirror = NetworkRulesCodec.parse(json)
        val conditions = mirror.rules[0].conditions
        assertEquals(3, conditions.size)
        assertTrue(conditions[1] is NetworkCondition.Not)
        assertEquals(
            WifiMatch.PREFIX,
            (conditions[2] as NetworkCondition.WifiNamed).match,
        )
    }
}
