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

    private fun xml(path: String): Element = DocumentBuilderFactory.newInstance()
        .newDocumentBuilder()
        .parse(File("src/main/res/$path"))
        .documentElement

    private val application: Element get() = elements("application").single()

    private fun resource(attribute: String): String {
        val value = application.getAttributeNS(android, attribute)
        assertTrue("no $attribute", value.startsWith("@xml/"))
        return "xml/${value.removePrefix("@xml/")}.xml"
    }

    // The domains of the app's data: its files (profiles with server keys, the
    // database), shared preferences, the rest of its folder, external storage.
    private val domains = setOf("root", "file", "database", "sharedpref", "external")

    private fun excluded(section: Element): Set<String> {
        val includes = section.getElementsByTagName("include")
        assertEquals("an include brings data back in", 0, includes.length)
        val excludes = section.getElementsByTagName("exclude")
        return (0 until excludes.length).map { excludes.item(it) as Element }
            .filter { it.getAttribute("path") == "." }
            .map { it.getAttribute("domain") }
            .toSet()
    }

    // Profiles hold server credentials; Flint has its own encrypted backup.
    // Nothing of the app's data goes to a cloud backup or to a new phone.
    @Test
    fun `no app data leaves the phone through Android backup`() {
        assertEquals("false", application.getAttributeNS(android, "allowBackup"))

        // Android 12+: the cloud and a device-to-device transfer, which
        // allowBackup="false" alone no longer stops.
        val rules = xml(resource("dataExtractionRules"))
        for (section in listOf("cloud-backup", "device-transfer")) {
            val nodes = rules.getElementsByTagName(section)
            assertEquals(section, 1, nodes.length)
            assertEquals(section, domains, excluded(nodes.item(0) as Element))
        }

        // Android 10 and 11.
        assertEquals(domains, excluded(xml(resource("fullBackupContent"))))
    }

    // A leftover file_paths.xml would expose the whole files folder the day
    // something wires it to a FileProvider; an XML resource nothing names goes.
    @Test
    fun `every XML resource is used`() {
        val sources = File("src/main").walkTopDown()
            .filter { it.isFile && (it.extension == "kt" || it.extension == "xml") }
            .map { it.readText() }
            .joinToString("\n")
        val unused = File("src/main/res/xml").listFiles()!!.map { it.nameWithoutExtension }
            .filterNot { "@xml/$it" in sources || "R.xml.$it" in sources }
        assertEquals(emptyList<String>(), unused)
    }

    private fun parse(path: String): Element = DocumentBuilderFactory.newInstance()
        .apply { isNamespaceAware = true }
        .newDocumentBuilder()
        .parse(File(path))
        .documentElement

    private fun components(root: Element): List<Element> =
        listOf("activity", "activity-alias", "service", "receiver", "provider").flatMap { tag ->
            val nodes = root.getElementsByTagName(tag)
            (0 until nodes.length).map { nodes.item(it) as Element }
        }

    // Every component another app can reach, and what it must hold to reach it.
    // A new exported component fails here until it is added with its reason.
    private val exported = mapOf(
        // The launcher and links (install-config) open the app's screen.
        ".MainActivity" to "",
        ".LauncherDefault" to "",
        ".LauncherPirate" to "",
        // Only a sibling build signed with Flint's key is answered (Siblings.isTrusted).
        ".transfer.ExportActivity" to "",
        ".TileService" to "android.permission.BIND_QUICK_SETTINGS_TILE",
        // Flint's own broadcasts: a signature permission (common's manifest).
        ".BroadcastReceiver" to "\${applicationId}.permission.RECEIVE_BROADCASTS",
        // Only the system's documents UI may query it.
        ".FilesProvider" to "android.permission.MANAGE_DOCUMENTS",
    )

    @Test
    fun `what other apps can reach is what is meant`() {
        val reachable = listOf("src/main/AndroidManifest.xml", "../service/src/main/AndroidManifest.xml")
            .flatMap { components(parse(it)) }
            .filter { it.getAttributeNS(android, "exported") == "true" }
            .associate { it.getAttributeNS(android, "name") to it.getAttributeNS(android, "permission") }
        assertEquals(exported, reachable)
    }

    @Test
    fun `the broadcast permission is Flint's alone`() {
        val common = parse("../common/src/main/AndroidManifest.xml")
        val permission = common.getElementsByTagName("permission").item(0) as Element
        assertEquals("\${applicationId}.permission.RECEIVE_BROADCASTS", permission.getAttributeNS(android, "name"))
        assertEquals("signature", permission.getAttributeNS(android, "protectionLevel"))
    }

    private fun actions(receiver: String): Set<String> {
        val element = elements("receiver").single { it.getAttributeNS(android, "name") == receiver }
        val nodes = element.getElementsByTagName("action")
        return (0 until nodes.length).map { (nodes.item(it) as Element).getAttributeNS(android, "name") }.toSet()
    }

    // The receivers that act after a boot or an update hear the actions their
    // code checks for (BOOT_ACTIONS), and only those.
    @Test
    fun `boot receivers hear the boot actions`() {
        assertEquals(BOOT_ACTIONS, actions(".AutoStartReceiver"))
        assertEquals(BOOT_ACTIONS, actions(".networkrules.NetworkRulesBootReceiver"))
        assertEquals(setOf("android.intent.action.MY_PACKAGE_REPLACED"), actions(".PackageReplacedReceiver"))
    }
}
