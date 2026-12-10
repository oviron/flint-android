package io.github.oviron.flint.common.telemetry

import com.google.gson.JsonParser
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class TelemetryScrubberTest {

    // The Dart scrubber is tested against the same file.
    private fun fixture(): File {
        var dir: File? = File(System.getProperty("user.dir")!!).absoluteFile
        while (dir != null) {
            val file = File(dir, "test/fixtures/telemetry_scrub_cases.json")
            if (file.isFile) return file
            dir = dir.parentFile
        }
        error("test/fixtures/telemetry_scrub_cases.json not found above ${System.getProperty("user.dir")}")
    }

    @Test
    fun `scrubs every shared case as the fixture says`() {
        val cases = JsonParser.parseString(fixture().readText()).asJsonArray
        assertTrue(cases.size() >= 30)
        val failures = cases.mapNotNull { element ->
            val case = element.asJsonObject
            val input = case["input"].asString
            val expected = case["expected"].asString
            val actual = TelemetryScrubber.scrub(input)
            if (actual == expected) null else "in:  $input\nout: $actual\nexp: $expected"
        }
        assertEquals("", failures.joinToString("\n\n"))
    }

    @Test
    fun `scrubbing twice changes nothing more`() {
        val text = "dial tcp 203.0.113.7:443 via proxy.example.net, key 0123456789abcdef0123456789abcdef"
        val once = TelemetryScrubber.scrub(text)
        assertEquals(once, TelemetryScrubber.scrub(once))
    }
}
