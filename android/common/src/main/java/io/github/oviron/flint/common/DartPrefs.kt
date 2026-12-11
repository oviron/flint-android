package io.github.oviron.flint.common

// The shared preferences Dart writes and this side reads. Dart owns them.
// Readers take SharedPreferences.getAll() as is, so DartPrefsTest can hand
// them what test/fixtures/dart_prefs.json says Dart stores, laid out as the
// Android plugin keeps it; test/common/dart_prefs_test.dart checks the same
// fixture against Dart's Preferences.
object DartPrefs {
    // Where shared_preferences keeps them on Android, each key under its prefix.
    const val FILE = "FlutterSharedPreferences"
    const val PREFIX = "flutter."

    private const val SHARED_STATE = "sharedState"
    private const val CONFIG = "config"
    private const val VERSION = "version"
    private const val HAPP_HWID = "happHwid"
    private const val INBOUND_AUTH = "inboundAuth"
    private const val GROUPS_SNAPSHOT_PREFIX = "groupsSnapshot."

    // The app's settings a start without the app runs (Ext.kt sharedState).
    fun sharedState(all: Map<String, *>): String? = all[PREFIX + SHARED_STATE] as? String

    // The app's config, and the version of its layout (TransferArchive).
    fun config(all: Map<String, *>): String? = all[PREFIX + CONFIG] as? String

    fun version(all: Map<String, *>): Long = (all[PREFIX + VERSION] as? Number)?.toLong() ?: 0L

    // Device values handed to the other local build with the data
    // (TransferArchive; Dart takes them back in Preferences.importTransferred).
    fun transferred(all: Map<String, *>): Map<String, String> = buildMap {
        for ((key, value) in all) {
            val name = key.removePrefix(PREFIX)
            val handedOver = name == HAPP_HWID || name == INBOUND_AUTH || name.startsWith(GROUPS_SNAPSHOT_PREFIX)
            if (key.startsWith(PREFIX) && handedOver && value is String) put(name, value)
        }
    }
}
