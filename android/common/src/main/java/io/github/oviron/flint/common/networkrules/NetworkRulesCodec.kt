package io.github.oviron.flint.common.networkrules

import com.google.gson.JsonArray
import com.google.gson.JsonObject
import com.google.gson.JsonParser

// Reads the rules mirror that Dart writes atomically to
// filesDir/network-rules.json. Tolerant by design: a malformed file or an
// unknown future condition kind must never crash the resident service, it
// degrades to "feature off / rule skipped". [onError] hears why a whole file
// was turned down, for the log.
object NetworkRulesCodec {

    fun parse(raw: String, onError: (Exception) -> Unit = {}): RulesMirror {
        return try {
            val root = JsonParser.parseString(raw).asJsonObject
            RulesMirror(
                enabled = root.optBoolean("enabled", false),
                defaultAction = parseDefaultAction(root.optString("defaultAction")),
                rules = parseRules(root.getAsJsonArray("rules")),
                activeProfileId = root.optLongOrNull("activeProfileId"),
                bundles = parseBundles(root.getAsJsonObjectOrNull("profiles")),
                refusals = parseRefusals(root.getAsJsonObjectOrNull("profiles")),
            )
        } catch (e: Exception) {
            onError(e)
            disabled
        }
    }

    val disabled = RulesMirror(
        enabled = false,
        defaultAction = DefaultNetworkAction.LEAVE_AS_IS,
        rules = emptyList(),
    )

    private fun parseRules(array: JsonArray?): List<NetworkRule> {
        if (array == null) return emptyList()
        val out = ArrayList<NetworkRule>(array.size())
        for (element in array) {
            val rule = runCatching { parseRule(element.asJsonObject) }.getOrNull()
            if (rule != null) out.add(rule)
        }
        return out
    }

    private fun parseRule(obj: JsonObject): NetworkRule = NetworkRule(
        id = obj.optInt("id", 0),
        name = if (obj.has("name") && !obj.get("name").isJsonNull) {
            obj.get("name").asString
        } else {
            null
        },
        conditions = parseConditions(obj.getAsJsonArray("conditions")),
        action = parseAction(obj.optString("actionVpn")),
        priority = obj.optInt("priority", 0),
        enabled = obj.optBoolean("enabled", true),
        actionProfileId = obj.optLongOrNull("actionProfileId"),
        matchMode = parseMatchMode(obj.optString("match")),
    )

    // A bundle without its directory or app set is unknown and left out, so
    // its profile is not switched to.
    private fun parseBundles(obj: JsonObject?): Map<Long, ProfileBundle> {
        if (obj == null) return emptyMap()
        val out = LinkedHashMap<Long, ProfileBundle>()
        for ((key, value) in obj.entrySet()) {
            val bundle = runCatching { parseBundle(value.asJsonObject) }.getOrNull() ?: continue
            key.toLongOrNull()?.let { out[it] = bundle }
        }
        return out
    }

    // The profiles the app could not build, with why: an entry with only a
    // refusal in place of a bundle.
    private fun parseRefusals(obj: JsonObject?): Map<Long, ProfileRefusal> {
        if (obj == null) return emptyMap()
        val out = LinkedHashMap<Long, ProfileRefusal>()
        for ((key, value) in obj.entrySet()) {
            val refusal = runCatching {
                val entry = value.asJsonObject
                entry.optString("refused")?.let { ProfileRefusal(it, entry.optString("name")) }
            }.getOrNull() ?: continue
            key.toLongOrNull()?.let { out[it] = refusal }
        }
        return out
    }

    private fun parseBundle(obj: JsonObject): ProfileBundle? {
        val dir = obj.optString("bundle")?.takeIf(::isBundleName) ?: return null
        val accessControl = obj.getAsJsonObjectOrNull("accessControl")?.toString() ?: return null
        return ProfileBundle(
            dir = dir,
            accessControl = accessControl,
            revision = obj.optLongOrNull("revision"),
            name = obj.optString("name"),
            selectedMap = parseStringMap(obj.getAsJsonObjectOrNull("selectedMap")),
            hasPrevious = obj.optBoolean("previous", false),
        )
    }

    // One directory inside the cache, never a path out of it.
    private fun isBundleName(name: String) = name.isNotEmpty() && name.all { it.isLetterOrDigit() || it == '-' }

    private fun parseMatchMode(value: String?): NetworkMatchMode =
        if (value == "any") NetworkMatchMode.ANY else NetworkMatchMode.ALL

    private fun parseConditions(array: JsonArray?): List<NetworkCondition> {
        if (array == null) return emptyList()
        val out = ArrayList<NetworkCondition>(array.size())
        for (element in array) {
            val condition = runCatching { parseCondition(element.asJsonObject) }.getOrNull()
            if (condition != null) out.add(condition)
        }
        return out
    }

    private fun parseCondition(obj: JsonObject): NetworkCondition? =
        when (obj.optString("kind")) {
            "wifi_named" -> NetworkCondition.WifiNamed(
                obj.get("ssid").asString,
                parseWifiMatch(obj.optString("match")),
            )
            "any_wifi" -> NetworkCondition.AnyWifi
            "any_cellular" -> NetworkCondition.AnyCellular
            "any_ethernet" -> NetworkCondition.AnyEthernet
            "profile_is" -> NetworkCondition.ProfileIs(obj.get("profileId").asLong)
            "not" -> obj.getAsJsonObjectOrNull("condition")
                ?.let { parseCondition(it) }
                ?.let { NetworkCondition.Not(it) }
            else -> null
        }

    private fun parseWifiMatch(value: String?): WifiMatch = when (value) {
        "prefix" -> WifiMatch.PREFIX
        "contains" -> WifiMatch.CONTAINS
        else -> WifiMatch.EXACT
    }

    private fun parseAction(value: String?): NetworkRuleAction = when (value) {
        "turnOff" -> NetworkRuleAction.TURN_OFF
        "leave" -> NetworkRuleAction.LEAVE
        else -> NetworkRuleAction.TURN_ON
    }

    private fun parseStringMap(obj: JsonObject?): Map<String, String> {
        if (obj == null) return emptyMap()
        val out = LinkedHashMap<String, String>()
        for ((key, value) in obj.entrySet()) {
            if (!value.isJsonNull) out[key] = value.asString
        }
        return out
    }

    private fun parseDefaultAction(value: String?): DefaultNetworkAction = when (value) {
        "turnOn" -> DefaultNetworkAction.TURN_ON
        "turnOff" -> DefaultNetworkAction.TURN_OFF
        else -> DefaultNetworkAction.LEAVE_AS_IS
    }

    private fun JsonObject.optString(key: String): String? =
        if (has(key) && !get(key).isJsonNull) get(key).asString else null

    private fun JsonObject.optBoolean(key: String, fallback: Boolean): Boolean =
        if (has(key) && !get(key).isJsonNull) get(key).asBoolean else fallback

    private fun JsonObject.optInt(key: String, fallback: Int): Int =
        if (has(key) && !get(key).isJsonNull) get(key).asInt else fallback

    private fun JsonObject.optLongOrNull(key: String): Long? =
        if (has(key) && !get(key).isJsonNull) get(key).asLong else null

    private fun JsonObject.getAsJsonObjectOrNull(key: String): JsonObject? =
        if (has(key) && get(key).isJsonObject) getAsJsonObject(key) else null
}
