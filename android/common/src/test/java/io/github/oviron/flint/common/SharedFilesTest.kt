package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import kotlin.io.path.createTempDirectory

// The Dart side names the same files; a rename on one side only would leave
// each reading what the other no longer writes.
class SharedFilesTest {

    // The checkout's lib/, found upwards from where Gradle runs the test.
    private val lib: File = generateSequence(File(System.getProperty("user.dir")).absoluteFile) { it.parentFile }
        .map { File(it, "lib") }
        .first { File(it.parentFile, "pubspec.yaml").isFile }

    private fun dart(path: String) = File(lib, path).readText()

    private fun constant(path: String, name: String): String {
        val match = Regex("""const $name = '([^']*)';""").find(dart(path))
        return checkNotNull(match) { "no const $name in lib/$path" }.groupValues[1]
    }

    @Test
    fun `a prune keeps the named bundles and drops the rest, loose configs of the old layout too`() {
        val home = createTempDirectory("prune").toFile()
        val cache = File(home, SharedFiles.NETWORK_RULES_CACHE)
        for (dir in listOf("7-1", "7-2", "8-1")) File(cache, "$dir/config.yaml").apply { parentFile!!.mkdirs() }.writeText("")
        File(cache, "7.yaml").writeText("mode: rule\n")

        SharedFiles.pruneNetworkRulesBundles(home, setOf("7-2", "8-1"))

        assertEquals(setOf("7-2", "8-1"), cache.list()!!.toSet())
        // A cache that is not there is nothing to prune.
        SharedFiles.pruneNetworkRulesBundles(File(home, "none"), emptySet())
        home.deleteRecursively()
    }

    @Test
    fun `the rules cache folder has the Dart name`() {
        assertEquals(SharedFiles.NETWORK_RULES_CACHE, constant("common/path.dart", "networkRulesCacheDirName"))
    }

    @Test
    fun `a bundle's files have the Dart names`() {
        val mirror = "network_rules/mirror.dart"
        assertEquals(SharedFiles.NETWORK_RULES_BUNDLE_CONFIG, constant(mirror, "networkRulesBundleConfigName"))
        assertEquals(SharedFiles.NETWORK_RULES_BUNDLE_PREVIOUS, constant(mirror, "networkRulesBundlePreviousName"))
    }

    @Test
    fun `the accepted snapshot and the tunnel's apps have the Dart names`() {
        val accepted = "common/accepted.dart"
        assertEquals(SharedFiles.ACCEPTED_SNAPSHOT, constant(accepted, "acceptedSnapshotFileName"))
        assertEquals(SharedFiles.ACCEPTED_UNKNOWN, constant(accepted, "acceptedUnknownFileName"))
        assertEquals(SharedFiles.TUNNEL_APPS, constant(accepted, "tunnelAppsFileName"))
    }

    @Test
    fun `the rules mirror has the Dart name`() {
        assertEquals(SharedFiles.NETWORK_RULES_MIRROR, constant("network_rules/mirror.dart", "networkRulesMirrorFileName"))
    }

    // The app tells the core where to log, and reads, exports and reports that file.
    @Test
    fun `the core log has the Dart name`() {
        for (path in listOf("manager/core_manager.dart", "controllers/logs_controller.dart")) {
            val logs = Regex("""join\(dir, '([^']*\.log)'\)""").findAll(dart(path)).map { it.groupValues[1] }.toList()
            assertTrue("no log path in lib/$path", logs.isNotEmpty())
            logs.forEach { assertEquals("lib/$path", SharedFiles.DEBUG_LOG, it) }
        }
    }
}
