package io.github.oviron.flint.common

import com.google.gson.JsonParser
import kotlinx.coroutines.sync.Mutex
import java.io.File
import java.io.IOException

// What a start without the app runs is one accepted snapshot in [dir]:
// config.yaml, the config the core loads, and accepted.json, what was accepted
// with it (the profile and its revision, picks and VPN options, its app set
// included; a JSON object whose "profileId" names the profile). Both change
// together, only for a config the core took, and accepted.json is never written
// over in part: each version replaces the last whole. A transaction keeps them
// so through a crash at any point:
//
// 1. [begin] copies config.yaml to config.yaml.before (if there is one), writes
//    the journal (state "pending"), the candidate snapshot as accepted.json.next
//    and puts the candidate config in place.
// 2. [commit] writes the journal again as "committed", then [settle]s: the
//    candidate snapshot becomes accepted.json, the copy and the journal go.
//    [rollback] puts back the copy, or no file when there was none, and drops
//    the candidate snapshot and the journal.
//
// [recover] finishes what a dead process left: a committed journal is settled
// again, a pending one is rolled back, a copy without a journal goes. Every
// step can run twice. Callers hold [ConfigApplyLock].
//
// accepted.unknown says the core may run something other than the snapshot (an
// apply it never answered); the applied profile is then not known.
class PendingConfig(private val dir: File) {
    val file = File(dir, NAME)
    val accepted = File(dir, ACCEPTED)
    private val next = File(dir, "$ACCEPTED.next")
    private val unknown = File(dir, UNKNOWN)
    private val before = File(dir, "$NAME.before")
    private val journal = File(dir, "$NAME.journal")

    // What the journal holds: a transaction and its state.
    private data class Entry(val id: Long, val state: String, val hadBefore: Boolean)

    // The transaction left open, if any: its id.
    fun openId(): Long? = readJournal()?.id

    // The accepted snapshot, as written; null when none was accepted yet.
    fun readAccepted(): String? = if (accepted.exists()) accepted.readText() else null

    // The profile the core runs: the snapshot's, unless what runs is not known.
    fun appliedProfileId(): Long? = if (unknown.exists()) null else profileOf(readAccepted())

    // [profileId] runs: known when it is the snapshot's, else not known.
    fun saveAppliedProfileId(profileId: Long?) {
        if (profileId != null && profileId == profileOf(readAccepted())) {
            unknown.delete()
        } else {
            dir.mkdirs()
            unknown.createNewFile()
        }
    }

    fun recover() {
        val entry = readJournal()
        when (entry?.state) {
            null -> {
                before.delete()
                next.delete()
            }
            COMMITTED -> settle()
            else -> undo(entry)
        }
    }

    fun begin(id: Long, snapshot: String, write: (File) -> Unit) {
        recover()
        dir.mkdirs()
        val hadBefore = file.exists()
        if (hadBefore) file.copyTo(before, overwrite = true)
        writeJournal(Entry(id, PENDING, hadBefore))
        replace(next) { it.writeText(snapshot) }
        replace(file, write)
    }

    // Keeps the candidate config and snapshot of transaction [id].
    fun commit(id: Long) {
        val entry = readJournal()?.takeIf { it.id == id } ?: throw IOException("no transaction $id")
        writeJournal(entry.copy(state = COMMITTED))
        settle()
    }

    // Puts back what ran before transaction [id]; [unknown]: the core never
    // answered, so what it runs is not known.
    fun rollback(id: Long, unknown: Boolean = false) {
        val entry = readJournal()?.takeIf { it.id == id } ?: return
        if (unknown) saveAppliedProfileId(null)
        undo(entry)
    }

    // A change the core already took (a hot update of the running config), with
    // the snapshot that goes with it: one transaction, committed at once.
    fun write(id: Long, snapshot: String, write: (File) -> Unit) {
        begin(id, snapshot, write)
        commit(id)
    }

    // A new version of the snapshot for the config in place, such as VPN
    // options changed since it was accepted.
    fun writeAccepted(snapshot: String) {
        recover()
        dir.mkdirs()
        replace(accepted) { it.writeText(snapshot) }
    }

    private fun settle() {
        if (next.exists() && !next.renameTo(accepted)) throw IOException("cannot keep $accepted")
        unknown.delete()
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
        next.delete()
        journal.delete()
    }

    // A journal that does not read (cut short) is one whose step never finished:
    // its write is the rename below, so it is the copy's leftover alone.
    private fun readJournal(): Entry? =
        if (!journal.exists()) null else runCatching { gson.fromJson(journal.readText(), Entry::class.java) }.getOrNull()

    private fun writeJournal(entry: Entry) = replace(journal) { it.writeText(gson.toJson(entry)) }

    private fun replace(target: File, write: (File) -> Unit) {
        val tmp = File(dir, "${target.name}.tmp")
        try {
            write(tmp)
            if (!tmp.renameTo(target)) throw IOException("cannot replace $target")
        } finally {
            tmp.delete()
        }
    }

    companion object {
        const val NAME = "config.yaml"
        const val ACCEPTED = SharedFiles.ACCEPTED_SNAPSHOT
        private const val UNKNOWN = SharedFiles.ACCEPTED_UNKNOWN
        private const val PENDING = "pending"
        private const val COMMITTED = "committed"

        // Files a writer from outside the protocol (the documents provider) must
        // not touch.
        fun isProtocolFile(name: String) =
            name == NAME || name.startsWith("$NAME.") || name.startsWith("accepted.")

        // The profile a snapshot names; null for none or one that does not read.
        fun profileOf(snapshot: String?): Long? = snapshot?.let {
            runCatching {
                JsonParser.parseString(it).asJsonObject.get("profileId")?.takeUnless { id -> id.isJsonNull }?.asLong
            }.getOrNull()
        }
    }
}

// Puts [candidate], if any, in place of config.yaml with [snapshot] while
// [apply] asks the core, and keeps both only when [took] says the core took it.
suspend fun <T> PendingConfig.trying(
    id: Long,
    candidate: File?,
    snapshot: String,
    apply: suspend () -> T,
    took: (T) -> Boolean,
): T {
    if (candidate == null) return apply()
    begin(id, snapshot) { candidate.copyTo(it, overwrite = true) }
    val answer = try {
        apply()
    } catch (e: Throwable) {
        rollback(id)
        throw e
    }
    if (took(answer)) commit(id) else rollback(id)
    return answer
}

// One apply at a time across the app's apply, the headless Network Rules switch
// and a start without the app: candidate, the core's answer, keep or put back,
// and the accepted snapshot go as one step. [nextId] numbers the transactions.
object ConfigApplyLock {
    val mutex = Mutex()
    private var last = 0L

    @Synchronized
    fun nextId(): Long = maxOf(System.currentTimeMillis(), last + 1).also { last = it }
}
