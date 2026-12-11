package io.github.oviron.flint.common

import com.google.gson.JsonParser
import java.io.File
import java.io.IOException

// What a start without the app runs is one accepted snapshot in [dir]:
// config.yaml, the config the core loads, and accepted.json, what was accepted
// with it (the profile and its revision, picks and VPN options, its app set
// included; a JSON object whose "profileId" names the profile), stamped with
// the generation the core took the config as. Both change together, only for
// a config the core took, and accepted.json is never written over in part:
// each version replaces the last whole. A transaction keeps them so through a
// crash or a power loss at any point, each step on disk before the next
// ([Disk]):
//
// 1. [begin] copies config.yaml to config.yaml.before (if there is one), writes
//    the journal (state "pending", with its generation and the candidate
//    snapshot) and puts the candidate config in place, all before the core is
//    asked.
// 2. [commit] writes the journal again as "committed", then [settle]s: the
//    snapshot the journal holds becomes accepted.json, then the copy and the
//    journal go. The journal is the last to go, so a settle cut short at any
//    step is done again from it. [rollback] puts back the copy, or no file when
//    there was none, and drops the journal.
// 3. With no answer, [leaveUnknown] keeps the journal open as "unknown", the
//    candidate in place and the copy beside it, until [resolve] learns from the
//    core whether that generation ran.
//
// [recover] finishes what a dead process left: a committed journal is settled
// again, a pending one becomes unknown (the core may have taken it before the
// process died), a copy without a journal goes. Every step can run twice. Only
// a turn of [ConfigCoordinator] uses it, after [recover].
//
// accepted.unknown says the core may run something other than the snapshot and
// holds the generation of the apply in doubt, with the port claim it leaves if
// it ran; the applied profile is then not known. config.generation holds the last generation handed out: the core
// refuses a generation at or below the one it runs, so they only rise, across
// process lifetimes too.
class PendingConfig(private val dir: File, private val disk: Disk = SyncedDisk) {
    val file = File(dir, NAME)
    val accepted = File(dir, ACCEPTED)
    private val unknown = File(dir, UNKNOWN)
    private val before = File(dir, "$NAME.before")
    private val journal = File(dir, "$NAME.journal")
    private val counter = File(dir, "$NAME.generation")

    // What the journal holds: a transaction (its generation), its state, the
    // snapshot it accepts once committed and the port claim it leaves should
    // the core take it (Asking), null when nothing would change it.
    private data class Entry(
        val id: Long,
        val state: String,
        val hadBefore: Boolean,
        val snapshot: String?,
        val portsIfRan: Set<Int>? = null,
    )

    // The transaction left open, if any: its generation.
    fun openId(): Long? = readJournal()?.id

    // The generation of an apply whose answer never came, still open.
    fun openUnknown(): Long? = readJournal()?.takeIf { it.state == UNKNOWN_STATE }?.id

    // The accepted snapshot, as written, without its generation; null when none
    // was accepted yet.
    fun readAccepted(): String? = readStamped()?.let { stamped ->
        runCatching { JsonParser.parseString(stamped).asJsonObject.apply { remove(GENERATION) }.toString() }
            .getOrDefault(stamped)
    }

    // The generation the accepted config was taken as; 0 for none, or one
    // accepted before generations were kept.
    fun acceptedGeneration(): Long = generationOf(readStamped())

    // The profile the core runs: the snapshot's, unless what runs is not known.
    fun appliedProfileId(): Long? = if (unknown.exists()) null else profileOf(readAccepted())

    // The apply in doubt, while what the core runs is not known because of it;
    // 0 for a mark that names none (an older build's).
    fun unknownOp(): Long? =
        if (!unknown.exists()) null else runCatching { unknown.readLines().first().trim().toLong() }.getOrDefault(0L)

    // The port claim the apply in doubt leaves should it turn out to run; null
    // when it named none (a caller that keeps the claim, an older build's mark).
    fun unknownPorts(): Set<Int>? = if (!unknown.exists()) null else runCatching {
        unknown.readLines().getOrNull(1)?.removePrefix(PORTS)?.split(',')?.filter { it.isNotBlank() }
            ?.map { it.trim().toInt() }?.toSet()
    }.getOrNull()

    // A generation never handed out before, kept on disk before it is used;
    // above [after] too, a generation the core holds that this side lost.
    fun issueGeneration(after: Long = 0L): Long {
        val last = maxOf(
            runCatching { counter.readText().trim().toLong() }.getOrDefault(0L),
            acceptedGeneration(),
            openId() ?: 0L,
            unknownOp() ?: 0L,
            after,
        )
        val next = last + 1
        dir.mkdirs()
        disk.write(counter) { it.writeText(next.toString()) }
        return next
    }

    // The core runs config.yaml, as accepted.
    fun markKnown() = disk.delete(unknown)

    // What the core runs is not known since [op] went unanswered; [ports]: the
    // claim it leaves if it ran. The first such apply stays named until it is
    // resolved.
    fun markUnknown(op: Long, ports: Set<Int>? = null) {
        if (unknown.exists()) return
        dir.mkdirs()
        val mark = if (ports == null) "$op" else "$op\n$PORTS${ports.joinToString(",")}"
        disk.write(unknown) { it.writeText(mark) }
    }

    fun recover() {
        val entry = readJournal()
        when (entry?.state) {
            null -> disk.delete(before)
            COMMITTED -> settle(entry)
            // The process died while the core decided: it may have taken it.
            PENDING -> leaveUnknown(entry.id)
            else -> markUnknown(entry.id, entry.portsIfRan)
        }
    }

