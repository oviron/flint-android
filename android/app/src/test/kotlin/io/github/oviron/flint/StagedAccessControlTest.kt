package io.github.oviron.flint

import io.github.oviron.flint.common.AccessControlMode
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.networkrules.NetworkDecision
import io.github.oviron.flint.common.networkrules.NetworkResolution
import io.github.oviron.flint.common.networkrules.ProfileBundle
import io.github.oviron.flint.models.SetupParams
import io.github.oviron.flint.models.SharedState
import io.github.oviron.flint.service.models.AccessControlProps
import io.github.oviron.flint.service.models.VpnOptions
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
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
        currentProfileName = "Home",
        setupParams = SetupParams(testUrl = "https://example.invalid", selectedMap = mapOf("VPN" to "home")),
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

        val acl = withStaged(saved, Staged(accessControl = staged)).vpnOptions!!.accessControlProps

        assertEquals(AccessControlMode.ACCEPT_SELECTED, acl.mode)
        assertEquals(listOf("org.example.bank"), acl.acceptList)
    }

    @Test
    fun `the staged profile's name and proxy picks are what a restore rebuilds`() {
        val next = withStaged(saved, Staged(profileName = "Mobile", selectedMap = mapOf("VPN" to "mobile")))

        assertEquals("Mobile", next.currentProfileName)
        assertEquals(mapOf("VPN" to "mobile"), next.setupParams!!.selectedMap)
        assertEquals("https://example.invalid", next.setupParams!!.testUrl)
    }

    @Test
    fun `a state the app syncs while a start without it sets up keeps what was staged`() {
        val staged = Staged(
            selectedMap = mapOf("VPN" to "mobile"),
            accessControl = """{"enable":true,"mode":"acceptSelected","acceptList":["org.example.bank"],"rejectList":[]}""",
        )
        // The app opens meanwhile and sends the state of the profile it shows.
        val synced = saved.copy(setupParams = saved.setupParams!!.copy(selectedMap = mapOf("VPN" to "app")))

        val next = withStaged(synced, staged)

        assertEquals(mapOf("VPN" to "mobile"), next.setupParams!!.selectedMap)
        assertEquals(listOf("org.example.bank"), next.vpnOptions!!.accessControlProps.acceptList)
    }

    @Test
    fun `taking the staged start leaves nothing for the next one`() {
        StagedStart.stage(Staged(profileId = 7, profileName = "Mobile"))

        assertEquals(7L, StagedStart.take().profileId)
        assertEquals(Staged(), StagedStart.take())
    }

    @Test
    fun `nothing staged leaves the saved state`() {
        assertSame(saved, withStaged(saved, Staged()))
    }

    @Test
    fun `a staged set that does not read leaves the saved state`() {
        assertSame(saved, withStaged(saved, Staged(accessControl = "{not json")))
    }

    private fun acl(mode: AccessControlMode, vararg apps: String, enable: Boolean = true) = AccessControlProps(
        enable = enable,
        mode = mode,
        acceptList = if (mode == AccessControlMode.ACCEPT_SELECTED) apps.toList() else listOf("org.example.unused"),
        rejectList = if (mode == AccessControlMode.REJECT_SELECTED) apps.toList() else listOf("org.example.unused"),
    )

    @Test
    fun `the same apps in another order are the same tunnel`() {
        assertTrue(
            sameTunnelApps(
                acl(AccessControlMode.ACCEPT_SELECTED, "a", "b"),
                acl(AccessControlMode.ACCEPT_SELECTED, "b", "a"),
            ),
        )
    }

    @Test
    fun `another mode or other apps need a new tunnel`() {
        assertFalse(
            sameTunnelApps(
                acl(AccessControlMode.ACCEPT_SELECTED, "a"),
                acl(AccessControlMode.REJECT_SELECTED, "a"),
            ),
        )
        assertFalse(
            sameTunnelApps(
                acl(AccessControlMode.REJECT_SELECTED, "a"),
                acl(AccessControlMode.REJECT_SELECTED, "a", "b"),
            ),
        )
    }

    @Test
    fun `every app and a list are not the same tunnel, two offs are`() {
        val off = acl(AccessControlMode.ACCEPT_SELECTED, "a", enable = false)
        assertFalse(sameTunnelApps(off, acl(AccessControlMode.ACCEPT_SELECTED, "a")))
        assertTrue(sameTunnelApps(off, acl(AccessControlMode.REJECT_SELECTED, "z", enable = false)))
    }

    @Test
    fun `a tunnel whose set is not known is not taken for the same`() {
        assertFalse(sameTunnelApps(null, acl(AccessControlMode.ACCEPT_SELECTED, "a")))
    }

    @Test
    fun `a staged profile without its baked config runs none of its settings`() {
        val dir = kotlin.io.path.createTempDirectory("staged").toFile()
        try {
            val bundle = ProfileBundle(dir = "7-1", accessControl = """{"enable":false}""")
            assertTrue(Staged().hasConfig(dir))
            assertFalse(Staged(profileId = 7).hasConfig(dir))
            assertFalse(Staged(profileId = 7, bundle = bundle).hasConfig(dir))
            SharedFiles.networkRulesBundleFile(dir, "7-1").apply { parentFile!!.mkdirs() }.writeText("mode: rule")
            assertTrue(Staged(profileId = 7, bundle = bundle).hasConfig(dir))
            // A config left by another bundle of the profile is not this one's.
            assertFalse(Staged(profileId = 7, bundle = bundle.copy(dir = "7-2")).hasConfig(dir))
        } finally {
            dir.deleteRecursively()
        }
    }

    @Test
    fun `only a decision that disagrees stops a tunnel rebuild`() {
        fun res(decision: NetworkDecision, profileId: Long?) = NetworkResolution(decision, profileId, emptyMap(), null)
        assertFalse(supersedesRebuild(null, 7))
        assertFalse(supersedesRebuild(res(NetworkDecision.LEAVE_AS_IS, null), 7))
        assertFalse(supersedesRebuild(res(NetworkDecision.START, 7), 7))
        assertTrue(supersedesRebuild(res(NetworkDecision.STOP, null), 7))
        assertTrue(supersedesRebuild(res(NetworkDecision.START, 8), 7))
    }

    // A network rule switching profiles while the VPN runs builds the tunnel
    // again only when the new profile puts other apps in it.
    @Test
    fun `a switch needs a new tunnel only for other apps`() {
        val same = gson.toJson(lastProfile.copy(rejectList = lastProfile.rejectList.reversed()))
        val other = gson.toJson(lastProfile.copy(rejectList = listOf("org.example.bank")))
        val cases = listOf(
            Triple(lastProfile, same, false),
            Triple(lastProfile, other, true),
            // Nothing known of the new profile's apps: the tunnel stays.
            Triple(lastProfile, null, false),
            Triple(lastProfile, "not json {", false),
            // Nothing known of the running tunnel's apps: build it with the known ones.
            Triple(null, other, true),
        )
        for ((running, staged, needed) in cases) {
            assertEquals("$running / $staged", needed, needsNewTunnel(running, staged))
        }
    }
}
