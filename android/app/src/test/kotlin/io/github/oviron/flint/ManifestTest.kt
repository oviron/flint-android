package io.github.oviron.flint

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.w3c.dom.Element
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

// What the app's manifest lets other apps do. Gradle runs the test in the module folder.
class ManifestTest {
    private val android = "http://schemas.android.com/apk/res/android"

    private val manifest: Element = DocumentBuilderFactory.newInstance()
        .apply { isNamespaceAware = true }
        .newDocumentBuilder()
        .parse(File("src/main/AndroidManifest.xml"))
        .documentElement

    private fun elements(tag: String): List<Element> {
        val nodes = manifest.getElementsByTagName(tag)
        return (0 until nodes.length).map { nodes.item(it) as Element }
    }

    private fun activity(name: String): Element =
        elements("activity").single { it.getAttributeNS(android, "name") == name }

    // The tile, the widget, the notification and the launcher shortcut start it as
    // the app (PendingIntent, LauncherApps.startShortcut), so no other app has to.
    // Exported, any installed app could turn the VPN on or off without a word.
    @Test
    fun `the start and stop activity is not open to other apps`() {
        val temp = activity(".TempActivity")
        assertEquals("false", temp.getAttributeNS(android, "exported"))
        assertTrue("an intent filter invites callers", temp.getElementsByTagName("intent-filter").length == 0)
    }

    // Nothing here requests or changes networks (requestNetwork and the like);
    // a permission the app does not use is one more thing to explain.
    @Test
    fun `no permission to change networks`() {
        val permissions = elements("uses-permission").map { it.getAttributeNS(android, "name") }
        assertTrue(permissions.isNotEmpty())
        assertTrue("android.permission.CHANGE_NETWORK_STATE" !in permissions)
    }
}
