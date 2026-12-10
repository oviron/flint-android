package io.github.oviron.flint.common.telemetry

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class GoCrashParserTest {

    // runtime.gopanic → a nil dereference in an outbound, as Go 1.25 writes it.
    private val nilPanic = """
        panic: runtime error: invalid memory address or nil pointer dereference
        [signal SIGSEGV: segmentation violation code=0x1 addr=0x18 pc=0x7a3b4c]

        goroutine 812 [running]:
        github.com/metacubex/mihomo/adapter/outbound.(*Vless).DialContext(0x0, {0x1f2e3d4, 0xc0001a2b3c}, 0xc000123456)
        	/home/runner/go/pkg/mod/github.com/metacubex/mihomo@v1.19.17/adapter/outbound/vless.go:123 +0x1c
        github.com/metacubex/mihomo/tunnel.retry[...](...)
        	/home/runner/go/pkg/mod/github.com/metacubex/mihomo@v1.19.17/tunnel/tunnel.go:690
        github.com/metacubex/mihomo/tunnel.handleTCPConn.func2({0x1f2e3d4?, 0xc0001a2b3c?})
        	/home/runner/go/pkg/mod/github.com/metacubex/mihomo@v1.19.17/tunnel/tunnel.go:573 +0x88
        created by github.com/metacubex/mihomo/tunnel.process in goroutine 41
        	/home/runner/go/pkg/mod/github.com/metacubex/mihomo@v1.19.17/tunnel/tunnel.go:210 +0x2c4

        goroutine 1 [chan receive, 12 minutes]:
        main.main()
        	/src/main/jni/core/main.go:30 +0x40
    """.trimIndent()

    @Test
    fun `reads a panic with its signal and the crashing goroutine`() {
        val crash = GoCrashParser.parse(nilPanic).single()
        assertEquals("panic", crash.type)
        assertEquals("runtime error: invalid memory address or nil pointer dereference", crash.value)
        assertEquals("SIGSEGV", crash.signal)
        assertEquals(
            listOf(
                "github.com/metacubex/mihomo/tunnel.process",
                "github.com/metacubex/mihomo/tunnel.handleTCPConn.func2",
                "github.com/metacubex/mihomo/tunnel.retry[...]",
                "github.com/metacubex/mihomo/adapter/outbound.(*Vless).DialContext",
            ),
            crash.frames.map { it.function },
        )
        val top = crash.frames.last()
        assertEquals("github.com/metacubex/mihomo/adapter/outbound", top.module)
        assertEquals("vless.go", top.fileName)
        assertEquals(
            "/home/runner/go/pkg/mod/github.com/metacubex/mihomo@v1.19.17/adapter/outbound/vless.go",
            top.absPath,
        )
        assertEquals(123, top.line)
        assertTrue(top.inApp)
        // Frames of other goroutines are not the crash.
        assertFalse(crash.frames.any { it.function == "main.main" })
        assertTrue(crash.raw.contains("goroutine 1 [chan receive, 12 minutes]:"))
    }

    @Test
    fun `scrubs the message but leaves the stack as written`() {
        val text = """
            panic: dial tcp 203.0.113.7:443: connect to proxy.example.net failed

            goroutine 5 [running]:
            github.com/metacubex/mihomo/component/dialer.DialContext({0x1, 0x2})
            	/home/runner/go/pkg/mod/github.com/metacubex/mihomo@v1.19.17/component/dialer/dialer.go:88 +0x1c
        """.trimIndent()
        val crash = GoCrashParser.parse(text).single()
        assertEquals("dial tcp <ip>:443: connect to <host> failed", crash.value)
        assertTrue(crash.raw.startsWith("panic: dial tcp <ip>:443: connect to <host> failed"))
        assertTrue(crash.raw.contains("\ngithub.com/metacubex/mihomo/component/dialer.DialContext({0x1, 0x2})\n"))
        assertNull(crash.signal)
    }

    @Test
    fun `reads a fatal error after runtime lines and skips the runtime stack`() {
        val text = """
            runtime: out of memory: cannot allocate 8192-byte block (3997696 in use)
            fatal error: out of memory

            runtime stack:
            runtime.throw({0x1b2c3d?, 0x2000?})
            	/opt/hostedtoolcache/go/1.25.5/x64/src/runtime/panic.go:1094 +0x34
            runtime.(*mcache).refill(0x7f0a, 0x2)
            	/opt/hostedtoolcache/go/1.25.5/x64/src/runtime/mcache.go:183 +0x1a8

            goroutine 77 gp=0xc000602a80 m=4 mp=0xc000100808 [running]:
            runtime.systemstack_switch()
            	/opt/hostedtoolcache/go/1.25.5/x64/src/runtime/asm_arm64.s:201 +0x8
            github.com/metacubex/mihomo/component/resource.(*Fetcher[...]).Update(0xc0001c0000)
            	/home/runner/go/pkg/mod/github.com/metacubex/mihomo@v1.19.17/component/resource/fetcher.go:97 +0x60
            ...additional frames elided...
        """.trimIndent()
        val crash = GoCrashParser.parse(text).single()
        assertEquals("fatal error", crash.type)
        assertEquals("out of memory", crash.value)
        assertEquals(
            listOf(
                "github.com/metacubex/mihomo/component/resource.(*Fetcher[...]).Update",
                "runtime.systemstack_switch",
            ),
            crash.frames.map { it.function },
        )
        assertFalse(crash.frames.last().inApp)
        assertTrue(crash.frames.first().inApp)
        assertTrue(crash.raw.startsWith("runtime: out of memory"))
    }

    @Test
    fun `reads a signal raised in cgo`() {
        val text = """
            SIGABRT: abort
            PC=0x7b1c2d3e4f m=6 sigcode=18446744073709551610
            signal arrived during cgo execution

            goroutine 23 gp=0xc000503500 m=6 mp=0xc000580008 [syscall]:
            runtime.cgocall(0x7a0b1c, 0xc0000a1d48)
            	/opt/hostedtoolcache/go/1.25.5/x64/src/runtime/cgocall.go:167 +0x44 fp=0xc0000a1d10 sp=0xc0000a1cf0 pc=0x7a1b2c
        """.trimIndent()
        val crash = GoCrashParser.parse(text).single()
        assertEquals("SIGABRT", crash.type)
        assertEquals("abort", crash.value)
        assertEquals("SIGABRT", crash.signal)
        // A file line with extra fields still names a file and a line.
        assertEquals(167, crash.frames.single().line)
    }

    @Test
    fun `splits crashes appended one after another`() {
        val text = nilPanic + "\n\n" + """
            fatal error: concurrent map writes

            goroutine 9 [running]:
            github.com/metacubex/mihomo/tunnel.UpdateProxies(0xc0002)
            	/home/runner/go/pkg/mod/github.com/metacubex/mihomo@v1.19.17/tunnel/tunnel.go:120 +0x54
        """.trimIndent()
        val crashes = GoCrashParser.parse(text)
        assertEquals(listOf("panic", "fatal error"), crashes.map { it.type })
        assertEquals("concurrent map writes", crashes[1].value)
        assertEquals(1, crashes[1].frames.size)
    }

    @Test
    fun `reading a tail skips the end of a crash whose start was cut`() {
        val tail = nilPanic.substringAfter("goroutine 812 [running]:\n") + "\n\n" +
            "fatal error: concurrent map writes\n\ngoroutine 9 [running]:\nmain.f()\n\t/src/main.go:3 +0x1\n"
        val crashes = GoCrashParser.parse(tail, cutAtStart = true)
        assertEquals(listOf("fatal error"), crashes.map { it.type })
        assertEquals(listOf("main.f"), crashes.single().frames.map { it.function })
    }

    @Test
    fun `finds nothing in an empty or foreign file`() {
        assertTrue(GoCrashParser.parse("").isEmpty())
        assertTrue(GoCrashParser.parse("2026-12-10T12:00:00Z [INFO] [core] started\n").isEmpty())
    }

    @Test
    fun `cuts the raw text`() {
        val long = "panic: boom\n\ngoroutine 1 [running]:\n" +
            "main.f()\n\t/src/main.go:1 +0x1\n".repeat(5000)
        assertEquals(GoCrashParser.MAX_RAW, GoCrashParser.parse(long).single().raw.length)
    }
}
