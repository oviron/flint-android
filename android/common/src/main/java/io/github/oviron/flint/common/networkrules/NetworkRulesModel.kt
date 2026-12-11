package io.github.oviron.flint.common.networkrules

enum class NetworkRuleType { WIFI, CELLULAR, ETHERNET, NONE }

enum class NetworkRuleAction { TURN_ON, TURN_OFF, LEAVE }

// How a rule's conditions combine. Mirror of the Dart NetworkMatchMode.
enum class NetworkMatchMode { ALL, ANY }

enum class DefaultNetworkAction { TURN_ON, TURN_OFF, LEAVE_AS_IS }

enum class NetworkDecision { START, STOP, LEAVE_AS_IS }

data class NetworkSnapshot(val type: NetworkRuleType, val ssid: String? = null)

// Snapshot + active profile id; conditions match against this. The profile axis
// is kept out of NetworkSnapshot (it is app state, not network state). Mirror of
// the Dart NetworkMatchContext.
data class MatchContext(val snapshot: NetworkSnapshot, val activeProfileId: Long? = null)

// How a WifiNamed SSID is compared. Mirror of the Dart WifiMatch.
enum class WifiMatch { EXACT, PREFIX, CONTAINS }

sealed interface NetworkCondition {
    val specificity: Int

    fun matches(ctx: MatchContext): Boolean

    // A named Wi-Fi (2) wins over a type-level clause (1) regardless of user
    // priority. Mirror of the Dart NetworkCondition.specificity.
    data class WifiNamed(val ssid: String, val match: WifiMatch = WifiMatch.EXACT) :
        NetworkCondition {
        override val specificity = 2
        override fun matches(ctx: MatchContext): Boolean {
            if (ctx.snapshot.type != NetworkRuleType.WIFI) return false
            val candidate = ctx.snapshot.ssid?.lowercase() ?: return false
            val target = ssid.lowercase()
            return when (match) {
                WifiMatch.EXACT -> candidate == target
                WifiMatch.PREFIX -> candidate.startsWith(target)
                WifiMatch.CONTAINS -> candidate.contains(target)
            }
        }
    }

    data object AnyWifi : NetworkCondition {
        override val specificity = 1
        override fun matches(ctx: MatchContext) =
            ctx.snapshot.type == NetworkRuleType.WIFI
    }

    data object AnyCellular : NetworkCondition {
        override val specificity = 1
        override fun matches(ctx: MatchContext) =
            ctx.snapshot.type == NetworkRuleType.CELLULAR
    }

    data object AnyEthernet : NetworkCondition {
        override val specificity = 1
        override fun matches(ctx: MatchContext) =
            ctx.snapshot.type == NetworkRuleType.ETHERNET
    }

    // Optional profile gate: matches when the active profile is this one.
    data class ProfileIs(val profileId: Long) : NetworkCondition {
        override val specificity = 2
        override fun matches(ctx: MatchContext) = ctx.activeProfileId == profileId
    }

    // Inverts any condition. Broad by nature, so specificity is low (1).
    data class Not(val inner: NetworkCondition) : NetworkCondition {
        override val specificity = 1
        override fun matches(ctx: MatchContext) = !inner.matches(ctx)
    }
}

data class NetworkRule(
    val id: Int,
    val name: String?,
    val conditions: List<NetworkCondition>,
    val action: NetworkRuleAction,
    val priority: Int,
    val enabled: Boolean,
    val actionProfileId: Long? = null,
    val matchMode: NetworkMatchMode = NetworkMatchMode.ALL,
)

// What a switch without the app needs of a profile, published by Dart as one
// immutable unit: the directory of its baked config ([dir], under
// SharedFiles.NETWORK_RULES_CACHE; a new bake writes a new one, never over
// it), the profile revision it was baked from, its name and proxy picks, and
// its per-app set as AccessControlProps JSON. Only a bundle names a config,
// so a config is never paired with another revision's settings.
data class ProfileBundle(
    val dir: String,
    val accessControl: String,
    val revision: Long? = null,
    val name: String? = null,
    val selectedMap: Map<String, String> = emptyMap(),
    // A build on the scripts the profile ran before their refresh, beside it.
    val hasPrevious: Boolean = false,
)

// What the runtime should actuate: the VPN decision plus, when a rule targets a
// profile, that profile's id and, when Dart published one, its [bundle], whose
// picks, name and app set the other fields carry. [ruleId] is the matched
// rule, null when the default action applies.
data class NetworkResolution(
    val decision: NetworkDecision,
    val profileId: Long?,
    val selectedMap: Map<String, String>,
    val profileName: String?,
    val ruleId: Int? = null,
    val accessControl: String? = null,
    val bundle: ProfileBundle? = null,
    // Why the app could not build the profile, when it has no bundle for that.
    val refusal: String? = null,
)

// What the person did by hand on the current network, which the engine stops
// acting on until the network changes. Mirrors the Dart NetworkManualOverride.
enum class ManualOverride { VPN_ON, VPN_OFF, PROFILE }

data class RulesMirror(
    val enabled: Boolean,
    val defaultAction: DefaultNetworkAction,
    val rules: List<NetworkRule>,
    val activeProfileId: Long? = null,
    // By profile id; a profile without one is not switched to without the app.
    val bundles: Map<Long, ProfileBundle> = emptyMap(),
    // Why the app could not build a profile a rule names, by profile id.
    val refusals: Map<Long, ProfileRefusal> = emptyMap(),
)

// A profile the app could not build for the rules: its name and why.
data class ProfileRefusal(val reason: String, val name: String? = null)

fun NetworkRule.specificity(): Int =
    conditions.maxOfOrNull { it.specificity } ?: 0

// Most specific first, then lower user priority, then lower id. Keep in sync
// with the Dart compareNetworkRules.
val networkRuleComparator: Comparator<NetworkRule> =
    compareByDescending<NetworkRule> { it.specificity() }
        .thenBy { it.priority }
        .thenBy { it.id }
