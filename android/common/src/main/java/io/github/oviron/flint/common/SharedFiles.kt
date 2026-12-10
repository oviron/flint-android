package io.github.oviron.flint.common

import java.io.File

// Names of files the Dart side writes or reads as well. A rename on one side
// alone breaks the other without an error, so SharedFilesTest reads the Dart
// sources and fails when their names differ from these.
object SharedFiles {
    // In filesDir: the profiles network rules switch to, baked as <profileId>.yaml
    // (lib/common/path.dart).
    const val NETWORK_RULES_CACHE = "network-rules-cache"

    // In filesDir: the rules mirror Dart writes for the resident service
    // (lib/network_rules/mirror.dart).
    const val NETWORK_RULES_MIRROR = "network-rules.json"

    // In the log folder: the core's log, crash.log beside it
    // (lib/manager/core_manager.dart).
    const val DEBUG_LOG = "debug.log"

    // A profile's baked config; [suffix] names a variant, such as ".previous".
    fun networkRulesCacheFile(filesDir: File, profileId: Long, suffix: String = ""): File =
        File(filesDir, "$NETWORK_RULES_CACHE/$profileId$suffix.yaml")
}
