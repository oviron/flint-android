package io.github.oviron.flint

import io.github.oviron.flint.common.AccessControlMode
import io.github.oviron.flint.models.SharedState
import io.github.oviron.flint.service.models.AccessControlProps
import io.github.oviron.flint.service.models.VpnOptions
import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Test

// A network rule that starts another profile without the app must tunnel that
// profile's apps, not those of the profile the saved state was written for.
class StagedAccessControlTest {
    private val lastProfile = AccessControlProps(
        enable = true,
        mode = AccessControlMode.REJECT_SELECTED,
        acceptList = emptyList(),
        rejectList = listOf("org.example.maps"),
    )

    private val saved = SharedState(
        vpnOptions = VpnOptions(
            enable = true,
            port = 7890,
            ipv6 = false,
            dnsHijacking = true,
            accessControlProps = lastProfile,
            allowBypass = false,
            systemProxy = false,
            bypassDomain = emptyList(),
            stack = "system",
            routeAddress = emptyList(),
        ),
    )

    @Test
    fun `the staged profile's apps replace the last profile's`() {
        val staged = """{"enable":true,"mode":"acceptSelected","acceptList":["org.example.bank"],"rejectList":[]}"""

        val acl = withStagedAccessControl(saved, staged).vpnOptions!!.accessControlProps

        assertEquals(AccessControlMode.ACCEPT_SELECTED, acl.mode)
        assertEquals(listOf("org.example.bank"), acl.acceptList)
    }

    @Test
    fun `nothing staged leaves the saved state`() {
        assertSame(saved, withStagedAccessControl(saved, null))
    }

    @Test
    fun `a staged set that does not read leaves the saved state`() {
        assertSame(saved, withStagedAccessControl(saved, "{not json"))
    }
}
