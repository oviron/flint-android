package io.github.oviron.flint.telemetry

import android.content.Context
import io.github.oviron.flint.common.Logger
import io.github.oviron.flint.common.telemetry.GoCrash
import io.github.oviron.flint.common.telemetry.GoCrashParser
import io.github.oviron.flint.common.telemetry.GoFrame
import io.github.oviron.flint.common.telemetry.PendingCrashes
import io.github.oviron.flint.common.telemetry.TelemetryConsent
import io.github.oviron.flint.common.telemetry.TelemetryFiles
import io.sentry.Hint
import io.sentry.Sentry
import io.sentry.SentryEvent
import io.sentry.SentryLevel
import io.sentry.protocol.Mechanism
import io.sentry.protocol.SentryException
import io.sentry.protocol.SentryStackFrame
import io.sentry.protocol.SentryStackTrace
import java.io.RandomAccessFile
import java.nio.ByteBuffer
import java.util.Date

// crash.log beside the core's debug.log: the Go runtime writes a fatal
// traceback there (SetCrashOutput in :remote). The core holds the file open
// for appending and never reopens it, so it is consumed in place: read up to
// its length L, handle what was read, then drop those L bytes, keeping
// anything appended meanwhile.
object GoCrashCollector {
    private const val TAG = "GoCrashCollector"

    // Only the last MiB is read: the newest crashes are the ones kept.
    private const val MAX_READ = 1024 * 1024

    // A file written to this recently may be a traceback still being written.
    private const val SETTLE_MS = 2_000L

    // At most this many crashes from one read (the pending store keeps five).
    private const val MAX_CRASHES = PendingCrashes.MAX_RECORDS

    fun collect(context: Context) {
        val file = TelemetryFiles.goCrashLog(context) ?: return
        if (!file.isFile || file.length() == 0L) return
        val now = System.currentTimeMillis()
        if (now - file.lastModified() < SETTLE_MS) return
        val time = file.lastModified()
        RandomAccessFile(file, "rw").use { raf ->
            val length = raf.length()
            val start = maxOf(0L, length - MAX_READ)
            val bytes = ByteArray((length - start).toInt())
            raf.seek(start)
            raf.readFully(bytes)
            val crashes = GoCrashParser.parse(String(bytes), cutAtStart = start > 0).takeLast(MAX_CRASHES)
            crashes.forEach { report(context, it, time) }
            dropHead(raf, length)
            Logger.i(TAG, "core crashes collected: ${crashes.size}")
        }
    }

    // With crash reports on since before the crash, to Sentry (cached until a
    // network); otherwise kept on the device for the person to decide.
    private fun report(context: Context, crash: GoCrash, time: Long) {
        if (Telemetry.started && TelemetryConsent.read(context).covers(time)) {
            Sentry.captureEvent(event(crash, time), Hint().apply { set(Telemetry.PRESCRUBBED, true) })
        } else {
            TelemetryFiles.pending(context).add(crash.toPending(time))
        }
    }

    // Removes the first [consumed] bytes; what the core appended after them moves to the start.
    private fun dropHead(raf: RandomAccessFile, consumed: Long) {
        val channel = raf.channel
        val rest = channel.size() - consumed
        if (rest <= 0) {
            channel.truncate(0)
            return
        }
        val tail = ByteBuffer.allocate(rest.toInt())
        channel.read(tail, consumed)
        tail.flip()
        channel.write(tail, 0)
        channel.truncate(rest)
    }

    private fun event(crash: GoCrash, time: Long) = SentryEvent(Date(time)).apply {
        platform = "native"
        level = SentryLevel.FATAL
        setTag("process", TelemetryFiles.REMOTE)
        setTag("crash_source", "go")
        crash.signal?.let { setTag("signal", it) }
        setExtra("go_crash", crash.raw)
        exceptions = listOf(
            SentryException().apply {
                type = crash.type
                value = crash.value
                mechanism = Mechanism().apply {
                    type = "go_crash_output"
                    setHandled(false)
                }
                stacktrace = SentryStackTrace(crash.frames.map(::frame))
            },
        )
    }

    private fun frame(frame: GoFrame) = SentryStackFrame().apply {
        function = frame.function
        module = frame.module
        filename = frame.fileName
        absPath = frame.absPath
        lineno = frame.line
        setInApp(frame.inApp)
    }
}
