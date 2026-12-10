package io.github.oviron.flint

import io.github.oviron.flint.common.AccessControlMode
import io.github.oviron.flint.common.gson
import io.github.oviron.flint.common.networkrules.ProfileBundle
import io.github.oviron.flint.models.AcceptedSnapshot
import io.github.oviron.flint.models.SetupParams
import io.github.oviron.flint.models.SharedState
import io.github.oviron.flint.models.acceptedAs
import io.github.oviron.flint.models.withAccepted
import io.github.oviron.flint.service.models.AccessControlProps
import io.github.oviron.flint.service.models.VpnOptions
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Test

// A start without the app runs what was accepted with config.yaml, whole: the
// app's settings never lend it another profile's apps, picks or name.
class AcceptedSnapshotTest {
    private fun apps(vararg packages: String) = AccessControlProps(
        enable = true,
        mode = AccessControlMode.ACCEPT_SELECTED,
        acceptList = packages.toList(),
        rejectList = emptyList(),
    )

    private fun options(apps: AccessControlProps, ipv6: Boolean = false) = VpnOptions(
        enable = true,
        port = 7890,
        ipv6 = ipv6,
        dnsHijacking = true,
        accessControlProps = apps,
        allowBypass = false,
        systemProxy = false,
        bypassDomain = emptyList(),
        stack = "mixed",
        routeAddress = emptyList(),
    )

    // What the app's settings still carry from builds that kept it there.
    private val settings = SharedState(
        currentProfileName = "Home",
        stopText = "Stop",
        setupParams = SetupParams(testUrl = "https://check.invalid", selectedMap = mapOf("VPN" to "home")),
        vpnOptions = options(apps("org.example.maps")),
    )

    private val accepted = AcceptedSnapshot(
        profileId = 7,
        revision = 1700,
        profileName = "Mobile",
        selectedMap = mapOf("VPN" to "mobile"),
        testUrl = "https://check.invalid",
        vpnOptions = options(apps("org.example.bank"), ipv6 = true),
    )

    @Test
    fun `the accepted profile, picks and options win over the app's settings`() {
        val state = settings.withAccepted(accepted)

        assertEquals("Mobile", state.currentProfileName)
        assertEquals(mapOf("VPN" to "mobile"), state.setupParams!!.selectedMap)
        assertEquals(listOf("org.example.bank"), state.vpnOptions!!.accessControlProps.acceptList)
        assertEquals(true, state.vpnOptions!!.ipv6)
        // The texts are the app's own.
        assertEquals("Stop", state.stopText)
    }

    @Test
    fun `a snapshot read from disk keeps what it does not name to the app`() {
        val read = gson.fromJson("""{"profileId":7}""", AcceptedSnapshot::class.java)
        val state = settings.withAccepted(read)

        assertNull(read.selectedMap)
        assertSame(settings.setupParams, state.setupParams)
        assertSame(settings.vpnOptions, state.vpnOptions)
    }

    @Test
    fun `a switch without the app accepts its bundle's apps with the options accepted last`() {
        val bundle = ProfileBundle(
            dir = "9-1",
            accessControl = """{"enable":true,"mode":"acceptSelected","acceptList":["org.example.work"]}""",
            revision = 1800,
            name = "Work",
            selectedMap = mapOf("VPN" to "work"),
        )
        val staged = Staged(9, bundle.selectedMap, bundle.name, bundle.accessControl, bundle)

        val next = withStaged(settings.withAccepted(accepted), staged).acceptedAs(9, bundle.revision)

        assertEquals(9L, next.profileId)
        assertEquals(1800L, next.revision)
        assertEquals("Work", next.profileName)
        assertEquals(mapOf("VPN" to "work"), next.selectedMap)
        assertEquals(listOf("org.example.work"), next.vpnOptions!!.accessControlProps.acceptList)
        assertEquals(true, next.vpnOptions!!.ipv6)
        assertEquals(next, gson.fromJson(gson.toJson(next), AcceptedSnapshot::class.java))
    }
}
