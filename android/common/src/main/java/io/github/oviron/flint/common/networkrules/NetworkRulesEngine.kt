package io.github.oviron.flint.common.networkrules

// Authoritative rule engine, mirror of the Dart engine.dart. Pure logic, no
// Android calls; the manual-override window is layered on by the runtime.
object NetworkRulesEngine {

    // Empty conditions => no match. Most-specific rule wins (see
    // networkRuleComparator), not creation order.
    fun evaluateRule(
        rules: List<NetworkRule>,
        snapshot: NetworkSnapshot,
        activeProfileId: Long? = null,
    ): NetworkRule? {
        val ctx = MatchContext(snapshot, activeProfileId)
        for (rule in rules.sortedWith(networkRuleComparator)) {
            if (!rule.enabled || rule.conditions.isEmpty()) continue
            val matches = if (rule.matchMode == NetworkMatchMode.ANY) {
                rule.conditions.any { it.matches(ctx) }
            } else {
                rule.conditions.all { it.matches(ctx) }
            }
            if (matches) return rule
        }
        return null
    }

    fun evaluate(
        rules: List<NetworkRule>,
        snapshot: NetworkSnapshot,
        activeProfileId: Long? = null,
    ): NetworkRuleAction? = evaluateRule(rules, snapshot, activeProfileId)?.action

    fun resolve(
        rules: List<NetworkRule>,
        snapshot: NetworkSnapshot,
        defaultAction: DefaultNetworkAction,
        activeProfileId: Long? = null,
    ): NetworkDecision = vpnDecision(evaluate(rules, snapshot, activeProfileId), defaultAction)

    // Mirror-level entry: a disabled feature is always a no-op.
    fun resolve(mirror: RulesMirror, snapshot: NetworkSnapshot): NetworkDecision =
        if (!mirror.enabled) {
            NetworkDecision.LEAVE_AS_IS
        } else {
            resolve(mirror.rules, snapshot, mirror.defaultAction, mirror.activeProfileId)
        }

    // Full resolution incl. the profile-switch target of the matched rule.
    fun resolveFull(mirror: RulesMirror, snapshot: NetworkSnapshot): NetworkResolution {
        if (!mirror.enabled) {
            return NetworkResolution(NetworkDecision.LEAVE_AS_IS, null, emptyMap(), null)
        }
        val matched = evaluateRule(mirror.rules, snapshot, mirror.activeProfileId)
        return NetworkResolution(
            decision = vpnDecision(matched?.action, mirror.defaultAction),
            profileId = matched?.actionProfileId,
            selectedMap = matched?.actionSelectedMap ?: emptyMap(),
            profileName = matched?.actionProfileName,
            accessControl = matched?.actionAccessControl,
            ruleId = matched?.id,
        )
    }

    // LEAVE and "no match" both fall through to the default action.
    private fun vpnDecision(
        action: NetworkRuleAction?,
        defaultAction: DefaultNetworkAction,
    ): NetworkDecision = when (action) {
        NetworkRuleAction.TURN_ON -> NetworkDecision.START
        NetworkRuleAction.TURN_OFF -> NetworkDecision.STOP
        NetworkRuleAction.LEAVE, null -> when (defaultAction) {
            DefaultNetworkAction.TURN_ON -> NetworkDecision.START
            DefaultNetworkAction.TURN_OFF -> NetworkDecision.STOP
            DefaultNetworkAction.LEAVE_AS_IS -> NetworkDecision.LEAVE_AS_IS
        }
    }
}

// A foreground-applied profile equals the echoed [active] profile id; a mismatch
// outside the guard window ([now] >= [guardUntil]) means the user switched by
// hand. Returns the profile id to pin, or null. Arms only while
// [lastEngineProfileId] is non-null (after a foreground apply), so a stale
// activeProfileId never misfires. Pure so it can be unit-tested off-device.
fun decideManualSwitch(
    active: Long?,
    lastEngineProfileId: Long?,
    guardUntil: Long,
    now: Long,
): Long? {
    if (active == null || lastEngineProfileId == null) return null
    if (active == lastEngineProfileId) return null
    if (now < guardUntil) return null
    return active
}

// A manual switch belongs to the network it was made on: a new network starts from the
// active profile, unless the engine's own apply is still awaiting Dart's echo.
fun rebaseOnNetworkChange(lastEngineProfileId: Long?, active: Long?, guardUntil: Long, now: Long): Long? =
    if (lastEngineProfileId == null || now < guardUntil) lastEngineProfileId else active

// The VPN call [decision] needs now, or null. [settling] (PENDING) may be a start
// waiting for consent, which a STOP must cancel; for a stop under way it is a no-op.
fun actuation(decision: NetworkDecision, up: Boolean, settling: Boolean): NetworkDecision? =
    when (decision) {
        NetworkDecision.START -> decision.takeIf { !up }
        NetworkDecision.STOP -> decision.takeIf { up || settling }
        NetworkDecision.LEAVE_AS_IS -> null
    }

// The tunnel state the engine wants on this network, or null when it leaves
// the tunnel alone.
fun engineDesire(decision: NetworkDecision): Boolean? = when (decision) {
    NetworkDecision.START -> true
    NetworkDecision.STOP -> false
    NetworkDecision.LEAVE_AS_IS -> null
}

// A manual flip of the tunnel against what the engine wants ([desired]) holds
// until the network changes, in either direction. A flip back to what it wants
// hands the tunnel back to the rules; a manual profile pick stays pinned. With
// no wish of the engine (leave as is) a flip overrides nothing.
fun overrideAfterManualToggle(
    current: ManualOverride?,
    running: Boolean,
    desired: Boolean?,
): ManualOverride? = when {
    desired == null -> current
    running != desired -> if (running) ManualOverride.VPN_ON else ManualOverride.VPN_OFF
    current == ManualOverride.PROFILE -> current
    else -> null
}
