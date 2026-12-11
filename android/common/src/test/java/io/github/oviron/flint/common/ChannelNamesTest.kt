package io.github.oviron.flint.common

import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

// The notification channels show by name in the system's settings: each has a
// name in every language the app speaks, not a code like SERVICE_CHANNEL.
class ChannelNamesTest {
    private val locales = listOf("values", "values-ru", "values-ja", "values-zh-rCN")

    private fun names(module: String, locale: String): Map<String, String> {
        val file = File("../$module/src/main/res/$locale/strings.xml")
        if (!file.isFile) return emptyMap()
        val nodes = DocumentBuilderFactory.newInstance().newDocumentBuilder().parse(file).getElementsByTagName("string")
        return (0 until nodes.length).associate { i ->
            val node = nodes.item(i)
            node.attributes.getNamedItem("name").nodeValue to node.textContent
        }
    }

    @Test
    fun `every channel has a name in every language`() {
        for ((module, channel) in listOf("common" to "tunnel_channel", "app" to "network_rules_channel")) {
            for (locale in locales) {
                val name = names(module, locale)[channel]
                assertTrue("$module $locale $channel", !name.isNullOrBlank() && name != "SERVICE_CHANNEL")
            }
        }
    }
}
