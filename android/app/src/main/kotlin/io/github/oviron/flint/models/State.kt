package io.github.oviron.flint.models

import io.github.oviron.flint.service.models.VpnOptions
import com.google.gson.annotations.SerializedName

data class SharedState(
    val startTip: String = "Starting VPN…",
    val stopTip: String = "Stopping VPN…",
    val currentProfileName: String = "Flint",
    val stopText: String = "Stop",
    val quickTileCollapsePanel: Boolean = true,
    val locale: String? = null,
    val vpnOptions: VpnOptions? = null,
    val setupParams: SetupParams? = null,
    val allowLan: Boolean = false,
    val portTakenTip: String = "",
    val geoSeedFailedTip: String = "",
    val liveUpdate: Boolean = false,
)

data class SetupParams(
    @SerializedName("test-url")
    val testUrl: String,
    @SerializedName("selected-map")
    val selectedMap: Map<String, String>,
)
