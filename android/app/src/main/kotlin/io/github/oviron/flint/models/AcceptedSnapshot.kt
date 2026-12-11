package io.github.oviron.flint.models

import io.github.oviron.flint.common.corePortAt
import io.github.oviron.flint.service.models.VpnOptions

// What was accepted with config.yaml (PendingConfig's accepted.json): the
// profile and its revision, its name and proxy picks, and the VPN options with
// its app set. Written whole by the app's apply (lib/common/accepted.dart) or
// by a switch without the app once the core takes the config, and read whole
// by a start without the app. Nullable throughout: Gson fills a missing field
// with null whatever the type says.
data class AcceptedSnapshot(
    val profileId: Long? = null,
    val revision: Long? = null,
    val profileName: String? = null,
    val selectedMap: Map<String, String>? = null,
    val testUrl: String? = null,
    val vpnOptions: VpnOptions? = null,
)

// The state a start without the app runs: the app's own settings (the texts,
// the tile, the language), with the profile, picks and options of what was
// accepted, and only those: nothing the app's settings carried of them in
// older builds stands in for them. With none accepted, nothing is to run.
fun SharedState.withAccepted(accepted: AcceptedSnapshot?): SharedState = copy(
    currentProfileName = accepted?.profileName ?: SharedState().currentProfileName,
    setupParams = accepted?.testUrl?.let { SetupParams(testUrl = it, selectedMap = accepted.selectedMap.orEmpty()) },
    vpnOptions = accepted?.vpnOptions,
)

// What a switch without the app accepts for [profileId] baked at [revision]:
// this state's name, picks and options, the staged profile's already
// (withStaged).
fun SharedState.acceptedAs(profileId: Long?, revision: Long?) = AcceptedSnapshot(
    profileId = profileId,
    revision = revision,
    profileName = currentProfileName,
    selectedMap = setupParams?.selectedMap,
    testUrl = setupParams?.testUrl,
    vpnOptions = vpnOptions,
)

// This snapshot with the port of the config it goes with ([yaml]): the port
// has one source, the config the core loads, also when the config was baked
// before a change of the setting.
fun AcceptedSnapshot.onPortOf(yaml: String?): AcceptedSnapshot {
    val options = vpnOptions ?: return this
    if (yaml == null) return this
    return copy(vpnOptions = options.copy(port = corePortAt(yaml, options.port).port))
}
