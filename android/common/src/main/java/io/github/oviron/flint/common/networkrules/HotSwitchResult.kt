package io.github.oviron.flint.common.networkrules

// How a background profile switch ended. [switchedTo] is the candidate the
// core took; with none, [keptPrevious] says whether the config that ran
// before is back. [unanswered] means the core never replied, so nothing
// more was tried.
data class HotSwitchResult<T>(
    val switchedTo: T?,
    val keptPrevious: Boolean,
    val unanswered: Boolean = false,
)

// One step of a background profile switch: the candidates are tried in
// order (the profile as baked, then built with the scripts it ran before a
// refresh); if the core takes none, [restorePrevious] puts back the config
// that ran before, so a refused switch never leaves the core on its
// defaults. [apply] returns null when the core does not answer.
suspend fun <T> switchWithFallback(
    candidates: List<T>,
    install: (T) -> Boolean,
    apply: suspend (T) -> Boolean?,
    restorePrevious: (suspend () -> Boolean?)?,
): HotSwitchResult<T> {
    var installed = false
    for (candidate in candidates) {
        if (!install(candidate)) continue
        installed = true
        when (apply(candidate)) {
            true -> return HotSwitchResult(candidate, keptPrevious = false)
            null -> return HotSwitchResult(null, keptPrevious = false, unanswered = true)
            false -> Unit
        }
    }
    // Nothing was put in place: what runs is untouched.
    if (!installed) return HotSwitchResult(null, keptPrevious = true)
    return when (restorePrevious?.invoke()) {
        true -> HotSwitchResult(null, keptPrevious = true)
        null -> HotSwitchResult(null, keptPrevious = false, unanswered = restorePrevious != null)
        false -> HotSwitchResult(null, keptPrevious = false)
    }
}
