package io.github.oviron.flint.common

import kotlinx.coroutines.sync.Mutex
import java.io.File
import java.io.IOException

// config.yaml in [dir] is what a start without the app loads, so it holds only a
// config the core took. A candidate goes in its place while the core decides:
// [begin] keeps what was there, [commit] keeps the candidate, [rollback] puts
// back what was there, or no file when there was none. A candidate nobody
// settled (the process died meanwhile) is rolled back by [recover], which every
// start and every [begin] runs first. Callers hold [ConfigApplyLock].
class PendingConfig(private val dir: File) {
    val file = File(dir, NAME)
    private val before = File(dir, "$NAME.before")
    private val pending = File(dir, "$NAME.pending")

    // A candidate left by a process that died before the core's answer goes.
    fun recover() {
        if (pending.exists()) rollback() else before.delete()
    }

    fun begin(write: (File) -> Unit) {
        recover()
        dir.mkdirs()
        if (file.exists()) file.copyTo(before, overwrite = true)
        // The mark comes after the copy: a mark always has its copy, if any.
        if (!pending.createNewFile() && !pending.exists()) throw IOException("cannot mark $pending")
        replace(write)
    }

    fun commit() {
        before.delete()
        pending.delete()
    }

    fun rollback() {
        if (before.exists()) {
            if (!before.renameTo(file)) throw IOException("cannot restore $file")
        } else {
            file.delete()
        }
        pending.delete()
    }

    // A change the core already took (a hot update of the running config).
    fun write(write: (File) -> Unit) {
        recover()
        dir.mkdirs()
        replace(write)
    }

    private fun replace(write: (File) -> Unit) {
        val tmp = File(dir, "$NAME.tmp")
        try {
            write(tmp)
            if (!tmp.renameTo(file)) throw IOException("cannot replace $file")
        } finally {
            tmp.delete()
        }
    }

    companion object {
        const val NAME = "config.yaml"
    }
}

// Puts [candidate], if any, in place of config.yaml while [apply] asks the core,
// and keeps it only when [took] says the core took it.
suspend fun <T> PendingConfig.trying(candidate: File?, apply: suspend () -> T, took: (T) -> Boolean): T {
    if (candidate == null) return apply()
    begin { candidate.copyTo(it, overwrite = true) }
    val answer = try {
        apply()
    } catch (e: Throwable) {
        rollback()
        throw e
    }
    if (took(answer)) commit() else rollback()
    return answer
}

// One apply at a time across the app's apply, the headless Network Rules switch
// and a start without the app: candidate, the core's answer, keep or put back,
// and the applied profile go as one step.
object ConfigApplyLock {
    val mutex = Mutex()
}
