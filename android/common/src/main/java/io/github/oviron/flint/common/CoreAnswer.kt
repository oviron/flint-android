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

// What a refusal says, as Dart reads a core call's reply: the reply's data,
// or the reply itself when it is not an action's.
fun refusalMessage(reply: String): String =
    runCatching { JsonParser.parseString(reply).asJsonObject.get("data")?.asString }.getOrNull() ?: reply
