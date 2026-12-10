package io.github.oviron.flint.common

// The shared preferences Dart writes and this side reads. Dart owns them;
// DartPrefsTest reads the Dart sources (lib/common/preferences.dart,
// lib/common/constant.dart) and fails when a name differs from these.
object DartPrefs {
    // Where shared_preferences keeps them on Android, each key under its prefix.
    const val FILE = "FlutterSharedPreferences"
    const val PREFIX = "flutter."

    // The app's settings a start without the app reads (Ext.kt sharedState).
    const val SHARED_STATE = "sharedState"

    // The app's config, and the version of its layout (TransferArchive).
    const val CONFIG = "config"
    const val VERSION = "version"

    // Device values handed to the other local build with the data (TransferArchive).
    const val HAPP_HWID = "happHwid"
    const val INBOUND_AUTH = "inboundAuth"
    const val GROUPS_SNAPSHOT_PREFIX = "groupsSnapshot."

    val TRANSFERRED = setOf(HAPP_HWID, INBOUND_AUTH)

    fun key(name: String) = PREFIX + name
}
