package io.github.oviron.flint.common

import com.google.gson.JsonObject
import com.google.gson.JsonParser
import org.junit.Assert.assertEquals
import org.junit.Test
import java.io.File

// Dart owns the shared preferences this side reads (the settings a start
// without the app runs, the export to the other build). The fixture holds
// what Dart's Preferences stores, checked on the Dart side by
// test/common/dart_prefs_test.dart; here it is laid out as shared_preferences
// keeps it on Android and read back through DartPrefs.
class DartPrefsTest {
    private val stored: JsonObject = generateSequence(File(System.getProperty("user.dir")).absoluteFile) { it.parentFile }
        .map { File(it, "test/fixtures/dart_prefs.json") }
        .first { it.isFile }
        .let { JsonParser.parseString(it.readText()).asJsonObject.getAsJsonObject("stored") }

    // As SharedPreferences.getAll() hands them over: each key under the
    // plugin's prefix, ints stored as Long.
    private val android: Map<String, Any> = stored.entrySet().associate { (key, value) ->
        val primitive = value.asJsonPrimitive
        DartPrefs.PREFIX + key to if (primitive.isNumber) primitive.asLong else primitive.asString
    }

    private fun text(key: String) = stored[key].asString

    @Test
    fun `a start without the app reads the shared state Dart saved`() {
        assertEquals(text("sharedState"), DartPrefs.sharedState(android))
    }

    @Test
    fun `the export takes the config and its version`() {
        assertEquals(text("config"), DartPrefs.config(android))
        assertEquals(4L, DartPrefs.version(android))
    }

    @Test
    fun `the export hands over the device values and nothing else`() {
        assertEquals(
            mapOf(
                "happHwid" to text("happHwid"),
                "inboundAuth" to text("inboundAuth"),
                "groupsSnapshot.7" to text("groupsSnapshot.7"),
            ),
            DartPrefs.transferred(android),
        )
    }

    @Test
    fun `nothing stored reads as nothing`() {
        assertEquals(null, DartPrefs.sharedState(emptyMap<String, Any>()))
        assertEquals(null, DartPrefs.config(emptyMap<String, Any>()))
        assertEquals(0L, DartPrefs.version(emptyMap<String, Any>()))
        assertEquals(emptyMap<String, String>(), DartPrefs.transferred(emptyMap<String, Any>()))
    }
}
