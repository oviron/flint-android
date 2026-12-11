package io.github.oviron.flint.common.networkrules

// What the rules decide on a network before the service has reported, for
// the app to show: the mirror Dart would write and the network it knows go
// through the same codec and engine the service runs, so the app keeps no
// engine of its own to disagree with this one.
object NetworkRulesPreview {

    // [type] is a NetworkRuleType name; anything else is no network. A mirror
    // that does not parse turns the rules off, as it does for the service.
    // "order" is every rule in the order the engine checks them, each with its
    // tier (specificity): the app lists and numbers them in it, and only rules
    // of one tier trade places, by their priority.
    fun answer(mirror: String, type: String?, ssid: String?): Map<String, Any?> {
        val snapshot = NetworkSnapshot(
            NetworkRuleType.entries.firstOrNull { it.name == type } ?: NetworkRuleType.NONE,
            ssid,
        )
        val rules = NetworkRulesCodec.parse(mirror)
        val resolution = NetworkRulesEngine.resolveFull(rules, snapshot)
        return mapOf(
            "decision" to resolution.decision.name,
            "ruleId" to resolution.ruleId,
            "order" to rules.rules.sortedWith(networkRuleComparator).map {
                mapOf("id" to it.id, "tier" to it.specificity())
            },
        )
    }
}
