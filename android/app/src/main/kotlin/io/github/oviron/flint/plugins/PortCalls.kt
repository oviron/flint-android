package io.github.oviron.flint.plugins

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel.Result
import io.github.oviron.flint.common.LocalPort
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

// Mirrored in lib/plugins/method_names.dart (AppMethod).
internal object PortMethod {
    const val PORT_USABLE = "portUsable"
    const val PORT_ANSWERS = "portAnswers"
}

// The app's checks of the core's local port (lib/core/port_gate.dart) are the
// LocalPort ones a start without the app makes (HeadlessStart), so the two
// cannot disagree: where the core binds, the tries, and whether it answers.
// Null for another call, or one without a port. Without "tries", LocalPort's own.
internal suspend fun checkPort(method: String, args: Map<*, *>): Boolean? {
    val port = (args["port"] as? Number)?.toInt() ?: return null
    val lan = args["lan"] == true
    val bindAddress = args["bindAddress"] as? String ?: "*"
    return when (method) {
        PortMethod.PORT_USABLE -> (args["tries"] as? Number)?.toInt()
            ?.let { LocalPort.usable(port, lan, tries = it, bindAddress = bindAddress) }
            ?: LocalPort.usable(port, lan, bindAddress = bindAddress)
        PortMethod.PORT_ANSWERS -> LocalPort.answers(port, lan, bindAddress)
        else -> null
    }
}

// Off the main thread: the tries take up to 1.2 s, an answer up to 1 s.
fun handlePortCall(scope: CoroutineScope, call: MethodCall, result: Result): Boolean {
    if (call.method != PortMethod.PORT_USABLE && call.method != PortMethod.PORT_ANSWERS) return false
    val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
    scope.launch {
        val answer = withContext(Dispatchers.IO) { checkPort(call.method, args) }
        withContext(Dispatchers.Main) { result.success(answer) }
    }
    return true
}
