package io.github.oviron.flint.models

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
// accepted in place of anything the app's settings still carry of them.
fun SharedState.withAccepted(accepted: AcceptedSnapshot): SharedState = copy(
    currentProfileName = accepted.profileName ?: currentProfileName,
    setupParams = accepted.testUrl?.let { SetupParams(testUrl = it, selectedMap = accepted.selectedMap.orEmpty()) }
        ?: setupParams,
    vpnOptions = accepted.vpnOptions ?: vpnOptions,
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
