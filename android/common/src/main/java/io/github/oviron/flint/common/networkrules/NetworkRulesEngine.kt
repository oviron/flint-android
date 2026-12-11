package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.RunCause

// The rule engine: the app has none of its own and asks this one for a
// preview (NetworkRulesPreview). Pure logic, no Android calls; the manual
// override is layered on by the runtime.
object NetworkRulesEngine {

    // The rules in the order they are checked (networkRuleComparator).
    private fun order(rules: List<NetworkRule>): List<NetworkRule> = rules.sortedWith(networkRuleComparator)

    // Empty conditions => no match. Most-specific rule wins (see
    // networkRuleComparator), not creation order.
    fun evaluateRule(
        rules: List<NetworkRule>,
        snapshot: NetworkSnapshot,
        activeProfileId: Long? = null,
    ): NetworkRule? = firstMatch(order(rules), snapshot, activeProfileId)

    private fun firstMatch(
        ordered: List<NetworkRule>,
        snapshot: NetworkSnapshot,
        activeProfileId: Long?,
    ): NetworkRule? {
        val ctx = MatchContext(snapshot, activeProfileId)
        for (rule in ordered) {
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
    fun resolveFull(mirror: RulesMirror, snapshot: NetworkSnapshot): NetworkResolution =
        resolveOrdered(mirror, order(mirror.rules), snapshot)

    // [resolveFull], with every rule of the mirror in the order it checked them,
    // the rules off too (NetworkRulesPreview hands the order to the app).
    fun resolveWithOrder(mirror: RulesMirror, snapshot: NetworkSnapshot): Pair<NetworkResolution, List<NetworkRule>> {
        val ordered = order(mirror.rules)
        return resolveOrdered(mirror, ordered, snapshot) to ordered
    }

    private fun resolveOrdered(
        mirror: RulesMirror,
        ordered: List<NetworkRule>,
        snapshot: NetworkSnapshot,
    ): NetworkResolution {
        if (!mirror.enabled) {
            return NetworkResolution(NetworkDecision.LEAVE_AS_IS, null, emptyMap(), null)
        }
        val matched = firstMatch(ordered, snapshot, mirror.activeProfileId)
        val profileId = matched?.actionProfileId
        // The profile's settings come from its bundle alone, with its config.
        val bundle = profileId?.let { mirror.bundles[it] }
        val refused = if (bundle == null) profileId?.let { mirror.refusals[it] } else null
        return NetworkResolution(
            decision = vpnDecision(matched?.action, mirror.defaultAction),
            profileId = profileId,
            selectedMap = bundle?.selectedMap ?: emptyMap(),
            profileName = bundle?.name ?: refused?.name,
            accessControl = bundle?.accessControl,
            ruleId = matched?.id,
            bundle = bundle,
            refusal = refused?.reason,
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

// The profile the engine last handed to Dart ([id]), the active profile when it
// did ([from]), and whether Dart has echoed [id] back as the active profile in
// the rules mirror yet. Until it has, the mirror still shows [from]. [request]
// numbers the hand-over, for Dart to say where it ended.
data class EngineProfile(val id: Long, val from: Long?, val echoed: Boolean = false, val request: Long? = null)

// The engine hands [target] to Dart while the mirror shows [active].
fun engineProfileApplied(target: Long, active: Long?, request: Long? = null): EngineProfile =
    EngineProfile(target, active, echoed = active == target, request = request)

// The mirror shows [active]: the engine's pick is echoed once it shows it.
fun EngineProfile?.seen(active: Long?): EngineProfile? =
    if (this != null && !echoed && active == id) copy(echoed = true) else this

// Dart says hand-over [request] ended with [active] running: the core refused the
// engine's pick and Dart put back the one before, say. That is the engine's
// outcome, not a pick by hand.
fun EngineProfile?.settled(request: Long, active: Long?): EngineProfile? =
    if (this != null && this.request == request && active != null) {
        EngineProfile(active, active, echoed = true, request = request)
    } else {
        this
    }

// Dart dropped the switch it got as [request] in its turn (its decision
// overridden or superseded), with [active] the profile that runs: that one is
// expected now, so it is not taken for a pick by hand, and detection stays
// armed against it (a later pick of another is the person's). Not known which
// runs, none is expected.
fun EngineProfile?.dropped(request: Long, active: Long?): EngineProfile? = when {
    this?.request != request -> this
    active == null -> null
    else -> EngineProfile(active, active, echoed = true, request = request)
}

// A profile the person picked by hand: the [active] one, when it is not what the
// engine handed to Dart ([engine]) nor, before Dart echoed that, the one the mirror
// showed then. Returns the profile id to pin, or null. Arms only after a
// foreground apply ([engine] non-null), so a stale activeProfileId never misfires.
fun decideManualSwitch(active: Long?, engine: EngineProfile?): Long? = when {
    active == null || engine == null || active == engine.id -> null
    !engine.echoed && active == engine.from -> null
    else -> active
}

// A profile the person picked after a decision made with [decidedWith] active:
// the mirror shows another one ([active]) that the engine did not hand over
// ([engine]). Unlike decideManualSwitch it needs no apply of the engine's to
// arm it: a replay of the decision would switch the pick back.
fun pickedSince(decidedWith: Long?, active: Long?, engine: EngineProfile?): Boolean =
    active != null && active != decidedWith && active != engine?.id

// A manual switch belongs to the network it was made on: a new network starts from the
// active profile, unless the engine's own apply is still awaiting Dart's echo.
fun rebaseOnNetworkChange(engine: EngineProfile?, active: Long?): EngineProfile? = when {
    engine == null || !engine.echoed -> engine
    active == null -> null
    else -> EngineProfile(active, active, echoed = true)
}

// Only the person's own start or stop, in the app or from the tile, is a toggle
// by hand (overrideAfterManualToggle). What the engine brought about, however
// long it took, and what Android or Flint did (a crash, its recovery, a boot, a
// sync with :remote) override nothing: after a crash the rule still acts.
fun overrideAfterTransition(
    current: ManualOverride?,
    running: Boolean,
    desired: Boolean?,
    cause: RunCause,
): ManualOverride? = when (cause) {
    RunCause.User, RunCause.Tile -> overrideAfterManualToggle(current, running, desired)
    // Disconnect in Android's dialog, or another VPN app: off by hand until the
    // network changes, whatever the rule wants, an earlier VPN_ON included, so
    // no later start of Flint's own (auto-start at launch) brings it back.
    RunCause.Revoke -> if (running) current else ManualOverride.VPN_OFF
    is RunCause.Engine, RunCause.System, RunCause.FoundGone -> current
}

// The VPN call [decision] needs now, or null. A STOP is carried out whatever the
// tunnel looks like: off, a start may still be on its way (waiting for consent
// or the notification permission, queued in the app behind its launch), and the
// stop cancels it; with nothing to end it ends nothing.
fun actuation(decision: NetworkDecision, up: Boolean): NetworkDecision? =
    when (decision) {
        NetworkDecision.START -> decision.takeIf { !up }
        NetworkDecision.STOP -> decision
        NetworkDecision.LEAVE_AS_IS -> null
    }

// What [resolution] does to the tunnel ([actuation]), but that a start for a
// profile the app published no bundle for does not run: it would bring the
// tunnel up on the profile that ran before.
fun actuationOf(resolution: NetworkResolution, up: Boolean): NetworkDecision? {
    val act = actuation(resolution.decision, up)
    return if (act == NetworkDecision.START && resolution.startHeld()) null else act
}

// A start the rules want for a profile the app published no bundle for: held
// back ([actuationOf]), and told as held, so the app does not bring the VPN up
// for it with a start an older decision handed over.
fun NetworkResolution.startHeld(): Boolean =
    decision == NetworkDecision.START && profileId != null && bundle == null

// Whether the start [act] calls for goes to the app with the profile switch
// handed to it, to run once the switch ends: a start of its own could bring
// the tunnel up on the profile loaded before.
fun startGoesWithSwitch(switchHandedToApp: Boolean, act: NetworkDecision?): Boolean =
    switchHandedToApp && act == NetworkDecision.START

// Whether the engine runs the start [resolution] wants itself, with the tunnel
// [running] or not: not one held back for a profile the app could not build,
// nor one that goes with the profile switch handed to the app ([switchToApp]).
fun engineStartsItself(resolution: NetworkResolution, running: Boolean, switchToApp: Boolean): Boolean {
    val target = resolution.profileId?.takeIf { running || resolution.decision == NetworkDecision.START }
    val withSwitch = startGoesWithSwitch(target != null && switchToApp, actuationOf(resolution, running))
    return !resolution.startHeld() && !withSwitch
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
