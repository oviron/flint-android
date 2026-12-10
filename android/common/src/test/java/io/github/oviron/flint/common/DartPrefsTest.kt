package io.github.oviron.flint.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

// Dart owns the shared preferences this side reads (the settings a start
// without the app runs, the export to the other build); a key renamed on one
// side only would leave this side reading defaults without an error.
class DartPrefsTest {

    // The checkout's lib/, found upwards from where Gradle runs the test.
    private val lib: File = generateSequence(File(System.getProperty("user.dir")).absoluteFile) { it.parentFile }
        .map { File(it, "lib") }
        .first { File(it.parentFile, "pubspec.yaml").isFile }

    private fun constant(path: String, name: String): String {
        val match = Regex("""const $name = '([^']*)';""").find(File(lib, path).readText())
        return checkNotNull(match) { "no const $name in lib/$path" }.groupValues[1]
    }

    @Test
    fun `the keys have the Dart names`() {
        val preferences = "common/preferences.dart"
        assertEquals(DartPrefs.SHARED_STATE, constant(preferences, "sharedStateKey"))
        assertEquals(DartPrefs.VERSION, constant(preferences, "versionKey"))
        assertEquals(DartPrefs.INBOUND_AUTH, constant(preferences, "inboundAuthKey"))
        assertEquals(DartPrefs.HAPP_HWID, constant(preferences, "happHwidKey"))
        assertEquals(DartPrefs.GROUPS_SNAPSHOT_PREFIX, constant(preferences, "groupsSnapshotKeyPrefix"))
        assertEquals(DartPrefs.CONFIG, constant("common/constant.dart", "configKey"))
    }

    // The keys Dart takes back from the other build (Preferences.importTransferred).
    @Test
    fun `the transferred keys are the ones Dart imports`() {
        val imports = File(lib, "common/preferences.dart").readText()
            .substringAfter("Future<void> importTransferred(")
            .substringBefore("\n  }\n")
        for (name in listOf("happHwidKey", "inboundAuthKey", "groupsSnapshotKeyPrefix")) {
            assertTrue("importTransferred does not take $name", name in imports)
        }
        assertEquals(setOf(DartPrefs.HAPP_HWID, DartPrefs.INBOUND_AUTH), DartPrefs.TRANSFERRED)
    }

    @Test
    fun `a key is stored under the plugin's prefix`() {
        assertEquals("flutter.sharedState", DartPrefs.key(DartPrefs.SHARED_STATE))
    }
}
