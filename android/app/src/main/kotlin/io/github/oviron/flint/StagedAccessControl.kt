package io.github.oviron.flint

import com.google.gson.JsonParseException
import io.github.oviron.flint.common.AccessControlMode
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.networkrules.NetworkDecision
import io.github.oviron.flint.common.networkrules.NetworkResolution
import io.github.oviron.flint.common.networkrules.ProfileBundle
import io.github.oviron.flint.models.AcceptedSnapshot
import io.github.oviron.flint.models.SharedState
import io.github.oviron.flint.models.acceptedAs
import io.github.oviron.flint.models.onPortOf
import io.github.oviron.flint.service.models.AccessControlProps
import io.github.oviron.flint.service.models.VpnOptions
import java.io.File

// [state] with what a network rule staged for its profile: the name, the
// proxy selections and the per-app set. The saved shared state carries the
// last applied profile's; a headless start of another profile must run and
// tunnel that profile's, and a restore after it must rebuild the same. An app
// set that does not read leaves the saved one.
internal fun withStaged(state: SharedState, staged: Staged): SharedState {
    var next = staged.profileName?.let { state.copy(currentProfileName = it) } ?: state
    staged.selectedMap?.let { selected ->
        next.setupParams?.let { next = next.copy(setupParams = it.copy(selectedMap = selected)) }
    }
    val options = next.vpnOptions ?: return next
    val acl = parseAccessControl(staged.accessControl) ?: return next
    return next.copy(vpnOptions = options.copy(accessControlProps = acl))
}

internal fun parseAccessControl(json: String?): AccessControlProps? = json?.let {
    try {
        gson.fromJson(it, AccessControlProps::class.java)
    } catch (_: JsonParseException) {
        null
    }
}

// Whether two sets put the same apps in the tunnel: an off set is every app,
// and only the list of the mode in use counts, in any order. Mirrors Dart's
// AccessControlProps.sameTunnelApps.
internal fun sameTunnelApps(a: AccessControlProps?, b: AccessControlProps?): Boolean {
    if (a == null || b == null) return a == b
    if (!a.enable || !b.enable) return a.enable == b.enable
    if (a.mode != b.mode) return false
    return when (a.mode) {
        AccessControlMode.ACCEPT_SELECTED -> a.acceptList.toSet() == b.acceptList.toSet()
        AccessControlMode.REJECT_SELECTED -> a.rejectList.toSet() == b.rejectList.toSet()
    }
}

// Whether a tunnel built with [running]'s apps must be built again for the
// apps [staged] puts in it. An unknown staged set changes nothing: the tunnel
// stays as it is.
internal fun needsNewTunnel(running: AccessControlProps?, staged: String?): Boolean {
    val target = parseAccessControl(staged) ?: return false
    return !sameTunnelApps(running, target)
}

// What a network rule staged for one start without the app.
data class Staged(
    // The profile whose baked config the start applies; it becomes config.yaml
    // and the applied profile only once the core takes it.
    val profileId: Long? = null,
    val selectedMap: Map<String, String>? = null,
    val profileName: String? = null,
    // The profile's per-app set, AccessControlProps JSON from its bundle.
    val accessControl: String? = null,
    // The bundle the config and the settings above come from, together.
    val bundle: ProfileBundle? = null,
) {
    // The bundle's baked config, null when there is none to start with.
    fun config(filesDir: File): File? =
        bundle?.let { SharedFiles.networkRulesBundleFile(filesDir, it.dir) }?.takeIf { it.isFile }

    // A staged profile whose baked config is gone runs nothing of its own, so
    // none of its settings go with the config that does run.
    fun hasConfig(filesDir: File): Boolean = profileId == null || config(filesDir) != null

    companion object {
        fun of(profileId: Long, resolution: NetworkResolution) = Staged(
            profileId = profileId,
            selectedMap = resolution.selectedMap,
            profileName = resolution.profileName,
            accessControl = resolution.accessControl,
            bundle = resolution.bundle,
        )

        fun of(profileId: Long, bundle: ProfileBundle) =
            Staged(profileId, bundle.selectedMap, bundle.name, bundle.accessControl, bundle)
    }
}

// What a start or a switch without the app runs, decided once: the staged
// profile's bundle, its config, and the state with the bundle's settings over
// the accepted snapshot. The core's picks, the snapshot, the consent and the
// tunnel all come from this one plan, never from State.sharedState read again
// later: the app may sync another profile's state over it meanwhile.
internal data class StartPlan(val staged: Staged, val state: SharedState, val candidate: File?) {
    // What is accepted with [candidate] once the core takes it, the port the
    // candidate's own.
    fun snapshot(): AcceptedSnapshot =
        state.acceptedAs(staged.profileId, staged.bundle?.revision).onPortOf(candidate?.readText())

    // What the tunnel is built with: the snapshot's options, so the port is the
    // one of the config the core takes, not the one accepted before.
    fun tunnelOptions(): VpnOptions? = snapshot().vpnOptions
}

// The options a start without the app establishes its tunnel with, decided
// within a turn of the coordinator just before it does: the [planned] ones
// while the accepted config is still the [plannedGeneration] the start applied;
// the accepted ones ([accepted]) once another apply (the app's, while Android's
// consent was up) replaced it, as the core runs that one now. None while an
// apply is in [doubt] (its answer and the fence after it lost): the core may
// run a config whose app set and port the tunnel would not have.
internal fun establishOptions(
    planned: VpnOptions?,
    plannedGeneration: Long,
    acceptedGeneration: Long,
    doubt: Long?,
    accepted: () -> VpnOptions?,
): VpnOptions? = when {
    doubt != null -> null
    acceptedGeneration == plannedGeneration -> planned
    else -> accepted()
}

// Decided within a turn of the coordinator, which has settled what a crash
// left, so the snapshot read ([settings], once) is the one config.yaml goes
// with. The bundle of [profileId] is looked up now ([bundleOf], the mirror the
// app writes, whose bundles are pruned in a turn too), never one read before
// the turn: a profile without a bundle any more runs nothing of its own, and
// the saved config runs with its own settings.
internal fun planStart(
    filesDir: File,
    profileId: Long?,
    bundleOf: (Long) -> ProfileBundle?,
    settings: () -> SharedState,
): StartPlan {
    val staged = profileId?.let { id -> bundleOf(id)?.let { Staged.of(id, it) } }
        ?.takeIf { it.hasConfig(filesDir) } ?: Staged()
    return StartPlan(staged, withStaged(settings(), staged), staged.config(filesDir))
}

// Whether [latest], a decision acted on while a tunnel stopped to be rebuilt
// for [profileId], says otherwise: the VPN off, or another profile. One that
// leaves the VPN as it is does not.
internal fun supersedesRebuild(latest: NetworkResolution?, profileId: Long): Boolean = latest != null &&
    (latest.decision == NetworkDecision.STOP || (latest.profileId != null && latest.profileId != profileId))

// The next start without the app brings up the staged profile, not the last
// one. A start takes all of it at once; a start that does not happen, or a
// stop, drops it.
object StagedStart {
    private var staged = Staged()

    @Synchronized
    fun stage(next: Staged) {
        staged = next
    }

    @Synchronized
    fun take(): Staged = staged.also { staged = Staged() }

    @Synchronized
    fun clear() {
        staged = Staged()
    }
}
