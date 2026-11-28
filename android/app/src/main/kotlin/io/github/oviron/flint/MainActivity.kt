package io.github.oviron.flint

import android.os.Bundle
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.plugins.AppPlugin
import io.github.oviron.flint.plugins.LibraryPlugin
import io.github.oviron.flint.plugins.NetworkRulesPlugin
import io.github.oviron.flint.plugins.ServicePlugin
import io.github.oviron.flint.plugins.TilePlugin
import io.github.oviron.flint.plugins.TransferPlugin
import io.github.oviron.flint.plugins.UpdatePlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

class MainActivity : FlutterActivity(),
    CoroutineScope by CoroutineScope(SupervisorJob() + Dispatchers.Default) {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        AppIconHelper.applyTaskIcon(this, isPirateIconEnabled())
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(AppPlugin())
        flutterEngine.plugins.add(ServicePlugin())
        flutterEngine.plugins.add(TilePlugin())
        flutterEngine.plugins.add(NetworkRulesPlugin())
        flutterEngine.plugins.add(LibraryPlugin())
        flutterEngine.plugins.add(TransferPlugin())
        flutterEngine.plugins.add(UpdatePlugin())
        State.flutterEngine = flutterEngine
    }

    override fun onDestroy() {
        GlobalState.launch {
            Service.setEventListener(null)
        }
        State.flutterEngine = null
        super.onDestroy()
    }
}
