package io.github.oviron.flint

import android.app.ActivityManager
import android.graphics.Bitmap
import android.os.Bundle
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.plugins.AppPlugin
import io.github.oviron.flint.plugins.FilePlugin
import io.github.oviron.flint.plugins.LibraryPlugin
import io.github.oviron.flint.plugins.NetworkRulesPlugin
import io.github.oviron.flint.plugins.QrScannerPlugin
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

    private var lastTaskDescription: ActivityManager.TaskDescription? = null
    private var cachedPirateIcon: Boolean? = null
    private var cachedTaskIcon: Bitmap? = null

    private fun taskIconBitmap(pirate: Boolean): Bitmap? {
        if (cachedPirateIcon != pirate || cachedTaskIcon == null) {
            cachedPirateIcon = pirate
            cachedTaskIcon = AppIconHelper.renderLauncherIconBitmap(this, pirate)
        }
        return cachedTaskIcon
    }

    fun refreshTaskIcon(pirate: Boolean) {
        val desc = AppIconHelper.withTaskIcon(lastTaskDescription, taskIconBitmap(pirate)) ?: return
        runCatching { super.setTaskDescription(desc) }
    }

    override fun setTaskDescription(taskDescription: ActivityManager.TaskDescription?) {
        val pirate = cachedPirateIcon ?: isPirateIconEnabled()
        val bitmap = taskIconBitmap(pirate)
        @Suppress("DEPRECATION")
        if (bitmap == null || taskDescription?.icon === bitmap) {
            super.setTaskDescription(taskDescription)
            return
        }
        lastTaskDescription = taskDescription
        val enriched = AppIconHelper.withTaskIcon(taskDescription, bitmap)
        super.setTaskDescription(enriched ?: taskDescription)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        refreshTaskIcon(isPirateIconEnabled())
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
        flutterEngine.plugins.add(FilePlugin())
        flutterEngine.plugins.add(QrScannerPlugin())
        State.flutterEngine = flutterEngine
    }

    override fun onDestroy() {
        GlobalState.launch {
            Service.setEventListener(null)
        }
        State.flutterEngine = null
        cachedTaskIcon = null
        cachedPirateIcon = null
        lastTaskDescription = null
        super.onDestroy()
    }
}
