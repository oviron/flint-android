package io.github.oviron.flint.common.networkrules

import io.github.oviron.flint.common.CoreAnswer
import io.github.oviron.flint.common.CoreAsk
import io.github.oviron.flint.common.CoreConfigApplier
import io.github.oviron.flint.common.PendingConfig
import java.io.File
import java.security.MessageDigest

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

    // What an unanswered switch put back in config.yaml, kept apart from the
    // applied profile, which is unknown then.
    var putBack: PutBack?
}

// config.yaml was put back to [profileId]'s config, whose text has [digest]:
// while the file still holds that text, it is that profile's.
class PutBack(val profileId: Long, private val digest: String) {
    fun holds(text: String) = digestOf(text) == digest

    companion object {
        fun of(profileId: Long, text: String) = PutBack(profileId, digestOf(text))

        private fun digestOf(text: String): String =
            MessageDigest.getInstance("SHA-256").digest(text.toByteArray()).joinToString("") { "%02x".format(it) }
    }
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
    suspend fun switch(profileId: Long, candidates: List<File>, picks: Map<String, String>): HotSwitchResult<File> {
        val previous = fileProfile()
        var id = 0L
        val result = switchWithFallback(
            candidates,
            install = { candidate ->
                id = nextId()
                runCatching { config.begin(id) { candidate.copyTo(it, overwrite = true) } }
                    .onFailure { host.log("network-rules: config swap failed for $profileId: $it") }
                    .isSuccess
            },
            apply = { tryOnce("nr-$profileId", picks) },
            // The file and the applied profile change in one step.
            settle = { keep ->
                if (keep) config.commit(id, setApplied = true, applied = profileId) else config.rollback(id)
            },
        )
        when {
            result.switchedTo != null -> host.ranWith(profileId, picks)
            // No answer: what the core runs is not known; config.yaml is [previous]'s again.
            result.unanswered -> {
                host.saveAppliedProfileId(null)
                host.putBack = previous?.let { PutBack.of(it, fileText()) }
            }
        }
        return result
    }

    private fun fileText(): String = runCatching { config.file.readText() }.getOrDefault("")

    // The profile config.yaml holds now: the applied one or, after a switch that
    // went unanswered, the one it put back while the file still holds it.
    private fun fileProfile(): Long? = host.appliedProfileId() ?: host.putBack?.takeIf { it.holds(fileText()) }?.profileId

    // True when the core took the config; false when it refused it or never got
    // it, so the next candidate is tried; null when what it runs is not known.
    private suspend fun tryOnce(id: String, picks: Map<String, String>): Boolean? {
        // A switch is quick to try the port: one probe.
        val answer = applier.apply(host.setupConfig(id, picks), applier.claim(tries = 1)) { runCurrent(id) }
        return when (answer) {
            CoreAnswer.Took -> true
            is CoreAnswer.Refused, CoreAnswer.NotSent -> false
            CoreAnswer.None -> null
        }
    }

    // The core took a candidate after it was given up on, and config.yaml holds
    // what ran again, or what ran since: the core runs that once more in full,
    // with its picks and its port, and it is the applied profile again. Which
    // profile that is is read when the yes comes: config.yaml may have changed
    // since the switch was given up on.
    private suspend fun runCurrent(id: String) {
        val current = fileProfile()
        val again = "$id-reconcile"
        val answer = applier.apply(host.setupConfig(again, host.picksOf(current)), applier.claim(tries = 1)) {
            runCurrent(again)
        }
        if (answer == CoreAnswer.Took) host.saveAppliedProfileId(current)
    }
}
