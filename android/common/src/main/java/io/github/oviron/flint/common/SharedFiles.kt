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

    // In filesDir: the snapshot accepted with config.yaml, and the mark that
    // the core may run something else (PendingConfig; lib/common/accepted.dart).
    const val ACCEPTED_SNAPSHOT = "accepted.json"
    const val ACCEPTED_UNKNOWN = "accepted.unknown"

    // In filesDir: the apps the running tunnel was established with, which
    // this side writes at each establish (lib/common/accepted.dart).
    const val TUNNEL_APPS = "tunnel-apps.json"

    // In the log folder: the core's log, crash.log beside it
    // (lib/manager/core_manager.dart).
    const val DEBUG_LOG = "debug.log"

    // A bundle's baked config, or with [previous] its build on the old scripts.
    fun networkRulesBundleFile(filesDir: File, bundle: String, previous: Boolean = false): File = File(
        filesDir,
        "$NETWORK_RULES_CACHE/$bundle/" + if (previous) NETWORK_RULES_BUNDLE_PREVIOUS else NETWORK_RULES_BUNDLE_CONFIG,
    )

    // Deletes from the bundle cache every entry that is not a bundle directory
    // in [keep]: the bundles of the mirror just written and of the one it
    // replaced. Loose files are configs of the layout before bundles. Run
    // within a turn of ConfigCoordinator, so no switch reads a bundle it
    // deletes.
    fun pruneNetworkRulesBundles(filesDir: File, keep: Set<String>) {
        File(filesDir, NETWORK_RULES_CACHE).listFiles()?.forEach { entry ->
            // Best effort: the next publish tries again.
            if (!entry.isDirectory || entry.name !in keep) entry.deleteRecursively()
        }
    }
}
