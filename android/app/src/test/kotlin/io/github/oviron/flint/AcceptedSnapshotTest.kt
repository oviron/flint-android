package io.github.oviron.flint

import io.github.oviron.flint.common.AccessControlMode
import io.github.oviron.flint.common.Disk
import io.github.oviron.flint.common.PendingConfig
import io.github.oviron.flint.common.SharedFiles
import io.github.oviron.flint.common.SyncedDisk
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
import org.junit.Test
import java.io.File
import kotlin.io.path.createTempDirectory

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
    fun `what older builds kept in the app's settings never stands in for the snapshot`() {
        val read = gson.fromJson("""{"profileId":7}""", AcceptedSnapshot::class.java)
        val partial = settings.withAccepted(read)

        assertNull(partial.setupParams)
        assertNull(partial.vpnOptions)
        // With none accepted, nothing is to run.
        val none = settings.withAccepted(null)
        assertNull(none.vpnOptions)
        assertEquals("Flint", none.currentProfileName)
        assertEquals("Stop", none.stopText)
    }

    // The power goes before the [at]th file step.
    private class LosingDisk(private val at: Int) : Disk {
        private var steps = 0

        private fun step() {
            if (++steps == at) throw IllegalStateException("power loss")
        }

        override fun write(target: File, fill: (File) -> Unit) = step().also { SyncedDisk.write(target, fill) }

        override fun rename(from: File, to: File) = step().also { SyncedDisk.rename(from, to) }

        override fun delete(file: File) = step().also { SyncedDisk.delete(file) }
    }

    private fun home(): File = createTempDirectory("start").toFile().apply {
        File(this, "config.yaml").writeText("mixed-port: 7890\n")
        File(this, "accepted.json").writeText(gson.toJson(accepted))
    }

    private fun settingsOf(dir: File): () -> SharedState = {
        settings.withAccepted(gson.fromJson(PendingConfig(dir).readAccepted(), AcceptedSnapshot::class.java))
    }

    @Test
    fun `a start after a commit cut short runs the committed config with its own snapshot`() {
        val dir = home()
        val work = accepted.copy(profileId = 9, profileName = "Work", vpnOptions = options(apps("org.example.work")))
        try {
            // begin: recover, copy, journal, config; commit: journal, then the
            // power goes before the snapshot is written.
            PendingConfig(dir, LosingDisk(6)).apply {
                begin(1, gson.toJson(work)) { it.writeText("mixed-port: 7891\n") }
                commit(1)
            }
        } catch (_: IllegalStateException) {
            // Cut short.
        }
        assertEquals("Mobile", gson.fromJson(File(dir, "accepted.json").readText(), AcceptedSnapshot::class.java).profileName)

        // A turn of the coordinator settles what the crash left before it plans.
        PendingConfig(dir).recover()
        val plan = planStart(dir, null, { null }, settingsOf(dir))

        assertEquals("mixed-port: 7891\n", File(dir, "config.yaml").readText())
        assertEquals("Work", plan.state.currentProfileName)
        assertEquals(listOf("org.example.work"), plan.state.vpnOptions!!.accessControlProps.acceptList)
        dir.deleteRecursively()
    }

    @Test
    fun `a start reads its state once, and the app syncing another profile meanwhile changes nothing of it`() {
        val dir = home()
        var reads = 0
        var shared = settings.withAccepted(accepted)
        val plan = planStart(dir, null, { null }) { reads++; shared }
        val options = plan.state.vpnOptions

        // The app, opened meanwhile, syncs another profile's state.
        shared = shared.copy(currentProfileName = "Work", vpnOptions = options(apps("org.example.work")))

        assertEquals(1, reads)
        assertEquals("Mobile", plan.state.currentProfileName)
        assertEquals(options, plan.state.vpnOptions)
        assertEquals(accepted.vpnOptions, plan.snapshot().vpnOptions)
        dir.deleteRecursively()
    }

    @Test
    fun `the tunnel is built on the port of the config the start applies`() {
        val dir = home()
        val bundle = ProfileBundle(dir = "9-2", accessControl = "", revision = 1900, name = "Work")
        SharedFiles.networkRulesBundleFile(dir, "9-2").apply { parentFile!!.mkdirs() }.writeText("mixed-port: 7999\n")

        val plan = planStart(dir, 9, { if (it == 9L) bundle else null }, settingsOf(dir))

        assertEquals(7999, plan.tunnelOptions()!!.port)
        dir.deleteRecursively()
    }

    @Test
    fun `a config applied while consent was up replaces the plan's options at establishment`() {
        val planned = options(apps("org.example.bank"))
        val accepted = options(apps("org.example.work"))

        assertEquals(planned, establishOptions(planned, 5, 5, doubt = null) { error("not read") })
        assertEquals(accepted, establishOptions(planned, 5, 6, doubt = null) { accepted })
    }

    @Test
    fun `no tunnel is established while an apply is in doubt, the plan's generation or not`() {
        val planned = options(apps("org.example.bank"))

        assertNull(establishOptions(planned, 5, 5, doubt = 6) { planned })
        assertNull(establishOptions(planned, 5, 6, doubt = 7) { planned })
    }

    @Test
    fun `a staged profile whose bundle went runs the saved config with its own settings`() {
        val dir = home()
        val plan = planStart(dir, 9, { null }, settingsOf(dir))

        assertEquals(Staged(), plan.staged)
        assertNull(plan.candidate)
        assertEquals("Mobile", plan.state.currentProfileName)
        dir.deleteRecursively()
    }

    @Test
    fun `a staged profile runs its bundle as the mirror names it now, on the bundle's port`() {
        val dir = home()
        val bundle = ProfileBundle(
            dir = "9-2",
            accessControl = """{"enable":true,"mode":"acceptSelected","acceptList":["org.example.work"]}""",
            revision = 1900,
            name = "Work",
        )
        SharedFiles.networkRulesBundleFile(dir, "9-2").apply { parentFile!!.mkdirs() }.writeText("mixed-port: 7999\n")

        val plan = planStart(dir, 9, { if (it == 9L) bundle else null }, settingsOf(dir))
        val next = plan.snapshot()

        assertEquals(bundle, plan.staged.bundle)
        assertEquals("Work", next.profileName)
        assertEquals(1900L, next.revision)
        // The port of the config it goes with, not the one accepted before.
        assertEquals(7999, next.vpnOptions!!.port)
        dir.deleteRecursively()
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
