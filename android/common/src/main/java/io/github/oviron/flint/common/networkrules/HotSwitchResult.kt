package io.github.oviron.flint.common.networkrules

// How a background profile switch ended. [switchedTo] is the candidate the
// core took; with none, the config that ran before still runs and config.yaml
// holds it again. [unanswered] means the core never replied, so what it runs is
// not known and nothing more was tried.
data class HotSwitchResult<T>(
    val switchedTo: T?,
    val unanswered: Boolean = false,
)

// One step of a background profile switch: the candidates are tried in order
// (the profile as baked, then built with the scripts it ran before a refresh).
// [install] puts one in place of config.yaml, [apply] asks the core (null when it
// does not answer) and [settle] gets its answer: keeps the candidate (true) or puts
// back what was there (false, or null with no answer). Only a candidate the core took stays.
suspend fun <T> switchWithFallback(
    candidates: List<T>,
    install: (T) -> Boolean,
    apply: suspend (T) -> Boolean?,
    settle: (Boolean?) -> Unit,
): HotSwitchResult<T> {
    for (candidate in candidates) {
        if (!install(candidate)) continue
        val took = apply(candidate)
        settle(took)
        when (took) {
            true -> return HotSwitchResult(candidate)
            null -> return HotSwitchResult(null, unanswered = true)
            false -> Unit
        }
    }
    return HotSwitchResult(null)
}
