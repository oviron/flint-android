package io.github.oviron.flint.service

import java.io.BufferedOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.time.Instant
import java.util.concurrent.ArrayBlockingQueue
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger

/**
 * Thread-safe DEBUG_LOG file sink and logcat forwarder for Concord, matching
 * `libmihomo-android/src/main/jni/core/log_file.go` (5 MB x 5 files total,
 * UTF-8 byte accounting, background sequential writer so stream credit
 * replenishment is never blocked by disk I/O).
 *
 * Errors are reported straight to `android.util.Log` — never through `Logger`,
 * which feeds back into `forwardHostLog`.
 */
class ConcordLogSink(
    private val maxBytes: Long = DEFAULT_MAX_BYTES,
    private val maxFiles: Int = DEFAULT_MAX_FILES,
    private val logcatWriter: (level: Int, tag: String, payload: String) -> Unit = ::defaultLogcatWriter,
    private val async: Boolean = true,
) {
    private val lock = Any()
    private val closed = AtomicBoolean(false)
    private val fileEnabled = AtomicBoolean(false)
    private val fileLevel = AtomicInteger(LEVEL_INFO)
    private val logcatLevel = AtomicInteger(LEVEL_SILENT)

    private var filePath: String = ""
    private var output: BufferedOutputStream? = null
    private var currentSize: Long = 0L

    private val queue = ArrayBlockingQueue<LogEntry>(MAX_QUEUE_SIZE)
    private val writerThread: Thread? = if (async) {
        Thread(::drainLoop, "concord-log-sink").apply {
            isDaemon = true
            start()
        }
    } else {
        null
    }

    private data class LogEntry(
        val whenInstant: Instant,
        val level: Int,
        val tag: String,
        val payload: String,
    )

    /** True when either logcat output or the file sink wants core logs. */
    fun wantsCoreLogs(): Boolean =
        !closed.get() && (
            (fileEnabled.get() && fileLevel.get() < LEVEL_SILENT) ||
                logcatLevel.get() < LEVEL_SILENT
            )

    fun setLogcatLevel(level: Int) {
        logcatLevel.set(level.coerceIn(LEVEL_DEBUG, LEVEL_SILENT))
    }

    fun setFileLevel(level: Int) {
        fileLevel.set(level.coerceIn(LEVEL_DEBUG, LEVEL_SILENT))
    }

    fun setFileEnabled(enabled: Boolean) {
        fileEnabled.set(enabled)
        synchronized(lock) {
            if (!enabled) {
                closeStreamLocked()
            } else if (!closed.get() && filePath.isNotEmpty() && output == null) {
                openStreamLocked(filePath)
            }
        }
    }

    /** Returns `""` on success, or an error message if the directory/file cannot be opened. */
    fun setLogFilePath(path: String): String {
        val trimmed = path.trim()
        synchronized(lock) {
            if (trimmed == filePath) {
                val shouldOpen = trimmed.isNotEmpty() && fileEnabled.get() && !closed.get()
                if (shouldOpen && output == null) {
                    return openStreamLocked(trimmed)
                }
                return ""
            }
            closeStreamLocked()
            filePath = trimmed
            if (trimmed.isEmpty() || !fileEnabled.get() || closed.get()) {
                return ""
            }
            return openStreamLocked(trimmed)
        }
    }

    /** Writes a log emitted by Concord's `log.watch` stream (logcat + file, subject to levels). */
    fun writeCoreLog(level: Int, payload: String, tag: String = "concord") {
        if (closed.get()) return
        val normalized = level.coerceIn(LEVEL_DEBUG, LEVEL_SILENT)
        if (normalized >= logcatLevel.get() && logcatLevel.get() < LEVEL_SILENT) {
            runCatching { logcatWriter(normalized, tag, payload) }
        }
        enqueueFileWrite(normalized, tag, payload)
    }

    /** Writes a host log already sent to logcat by `Logger.kt` (file only, avoids duplicate logcat). */
    fun writeHostLog(level: Int, tag: String, payload: String) {
        if (closed.get()) return
        enqueueFileWrite(level.coerceIn(LEVEL_DEBUG, LEVEL_SILENT), tag, payload)
    }

    /** Flushes any queued entries and closes the active file. */
    fun close() {
        if (!closed.compareAndSet(false, true)) return
        writerThread?.let { thread ->
            thread.interrupt()
            runCatching { thread.join(CLOSE_JOIN_TIMEOUT_MS) }
        }
        flushRemainingSync()
        synchronized(lock) {
            closeStreamLocked()
        }
    }

    /** Flushes buffered bytes to disk (used by tests and periodic maintenance). */
    fun flush() {
        flushRemainingSync()
        synchronized(lock) {
            runCatching { output?.flush() }
        }
    }

    private fun enqueueFileWrite(level: Int, tag: String, payload: String) {
        if (!fileEnabled.get() || level < fileLevel.get() || fileLevel.get() >= LEVEL_SILENT) return
        val entry = LogEntry(Instant.now(), level, tag, payload)
        if (async) {
            queue.offer(entry)
        } else {
            writeEntry(entry)
        }
    }

    private fun drainLoop() {
        var lastFlushMs = System.currentTimeMillis()
        while (!closed.get()) {
            try {
                val entry = queue.poll(FLUSH_INTERVAL_MS, java.util.concurrent.TimeUnit.MILLISECONDS)
                if (entry != null) {
                    writeEntry(entry)
                }
                val now = System.currentTimeMillis()
                if (now - lastFlushMs >= FLUSH_INTERVAL_MS) {
                    synchronized(lock) { runCatching { output?.flush() } }
                    lastFlushMs = now
                }
            } catch (_: InterruptedException) {
                if (closed.get()) break
            }
        }
        flushRemainingSync()
    }

    private fun flushRemainingSync() {
        while (true) {
            val next = queue.poll() ?: break
            writeEntry(next)
        }
    }

    private fun writeEntry(entry: LogEntry) {
        if (!fileEnabled.get()) return
        val line = "${entry.whenInstant} [${levelName(entry.level)}] [${entry.tag}] ${entry.payload}\n"
        val bytes = line.toByteArray(Charsets.UTF_8)
        synchronized(lock) {
            val activePath = filePath
            if (!fileEnabled.get() || activePath.isEmpty()) return
            if (output == null) {
                if (openStreamLocked(activePath).isNotEmpty()) return
            }
            if (maxBytes > 0L && currentSize + bytes.size > maxBytes && currentSize > 0L) {
                rotateLocked(activePath)
            }
            val stream = output ?: return
            try {
                stream.write(bytes)
                currentSize += bytes.size
            } catch (e: IOException) {
                reportIoError("write failed: ${e.javaClass.simpleName}")
                closeStreamLocked()
            }
        }
    }

    private fun openStreamLocked(path: String): String {
        val file = File(path)
        return try {
            file.parentFile?.mkdirs()
            val existing = if (file.isFile) file.length() else 0L
            output = BufferedOutputStream(FileOutputStream(file, true), BUFFER_BYTES)
            currentSize = existing
            ""
        } catch (e: IOException) {
            reportIoError("open failed for $path: ${e.javaClass.simpleName}")
            output = null
            currentSize = 0L
            e.message ?: e.javaClass.simpleName
        }
    }

    private fun rotateLocked(path: String) {
        closeStreamLocked()
        val keepBackups = (maxFiles - 1).coerceAtLeast(0)
        if (keepBackups > 0) {
            val oldest = File("$path.$keepBackups")
            if (oldest.exists()) oldest.delete()
            for (i in keepBackups - 1 downTo 1) {
                val src = File("$path.$i")
                val dst = File("$path.${i + 1}")
                if (src.exists()) src.renameTo(dst)
            }
            val current = File(path)
            if (current.exists()) current.renameTo(File("$path.1"))
        } else {
            File(path).delete()
        }
        openStreamLocked(path)
    }

    private fun closeStreamLocked() {
        val stream = output ?: run {
            currentSize = 0L
            return
        }
        output = null
        currentSize = 0L
        runCatching { stream.flush() }
        runCatching { stream.close() }
    }

    private fun reportIoError(message: String) {
        runCatching { android.util.Log.w("ConcordLogSink", message) }
    }

    companion object {
        const val LEVEL_DEBUG = 0
        const val LEVEL_INFO = 1
        const val LEVEL_WARNING = 2
        const val LEVEL_ERROR = 3
        const val LEVEL_SILENT = 4

        const val DEFAULT_MAX_BYTES = 5L * 1024L * 1024L
        const val DEFAULT_MAX_FILES = 5
        private const val BUFFER_BYTES = 8 * 1024
        private const val MAX_QUEUE_SIZE = 4096
        private const val FLUSH_INTERVAL_MS = 500L
        private const val CLOSE_JOIN_TIMEOUT_MS = 1_000L

        fun levelFromName(raw: String): Int = when (raw.lowercase()) {
            "debug" -> LEVEL_DEBUG
            "warn", "warning" -> LEVEL_WARNING
            "error" -> LEVEL_ERROR
            "silent" -> LEVEL_SILENT
            else -> LEVEL_INFO
        }

        private fun levelName(level: Int): String = when (level) {
            LEVEL_DEBUG -> "DEBUG"
            LEVEL_WARNING -> "WARNING"
            LEVEL_ERROR -> "ERROR"
            else -> "INFO"
        }

        private fun defaultLogcatWriter(level: Int, tag: String, payload: String) {
            when (level) {
                LEVEL_DEBUG -> android.util.Log.d(tag, payload)
                LEVEL_WARNING -> android.util.Log.w(tag, payload)
                LEVEL_ERROR -> android.util.Log.e(tag, payload)
                LEVEL_SILENT -> Unit
                else -> android.util.Log.i(tag, payload)
            }
        }
    }
}
