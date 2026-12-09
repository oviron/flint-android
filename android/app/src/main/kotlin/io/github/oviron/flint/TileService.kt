package io.github.oviron.flint

import android.annotation.SuppressLint
import android.content.ComponentName
import android.graphics.drawable.Icon
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.QuickAction
import io.github.oviron.flint.common.isPirateIconEnabled
import io.github.oviron.flint.common.quickIntent
import io.github.oviron.flint.common.tileSubtitle
import io.github.oviron.flint.common.toPendingIntent
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

class TileService : TileService() {
    private var scope: CoroutineScope? = null
    private fun updateTile(runState: RunState) {
        if (qsTile != null) {
            qsTile.icon = Icon.createWithResource(
                this,
                AppIconHelper.statusIconRes(isPirateIconEnabled()),
            )
            qsTile.state = when (runState) {
                RunState.START -> Tile.STATE_ACTIVE
                RunState.PENDING -> Tile.STATE_UNAVAILABLE
                RunState.STOP -> Tile.STATE_INACTIVE
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                qsTile.subtitle = tileSubtitle(
                    State.sharedState.currentProfileName,
                    isRunning = runState == RunState.START,
                )
            }
            qsTile.updateTile()
        }
    }

    override fun onTileAdded() {
        super.onTileAdded()
        updateTile(State.runStateFlow.value)
    }

    override fun onStartListening() {
        super.onStartListening()
        scope?.cancel()
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
        scope?.launch {
            State.handleSyncState()
            State.runStateFlow.collect {
                updateTile(it)
            }
        }
    }

    // startActivityAndCollapse is the only API that closes the shade; skip it
    // when the user opted to leave the panel open.
    @SuppressLint("StartActivityAndCollapseDeprecated")
    private fun handleToggle() {
        if (!State.sharedState.quickTileCollapsePanel) {
            State.request { handleToggleAction(fromTile = true) }
            return
        }
        val intent = QuickAction.TOGGLE.quickIntent
        val pendingIntent = intent.toPendingIntent
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(pendingIntent)
        } else {
            @Suppress("DEPRECATION") startActivityAndCollapse(intent)
        }
    }

    override fun onClick() {
        super.onClick()
        handleToggle()
    }

    override fun onStopListening() {
        scope?.cancel()
        super.onStopListening()
    }

    companion object {
        // A tile that stopped listening mid-change would show «Unavailable»
        // until the shade opens again: have the system bind it for the state
        // the change ended in.
        fun refresh() {
            val app = GlobalState.application
            runCatching {
                android.service.quicksettings.TileService.requestListeningState(
                    app,
                    ComponentName(app, TileService::class.java),
                )
            }.onFailure { GlobalState.log("Tile refresh failed: $it") }
        }
    }
}
