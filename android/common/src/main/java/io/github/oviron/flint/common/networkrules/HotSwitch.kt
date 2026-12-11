package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.ConfigCoordinator
import io.github.oviron.flint.common.ConfigOutcome
import io.github.oviron.flint.common.CoreAsk
import io.github.oviron.flint.common.CoreConfigApplier
import java.io.File
import java.io.IOException

// Switches the running core to another profile within one turn of the
// coordinator: each candidate (the profile as baked, then built with the
// scripts it ran before a refresh) goes in place of config.yaml only while the
// core decides, and the first one it takes stays with [snapshot]. A candidate
// it refuses, or never got, gives way to the next; no answer ends the switch
// with what runs unknown, and nothing more is asked: only a later config the
// core takes makes it known again.
class HotSwitch(
    private val applier: CoreConfigApplier,
    private val turn: ConfigCoordinator.ConfigTurn,
    private val setupConfig: (id: String, picks: Map<String, String>, generation: Long) -> CoreAsk,
    private val log: (String) -> Unit,
) {
    suspend fun switch(
        profileId: Long,
        candidates: List<File>,
        picks: Map<String, String>,
        snapshot: String,
    ): HotSwitchResult<File> {
        for (candidate in candidates) {
            val outcome = try {
                turn.tryCandidate(snapshot, { candidate.copyTo(it, overwrite = true) }) { generation ->
                    // A switch is quick to try the port: one probe.
                    applier.apply(setupConfig("nr-$profileId-$generation", picks, generation), applier.claim(tries = 1), this)
                }
            } catch (e: IOException) {
                log("network-rules: config swap failed for $profileId: $e")
                continue
            }
            when (outcome) {
                is ConfigOutcome.Accepted -> return HotSwitchResult(candidate)
                is ConfigOutcome.Unknown, is ConfigOutcome.Unresolved -> return HotSwitchResult(null, unanswered = true)
                else -> Unit
            }
        }
        return HotSwitchResult(null)
    }
}
