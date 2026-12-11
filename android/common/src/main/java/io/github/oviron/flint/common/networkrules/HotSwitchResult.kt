package io.github.oviron.flint.common.networkrules

// How a background profile switch ended. [switchedTo] is the candidate the
// core took; with none, the config that ran before still runs and config.yaml
// holds it again. [unanswered] means the core never replied, so what it runs is
// not known and nothing more was tried.
data class HotSwitchResult<T>(
    val switchedTo: T?,
    val unanswered: Boolean = false,
)
