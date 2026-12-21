package io.github.oviron.flint.service

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File

class ConcordLogSinkTest {
    @get:Rule
    val tempFolder = TemporaryFolder()

    @Test
    fun writesCoreLogsFilteredByLevelAndAvoidsDuplicateLogcatForHostLogs() {
        val logcat = mutableListOf<Triple<Int, String, String>>()
        val logFile = File(tempFolder.root, "logs/debug.log")
        val sink = ConcordLogSink(
            maxBytes = 1024L,
            maxFiles = 5,
            logcatWriter = { level, tag, payload -> logcat.add(Triple(level, tag, payload)) },
            async = false,
        )
        sink.setLogcatLevel(ConcordLogSink.LEVEL_WARNING)
        sink.setFileLevel(ConcordLogSink.LEVEL_INFO)
        sink.setFileEnabled(true)
        assertEquals("", sink.setLogFilePath(logFile.path))

        sink.writeCoreLog(ConcordLogSink.LEVEL_DEBUG, "debug line")
        sink.writeCoreLog(ConcordLogSink.LEVEL_INFO, "info line")
        sink.writeCoreLog(ConcordLogSink.LEVEL_WARNING, "warn line")
        sink.writeHostLog(ConcordLogSink.LEVEL_ERROR, "host", "host error line")
        sink.flush()

        // Logcat receives only warning+ from core logs, never host logs.
        assertEquals(listOf(Triple(ConcordLogSink.LEVEL_WARNING, "concord", "warn line")), logcat)

        val text = logFile.readText(Charsets.UTF_8)
        assertFalse(text.contains("debug line"))
        assertTrue(text.contains("[INFO] [concord] info line"))
        assertTrue(text.contains("[WARNING] [concord] warn line"))
        assertTrue(text.contains("[ERROR] [host] host error line"))
        sink.close()
    }

    @Test
    fun rotatesUpToMaxFilesTotalIncludingExistingFileSize() {
        val logFile = File(tempFolder.root, "debug.log")
        logFile.writeText("seed-existing-content\n", Charsets.UTF_8)
        val sink = ConcordLogSink(
            maxBytes = 60L,
            maxFiles = 3,
            logcatWriter = { _, _, _ -> },
            async = false,
        )
        sink.setFileLevel(ConcordLogSink.LEVEL_DEBUG)
        sink.setFileEnabled(true)
        assertEquals("", sink.setLogFilePath(logFile.path))

        repeat(6) { i ->
            sink.writeCoreLog(ConcordLogSink.LEVEL_INFO, "entry-number-$i-padding-payload")
        }
        sink.flush()
        sink.close()

        assertTrue(logFile.exists())
        assertTrue(File("${logFile.path}.1").exists())
        assertTrue(File("${logFile.path}.2").exists())
        assertFalse("maxFiles=3 must keep only .log, .1, .2", File("${logFile.path}.3").exists())
    }

    @Test
    fun disablingFileStopsWritingAndClosingDropsSubsequentWrites() {
        val logFile = File(tempFolder.root, "debug.log")
        val sink = ConcordLogSink(
            maxBytes = 4096L,
            maxFiles = 5,
            logcatWriter = { _, _, _ -> },
            async = false,
        )
        sink.setFileLevel(ConcordLogSink.LEVEL_DEBUG)
        assertEquals("", sink.setLogFilePath(logFile.path))
        sink.setFileEnabled(true)
        sink.writeCoreLog(ConcordLogSink.LEVEL_INFO, "before-disable")
        sink.setFileEnabled(false)
        sink.writeCoreLog(ConcordLogSink.LEVEL_INFO, "while-disabled")
        sink.setFileEnabled(true)
        sink.writeCoreLog(ConcordLogSink.LEVEL_INFO, "after-enable")
        sink.close()
        sink.writeCoreLog(ConcordLogSink.LEVEL_INFO, "after-close")

        val text = logFile.readText(Charsets.UTF_8)
        assertTrue(text.contains("before-disable"))
        assertFalse(text.contains("while-disabled"))
        assertTrue(text.contains("after-enable"))
        assertFalse(text.contains("after-close"))
    }
}
