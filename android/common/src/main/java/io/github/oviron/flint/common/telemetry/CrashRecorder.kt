package io.github.oviron.flint.common.telemetry

import kotlin.system.exitProcess

object CrashRecorder {
    private const val MAX_CAUSES = 10

    // Code of this app; the rest (framework, libraries) is not in_app.
    private const val APP_ROOT = "io.github.oviron."

    // A Java/Kotlin crash as a local record: the outer exception and its stack,
    // the cause chain in [PendingCrash.detail]. Messages are scrubbed, frames kept.
    fun fromThrowable(error: Throwable, process: String, time: Long): PendingCrash = PendingCrash(
        id = PendingCrashes.newId(),
        process = process,
        kind = "java",
        time = time,
        type = error.javaClass.name,
        summary = message(error),
        frames = frames(error),
        detail = describe(error),
    )

    fun message(error: Throwable): String =
        TelemetryScrubber.scrub(error.message.orEmpty().lineSequence().firstOrNull().orEmpty())

    // Oldest call first.
    fun frames(error: Throwable): List<CrashFrame> = error.stackTrace.map { element ->
        CrashFrame(
            function = element.methodName,
            module = element.className,
            fileName = element.fileName,
            line = element.lineNumber.takeIf { it >= 0 },
            inApp = element.className.startsWith(APP_ROOT),
        )
    }.asReversed()

    // Like printStackTrace, with each message scrubbed and the frames as they are.
    fun describe(error: Throwable): String = buildString {
        var current: Throwable? = error
        var depth = 0
        while (current != null && depth < MAX_CAUSES) {
            if (depth > 0) append("Caused by: ")
            append(current.javaClass.name)
            current.message?.let { append(": ").append(TelemetryScrubber.scrub(it)) }
            append('\n')
            current.stackTrace.forEach { append("\tat ").append(it).append('\n') }
            if (length > PendingCrashes.MAX_DETAIL) break
            current = current.cause?.takeIf { it !== current }
            depth++
        }
    }.take(PendingCrashes.MAX_DETAIL)
}

// Keeps a Java/Kotlin crash on the device when crash reports are off, then hands
// it on. Installed before Sentry, so with reports on Sentry sees the crash first
// and this one, finding consent given, only passes it along.
class PendingCrashHandler(
    private val process: String,
    private val crashesOn: () -> Boolean,
    private val store: () -> PendingCrashes,
    private val next: Thread.UncaughtExceptionHandler?,
) : Thread.UncaughtExceptionHandler {

    override fun uncaughtException(thread: Thread, error: Throwable) {
        // Nothing here may stop the crash from reaching the system.
        runCatching {
            if (!crashesOn()) store().add(CrashRecorder.fromThrowable(error, process, System.currentTimeMillis()))
        }
        if (next != null) next.uncaughtException(thread, error) else exitProcess(EXIT_CRASH)
    }

    companion object {
        private const val EXIT_CRASH = 10

        fun install(process: String, crashesOn: () -> Boolean, store: () -> PendingCrashes) {
            val current = Thread.getDefaultUncaughtExceptionHandler()
            if (current is PendingCrashHandler) return
            Thread.setDefaultUncaughtExceptionHandler(PendingCrashHandler(process, crashesOn, store, current))
        }
    }
}
