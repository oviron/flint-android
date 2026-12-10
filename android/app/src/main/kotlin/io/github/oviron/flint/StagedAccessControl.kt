package io.github.oviron.flint

import com.google.gson.JsonParseException
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.models.SharedState
import io.github.oviron.flint.service.models.AccessControlProps

// [state] with the per-app set a network rule staged for its profile. The
// saved shared state carries the last applied profile's set; a headless start
// of another profile must tunnel that profile's apps. Without a staged set, or
// with one that does not read, [state] stays as it is.
internal fun withStagedAccessControl(state: SharedState, staged: String?): SharedState {
    val options = state.vpnOptions ?: return state
    if (staged == null) return state
    val acl = try {
        gson.fromJson(staged, AccessControlProps::class.java)
    } catch (_: JsonParseException) {
        null
    } ?: return state
    return state.copy(vpnOptions = options.copy(accessControlProps = acl))
}