    fun begin(id: Long, snapshot: String, write: (File) -> Unit) {
        recover()
        if (openUnknown() != null) throw IOException("generation ${openUnknown()} is unresolved")
        dir.mkdirs()
        val hadBefore = file.exists()
        if (hadBefore) disk.write(before) { file.copyTo(it, overwrite = true) }
        writeJournal(Entry(id, PENDING, hadBefore, snapshot))
        disk.write(file, write)
    }

    // Keeps the candidate config and snapshot of transaction [id].
    fun commit(id: Long) {
        val entry = readJournal()?.takeIf { it.id == id } ?: throw IOException("no transaction $id")
        val committed = entry.copy(state = COMMITTED)
        writeJournal(committed)
        settle(committed)
    }

    // Puts back what ran before transaction [id]: the core refused it or never
    // got it.
    fun rollback(id: Long) {
        val entry = readJournal()?.takeIf { it.id == id } ?: return
        undo(entry)
    }

    // Transaction [id] is about to be asked of the core: the claim it leaves
    // should the core take it ([portsIfRan]) goes in the journal first, so a
    // process that dies while the core decides leaves it with the doubt.
    fun asking(id: Long, portsIfRan: Set<Int>?) {
        val entry = readJournal()?.takeIf { it.id == id } ?: return
        writeJournal(entry.copy(portsIfRan = portsIfRan))
    }

    // No answer to transaction [id]: the mark goes on disk first, with the
    // claim it leaves if it ran, then the journal stays open as unknown, the
    // candidate in place, until [resolve].
    fun leaveUnknown(id: Long) {
        val entry = readJournal()?.takeIf { it.id == id } ?: return
        markUnknown(id, entry.portsIfRan)
        if (entry.state != UNKNOWN_STATE) writeJournal(entry.copy(state = UNKNOWN_STATE))
    }

    // The core said whether the apply in doubt ran ([ran]): an open one is kept
    // or put back, and what runs is known again.
    // The journal says "committed" before a file changes, so a power loss at
    // any step recovers to the candidate with its snapshot, never one with
    // the other's.
    fun resolve(ran: Boolean) {
        readJournal()?.let { entry ->
            if (ran) {
                val committed = entry.copy(state = COMMITTED)
                writeJournal(committed)
                settle(committed)
            } else {
                undo(entry)
            }
        }
        markKnown()
    }

    // A change the core already took (a config applied in place again) as
    // generation [id]: the accepted snapshot is stamped with it.
    fun stampAccepted(id: Long) {
        val stamped = readStamped() ?: return
        disk.write(accepted) { it.writeText(stamp(stamped, id)) }
    }

    // A new version of the snapshot for the config in place, such as VPN
    // options changed since it was accepted, with the same generation; with
    // [onlyIfAbsent], only when none was accepted yet (the first snapshot of an
    // upgraded install).
    fun writeAccepted(snapshot: String, onlyIfAbsent: Boolean = false) {
        recover()
        if (onlyIfAbsent && accepted.exists()) return
        val generation = acceptedGeneration()
        dir.mkdirs()
        disk.write(accepted) { it.writeText(stamp(snapshot, generation)) }
    }

    private fun readStamped(): String? = if (accepted.exists()) accepted.readText() else null

    private fun settle(entry: Entry) {
        entry.snapshot?.let { snapshot -> disk.write(accepted) { it.writeText(stamp(snapshot, entry.id)) } }
        disk.delete(unknown)
        disk.delete(before)
        disk.delete(journal)
    }

    private fun undo(entry: Entry) {
        when {
            before.exists() -> disk.rename(before, file)
            // Restored already by a step that died before dropping the journal.
            entry.hadBefore -> Unit
            else -> disk.delete(file)
        }
        disk.delete(journal)
    }

    // A journal that does not read is none: its write is a rename of a whole
    // file, so a cut-short write leaves the one before or nothing.
    private fun readJournal(): Entry? =
        if (!journal.exists()) null else runCatching { gson.fromJson(journal.readText(), Entry::class.java) }.getOrNull()

    private fun writeJournal(entry: Entry) = disk.write(journal) { it.writeText(gson.toJson(entry)) }

    companion object {
        const val NAME = "config.yaml"
        const val ACCEPTED = SharedFiles.ACCEPTED_SNAPSHOT
        private const val UNKNOWN = SharedFiles.ACCEPTED_UNKNOWN
        private const val PENDING = "pending"
        private const val COMMITTED = "committed"
        private const val UNKNOWN_STATE = "unknown"
        private const val GENERATION = "generation"
        private const val PORTS = "ports:"

        // The profile a snapshot names; null for none or one that does not read.
        fun profileOf(snapshot: String?): Long? = snapshot?.let {
            runCatching {
                JsonParser.parseString(it).asJsonObject.get("profileId")?.takeUnless { id -> id.isJsonNull }?.asLong
            }.getOrNull()
        }

        private fun generationOf(stamped: String?): Long = stamped?.let {
            runCatching { JsonParser.parseString(it).asJsonObject.get(GENERATION)?.asLong }.getOrNull()
        } ?: 0L

        // [snapshot] with [generation] in it; one that does not read stays as it is.
        private fun stamp(snapshot: String, generation: Long): String = runCatching {
            JsonParser.parseString(snapshot).asJsonObject.apply { addProperty(GENERATION, generation) }.toString()
        }.getOrDefault(snapshot)
    }
}
