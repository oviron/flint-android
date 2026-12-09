package io.github.oviron.flint.common

// Why the core's TUN start failed, from what it answered; null when it started.
// libmihomo up to v0.3.16 answers nothing (Unit) and only logs a failure; a later
// core answers its error as text or false, and the start is then a failure: the
// service stops and the tunnel is not reported on.
fun tunStartError(answer: Any?): String? = when (answer) {
    is String -> answer.ifBlank { null }
    false -> "the core refused it"
    else -> null
}
