package io.github.oviron.flint.plugins

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.junit.Assert.assertEquals
import org.junit.Test

class TilePluginTest {
    // Dart only listens on this channel; a call it makes by mistake gets an
    // answer at once instead of a future that never completes.
    @Test
    fun `a call from Dart is answered as not implemented`() {
        val answers = mutableListOf<String>()
        TilePlugin().onMethodCall(
            MethodCall("anything", null),
            object : MethodChannel.Result {
                override fun success(result: Any?) {
                    answers += "success"
                }

                override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                    answers += "error"
                }

                override fun notImplemented() {
                    answers += "notImplemented"
                }
            },
        )
        assertEquals(listOf("notImplemented"), answers)
    }
}
