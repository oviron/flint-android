package io.github.oviron.flint.common.telemetry

// One frame of a Go traceback: `function(args)` and then `\t/abs/path.go:123 +0x1c`.
data class GoFrame(
    val function: String,
    val module: String,
    val absPath: String,
    val line: Int,
) {
    val fileName: String get() = absPath.substringAfterLast('/')

    // The runtime's own frames (panic, gopanic, goexit) are not where the bug is.
    val inApp: Boolean get() = module != "runtime" && !absPath.contains("/src/runtime/")
}

// A crash of the Go core as the runtime writes it to crash.log
// (runtime/debug.SetCrashOutput in the core).
data class GoCrash(
    // "panic", "fatal error" or the signal's name ("SIGSEGV").
    val type: String,
    // The first line of the message, scrubbed.
    val value: String,
    // The signal of `[signal SIGSEGV: …]` under a panic, if any.
    val signal: String?,
    // The crashing goroutine, oldest call first as Sentry wants it.
    val frames: List<GoFrame>,
    // The whole traceback, its message lines scrubbed, cut to MAX_RAW characters.
    val raw: String,
) {
    // The core runs in :remote only.
    fun toPending(time: Long) = PendingCrash(
        id = PendingCrashes.newId(),
        process = TelemetryFiles.REMOTE,
        kind = "go",
        time = time,
        type = type,
        summary = value,
        frames = frames.map {
            CrashFrame(it.function, it.module, it.fileName, it.absPath, it.line, it.inApp)
        },
        detail = raw,
        tags = signal?.let { mapOf("signal" to it) }.orEmpty(),
    )
}

object GoCrashParser {
    const val MAX_RAW = 64 * 1024

    private val header = Regex("^(panic|fatal error|SIG[A-Z0-9]+): ?(.*)$")
    private val signalLine = Regex("^\\[signal (SIG[A-Z0-9]+)")
    private val goroutine = Regex("^goroutine \\d+ .*\\[.+]:$")
    // With GOTRACEBACK=crash the line goes on with fp=, sp= and pc=.
    private val fileLine = Regex("^\\t(.+?):(\\d+)(?: \\+0x[0-9a-f]+)?(?: .*)?$")
    private val createdBy = Regex("^created by (.+?)(?: in goroutine \\d+)?$")

    // Every crash in [text]: the file is appended to, so a few may wait in it.
    // [cutAtStart]: the text is the tail of a longer file, so what comes before
    // its first header is the end of a crash whose start was not read.
    fun parse(text: String, cutAtStart: Boolean = false): List<GoCrash> {
        val lines = text.lines()
        val from = if (cutAtStart) lines.indexOfFirst { header.matches(it) } else 0
        if (from < 0) return emptyList()
        return split(lines.drop(from)).mapNotNull(::parseOne)
    }

    // A crash begins with a header line; a header seen before any goroutine of
    // the current crash still belongs to it (`panic: …` then `fatal error: …`),
    // and lines before the first header (`runtime: out of memory: …`) go with it.
    private fun split(lines: List<String>): List<List<String>> {
        val crashes = mutableListOf<MutableList<String>>()
        var current = mutableListOf<String>()
        var hasHeader = false
        var hasGoroutine = false
        for (line in lines) {
            if (header.matches(line) && hasHeader && hasGoroutine) {
                crashes += current
                current = mutableListOf()
                hasGoroutine = false
            }
            if (header.matches(line)) hasHeader = true
            if (goroutine.matches(line)) hasGoroutine = true
            current += line
        }
        if (hasHeader) crashes += current
        return crashes
    }

    private fun parseOne(lines: List<String>): GoCrash? {
        val first = lines.firstNotNullOfOrNull { header.matchEntire(it) } ?: return null
        val (type, message) = first.destructured
        val signal = lines.firstNotNullOfOrNull { signalLine.find(it)?.groupValues?.get(1) }
        return GoCrash(
            type = type,
            value = TelemetryScrubber.scrub(message.trim()),
            signal = signal ?: type.takeIf { it.startsWith("SIG") },
            frames = crashingFrames(lines).asReversed(),
            raw = scrubbedRaw(lines).take(MAX_RAW),
        )
    }

    // The first goroutine printed is the one that crashed; newest call first.
    private fun crashingFrames(lines: List<String>): List<GoFrame> {
        val start = lines.indexOfFirst { goroutine.matches(it) }
        if (start < 0) return emptyList()
        val frames = mutableListOf<GoFrame>()
        var function: String? = null
        for (line in lines.drop(start + 1)) {
            if (line.isBlank()) break
            val file = fileLine.matchEntire(line)
            if (file != null) {
                function?.let { name ->
                    frames += GoFrame(name, moduleOf(name), file.groupValues[1], file.groupValues[2].toInt())
                }
                function = null
            } else {
                function = functionName(line)
            }
        }
        return frames
    }

    // `pkg/path.(*Type).Method(0x1, {0x2, 0x3})` → `pkg/path.(*Type).Method`;
    // `created by pkg.fn in goroutine 7` → `pkg.fn`; `...additional frames elided...` → null.
    private fun functionName(line: String): String? {
        if (line.startsWith("...")) return null
        createdBy.matchEntire(line)?.let { return it.groupValues[1] }
        val open = line.lastIndexOf('(')
        return if (line.endsWith(")") && open > 0) line.substring(0, open) else line
    }

    // The package: everything up to the first dot after the last slash.
    private fun moduleOf(function: String): String {
        val slash = function.lastIndexOf('/')
        val dot = function.indexOf('.', slash + 1)
        return if (dot < 0) function else function.substring(0, dot)
    }

    // Message lines can carry what the user dialled; frames and goroutine
    // headers carry code locations, which the scrubber would mangle (module
    // paths look like hosts), so only lines before the first stack are scrubbed.
    private fun scrubbedRaw(lines: List<String>): String {
        val stack = lines.indexOfFirst { goroutine.matches(it) || it == "runtime stack:" }
        val end = if (stack < 0) lines.size else stack
        return lines.mapIndexed { index, line ->
            if (index < end) TelemetryScrubber.scrub(line) else line
        }.joinToString("\n").trimEnd()
    }
}
