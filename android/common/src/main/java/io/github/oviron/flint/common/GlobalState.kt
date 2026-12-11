package io.github.oviron.flint.common


import android.app.Application
import kotlinx.coroutines.CoroutineExceptionHandler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob

// The process-wide scope: a supervisor, so one task that fails is logged and
// the rest go on, rather than the whole scope cancelled for good.
object GlobalState : CoroutineScope by CoroutineScope(
    SupervisorJob() + Dispatchers.Default + CoroutineExceptionHandler { _, e ->
        Logger.e("Flint", "Background task failed: $e")
    },
) {

    const val NOTIFICATION_CHANNEL = "Flint"

    const val NOTIFICATION_ID = 1

    val packageName: String
        get() = application.packageName

    val RECEIVE_BROADCASTS_PERMISSIONS: String
        get() = "${packageName}.permission.RECEIVE_BROADCASTS"

    // Set in Application.attachBaseContext, read from any thread after.
    @Volatile
    private var _application: Application? = null

    val application: Application
        get() = checkNotNull(_application) { "GlobalState.init has not run" }


    fun log(text: String) {
        Logger.d("Flint", text)
    }

    fun init(application: Application) {
        _application = application
    }
}
