package io.github.oviron.flint.common

import java.io.File

// Names of files the Dart side writes or reads as well. A rename on one side
// alone breaks the other without an error, so SharedFilesTest reads the Dart
// sources and fails when their names differ from these.
object SharedFiles {
    // In filesDir: the bundles of the profiles network rules switch to, a
    // directory each that the mirror names (lib/common/path.dart).
    const val NETWORK_RULES_CACHE = "network-rules-cache"

    // In a bundle: the baked config, and the build on the scripts the profile
    // ran before their refresh (lib/network_rules/mirror.dart).
    const val NETWORK_RULES_BUNDLE_CONFIG = "config.yaml"
    const val NETWORK_RULES_BUNDLE_PREVIOUS = "previous.yaml"

    // In filesDir: the rules mirror Dart writes for the resident service, and
    // the manifest of the bundles (lib/network_rules/mirror.dart).
    const val NETWORK_RULES_MIRROR = "network-rules.json"

    // In the log folder: the core's log, crash.log beside it
    // (lib/manager/core_manager.dart).
    const val DEBUG_LOG = "debug.log"

    // A bundle's baked config, or with [previous] its build on the old scripts.
    fun networkRulesBundleFile(filesDir: File, bundle: String, previous: Boolean = false): File = File(
        filesDir,
        "$NETWORK_RULES_CACHE/$bundle/" + if (previous) NETWORK_RULES_BUNDLE_PREVIOUS else NETWORK_RULES_BUNDLE_CONFIG,
    )
}
