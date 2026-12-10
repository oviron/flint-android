package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.CoreAnswer
import io.github.oviron.flint.common.CoreAsk
import io.github.oviron.flint.common.CoreConfigApplier
import io.github.oviron.flint.common.PendingConfig
import java.io.File

// What a hot switch needs of the app.
interface HotSwitchHost {
    fun appliedProfileId(): Long?

    fun saveAppliedProfileId(id: Long?)

    // The picks the core runs [profileId] with.
    fun picksOf(profileId: Long?): Map<String, String>

    // The core took [profileId] with [picks].
    fun ranWith(profileId: Long, picks: Map<String, String>)

    fun setupConfig(id: String, picks: Map<String, String>): CoreAsk

    fun log(text: String)
}

// Switches the running core to another profile: each candidate goes in place of
// config.yaml only while the core decides (switchWithFallback). The caller holds
// ConfigApplyLock.
class HotSwitch(
    private val applier: CoreConfigApplier,
    private val config: PendingConfig,
    private val host: HotSwitchHost,
    private val nextId: () -> Long,
) {
    // [snapshot] is what is accepted with the profile's config once the core
    // takes it (PendingConfig).
    suspend fun switch(
        profileId: Long,
        candidates: List<File>,
        picks: Map<String, String>,
        snapshot: String,
    ): HotSwitchResult<File> {
        val previous = host.appliedProfileId()
        var id = 0L
        val result = switchWithFallback(
            candidates,
            install = { candidate ->
                id = nextId()
                runCatching { config.begin(id, snapshot) { candidate.copyTo(it, overwrite = true) } }
                    .onFailure { host.log("network-rules: config swap failed for $profileId: $it") }
                    .isSuccess
            },
            apply = { tryOnce("nr-$profileId", picks, previous) },
            // The file and the accepted snapshot change in one step.
            settle = { keep ->
                if (keep) config.commit(id) else config.rollback(id)
            },
        )
        when {
            result.switchedTo != null -> host.ranWith(profileId, picks)
            // No answer: what the core runs is not known.
            result.unanswered -> host.saveAppliedProfileId(null)
        }
        return result
    }

    // True when the core took the config; false when it refused it or never got
    // it, so the next candidate is tried; null when what it runs is not known.
    private suspend fun tryOnce(id: String, picks: Map<String, String>, previous: Long?): Boolean? {
        // A switch is quick to try the port: one probe.
        val answer = applier.apply(host.setupConfig(id, picks), applier.claim(tries = 1)) { runCurrent(id, previous) }
        return when (answer) {
            CoreAnswer.Took -> true
            is CoreAnswer.Refused, CoreAnswer.NotSent -> false
            CoreAnswer.None -> null
        }
    }

    // The core took a candidate after it was given up on, and config.yaml holds
    // what ran again, or what ran since: the core runs that once more in full,
    // with its picks and its port, and it is the applied profile again. Unknown
    // since this switch went unanswered, it is the one that ran before it.
    private suspend fun runCurrent(id: String, previous: Long?) {
        val current = host.appliedProfileId() ?: previous
        val again = "$id-reconcile"
        val answer = applier.apply(host.setupConfig(again, host.picksOf(current)), applier.claim(tries = 1)) {
            runCurrent(again, current)
        }
        if (answer == CoreAnswer.Took) host.saveAppliedProfileId(current)
    }
}
