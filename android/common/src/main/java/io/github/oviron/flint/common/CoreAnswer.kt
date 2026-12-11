package io.github.oviron.flint.common

import com.google.gson.JsonParser

// The core's answer to setupConfig: code 0 with empty data is a yes.
fun setupConfigTook(reply: String): Boolean =
    runCatching { JsonParser.parseString(reply).asJsonObject }.getOrNull()
        ?.takeIf { it.get("code")?.asInt == 0 }?.get("data")?.asString == ""

// The core's answer to setupConfig read as CoreAsk.refusal: the reply itself
// says why not.
fun setupConfigRefusal(reply: String): String? = reply.takeUnless { setupConfigTook(it) }

// The core's answer to quickSetup: empty is a yes, anything else says why not.
fun quickSetupRefusal(reply: String): String? = reply.takeIf { it.isNotEmpty() }

// The params of an apply ([json], an object) numbered [generation]: the core
// refuses it at or below the generation it runs, or below a fence.
fun withGeneration(json: String, generation: Long): String = runCatching {
    JsonParser.parseString(json.ifEmpty { "{}" }).asJsonObject.apply { addProperty("generation", generation) }.toString()
}.getOrElse { throw IllegalArgumentException("apply params are not an object", it) }

// The generation the core runs, from its answer to fenceConfig: {"applied": N}
// as the action's data, an object or its JSON text; null for any other reply.
fun fencedApplied(reply: String): Long? = runCatching {
    val envelope = JsonParser.parseString(reply).asJsonObject
    if (envelope.get("code")?.asInt != 0) return@runCatching null
    val data = envelope.get("data")
    val answer = if (data.isJsonObject) data.asJsonObject else JsonParser.parseString(data.asString).asJsonObject
    answer.get("applied")?.asLong
}.getOrNull()

// The generation the core runs, or is fenced at, when [reply] refuses an apply
// as stale: libmihomo's "stale generation N ≤ M" or "N < M (fenced)", as an
// action's data or quickSetup's text. The core read nothing and changed
// nothing for it. Null for any other reply.
fun staleBound(reply: String): Long? =
    staleGeneration.find(refusalMessage(reply))?.groupValues?.get(1)?.toLongOrNull()

private val staleGeneration = Regex("""^stale generation \d+ [≤<] (\d+)""")

// What a refusal says, as Dart reads a core call's reply: the reply's data,
// or the reply itself when it is not an action's.
fun refusalMessage(reply: String): String =
    runCatching { JsonParser.parseString(reply).asJsonObject.get("data")?.asString }.getOrNull() ?: reply
