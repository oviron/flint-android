package io.github.oviron.flint.common

import kotlinx.coroutines.sync.Mutex
import java.io.File
import java.io.IOException

// config.yaml in [dir] is what a start without the app loads, and the applied
// profile names whose config it is: the two change together, only for a config
// the core took. A transaction keeps them so through a crash at any point:
//
// 1. [begin] copies config.yaml to config.yaml.before (if there is one), writes
//    the journal (state "pending") and puts the candidate in place.
// 2. [commit] writes the journal again as "committed" with the applied profile,
//    then [settle]s: saves the profile, drops the copy and the journal.
//    [rollback] puts back the copy, or no file when there was none, and drops
//    the journal.
//
// [recover] finishes what a dead process left: a committed journal is settled
// again, a pending one is rolled back, a copy without a journal goes. Every
// step can run twice. Callers hold [ConfigApplyLock]; [saveApplied] records the
// applied profile (null: none known).
class PendingConfig(private val dir: File, private val saveApplied: (Long?) -> Unit) {
    val file = File(dir, NAME)
    private val before = File(dir, "$NAME.before")
    private val journal = File(dir, "$NAME.journal")

    // What the journal holds: a transaction, its state and, once committed, the
    // applied profile to record.
    private data class Entry(
        val id: Long,
        val state: String,
        val hadBefore: Boolean,
        val setApplied: Boolean = false,
        val applied: Long? = null,
    )

    // The transaction left open, if any: its id.
    fun openId(): Long? = readJournal()?.id

    fun recover() {
        val entry = readJournal()
        when (entry?.state) {
            null -> before.delete()
            COMMITTED -> settle(entry)
            else -> undo(entry)
        }
    }

    fun begin(id: Long, write: (File) -> Unit) {
        recover()
        dir.mkdirs()
        val hadBefore = file.exists()
        if (hadBefore) file.copyTo(before, overwrite = true)
        writeJournal(Entry(id, PENDING, hadBefore))
        replace(write)
    }

    // Keeps the candidate of transaction [id]; with [setApplied], [applied] is the
    // profile that runs now.
    fun commit(id: Long, setApplied: Boolean, applied: Long?) {
        val entry = readJournal()?.takeIf { it.id == id } ?: throw IOException("no transaction $id")
        val committed = entry.copy(state = COMMITTED, setApplied = setApplied, applied = applied)
        writeJournal(committed)
        settle(committed)
    }

    fun rollback(id: Long) {
        val entry = readJournal()?.takeIf { it.id == id } ?: return
        undo(entry)
    }

    // A change the core already took (a hot update of the running config).
    fun write(write: (File) -> Unit) {
        recover()
        dir.mkdirs()
        replace(write)
    }

    private fun settle(entry: Entry) {
        if (entry.setApplied) saveApplied(entry.applied)
        before.delete()
        journal.delete()
    }

    private fun undo(entry: Entry) {
        when {
            before.exists() -> if (!before.renameTo(file)) throw IOException("cannot restore $file")
            // Restored already by a step that died before dropping the journal.
            entry.hadBefore -> Unit
            else -> file.delete()
        }
        journal.delete()
    }

    // A journal that does not read (cut short) is one whose step never finished:
    // its write is the rename below, so it is the copy's leftover alone.
    private fun readJournal(): Entry? =
        if (!journal.exists()) null else runCatching { gson.fromJson(journal.readText(), Entry::class.java) }.getOrNull()

    private fun writeJournal(entry: Entry) {
        val tmp = File(dir, "$NAME.journal.tmp")
        tmp.writeText(gson.toJson(entry))
        if (!tmp.renameTo(journal)) throw IOException("cannot write $journal")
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
        private const val PENDING = "pending"
        private const val COMMITTED = "committed"

        // Files a writer from outside the protocol (the documents provider) must
        // not touch.
        fun isProtocolFile(name: String) = name == NAME || name.startsWith("$NAME.")
    }
}

// Puts [candidate], if any, in place of config.yaml while [apply] asks the core,
// and keeps it only when [took] says the core took it; [applied] is then the
// profile that runs.
suspend fun <T> PendingConfig.trying(
    id: Long,
    candidate: File?,
    applied: Long?,
    apply: suspend () -> T,
    took: (T) -> Boolean,
): T {
    if (candidate == null) return apply()
    begin(id) { candidate.copyTo(it, overwrite = true) }
    val answer = try {
        apply()
    } catch (e: Throwable) {
        rollback(id)
        throw e
    }
    if (took(answer)) commit(id, setApplied = true, applied = applied) else rollback(id)
    return answer
}

// One apply at a time across the app's apply, the headless Network Rules switch
// and a start without the app: candidate, the core's answer, keep or put back,
// and the applied profile go as one step. [nextId] numbers the transactions.
object ConfigApplyLock {
    val mutex = Mutex()
    private var last = 0L

    @Synchronized
    fun nextId(): Long = maxOf(System.currentTimeMillis(), last + 1).also { last = it }
}
