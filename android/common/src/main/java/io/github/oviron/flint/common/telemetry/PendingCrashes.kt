package io.github.oviron.flint.common.telemetry

import com.google.gson.Gson
import java.io.File
import java.io.IOException
import java.util.UUID

// One frame of a stack, as Sentry reads it (oldest call first in a list).
data class CrashFrame(
    val function: String,
    val module: String? = null,
    val fileName: String? = null,
    val absPath: String? = null,
    val line: Int? = null,
    val inApp: Boolean? = null,
)

// A crash kept on the device because crash reports were not on when it
// happened. The home screen offers to send it once; nothing sends it unasked.
data class PendingCrash(
    val id: String,
    // "main", "remote" or "other".
    val process: String,
    // "java", "go", "anr" or "native".
    val kind: String,
    // Epoch ms of the crash.
    val time: Long,
    // Exception type ("java.lang.IllegalStateException", "panic", "ANR").
    val type: String,
    // First line of the message, scrubbed; what the card shows.
    val summary: String,
    // The crashing stack, oldest call first; empty when the system gave none.
    val frames: List<CrashFrame> = emptyList(),
    // Longer text for the report (scrubbed), at most MAX_DETAIL characters.
    val detail: String = "",
    // Go crashes carry the signal here.
    val tags: Map<String, String> = emptyMap(),
)

// filesDir/telemetry/pending/<id>.json, at most MAX_RECORDS; the oldest go first.
// Gson reads the records by reflection: proguard-rules.pro keeps PendingCrash and CrashFrame.
// Written from the crashing thread of any process, so each record is its own
// file written in one go, and readers skip what does not parse.
class PendingCrashes(private val dir: File) {
    private val gson = Gson()

    // A record with the id of one already kept replaces it (one per exit).
    fun add(crash: PendingCrash, now: Long = System.currentTimeMillis()) {
        dir.mkdirs()
        val record = crash.copy(detail = crash.detail.take(MAX_DETAIL))
        val tmp = File(dir, "${crash.id}.tmp")
        tmp.writeText(gson.toJson(record))
        if (!tmp.renameTo(File(dir, "${crash.id}.json"))) {
            tmp.delete()
            throw IOException("cannot keep crash record ${crash.id}")
        }
        trim(now)
    }

    fun contains(id: String): Boolean = File(dir, "$id.json").isFile

    // Newest first.
    fun list(): List<PendingCrash> =
        files().mapNotNull { file ->
            try {
                gson.fromJson(file.readText(), PendingCrash::class.java)?.takeIf { it.id.isNotEmpty() }
            } catch (_: Exception) {
                // Torn by a process killed mid-write, or not ours.
                null
            }
        }.sortedByDescending { it.time }

    fun remove(ids: Collection<String>) {
        files().filter { it.nameWithoutExtension in ids }.forEach { it.delete() }
    }

    fun clear() {
        dir.listFiles()?.forEach { it.delete() }
    }

    private fun files(): List<File> =
        dir.listFiles { file -> file.name.endsWith(".json") }?.toList().orEmpty()

    // Also drops .tmp files a killed process left; one younger than a minute
    // may be another process writing.
    private fun trim(now: Long) {
        dir.listFiles { file -> file.name.endsWith(".tmp") && now - file.lastModified() > STALE_TMP_MS }
            ?.forEach { it.delete() }
        val all = list()
        if (all.size <= MAX_RECORDS) return
        remove(all.drop(MAX_RECORDS).map { it.id })
    }

    companion object {
        const val MAX_RECORDS = 5
        const val MAX_DETAIL = 64 * 1024
        private const val STALE_TMP_MS = 60_000L

        fun newId(): String = UUID.randomUUID().toString().replace("-", "")
    }
}
