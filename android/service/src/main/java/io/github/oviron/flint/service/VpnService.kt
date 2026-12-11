package io.github.oviron.flint.service

import android.content.Intent
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.ProxyInfo
import android.os.Binder
import android.os.IBinder
import android.os.ParcelFileDescriptor
import android.os.Process
import android.os.UserManager
import androidx.core.content.getSystemService
import io.github.oviron.flint.common.AccessControlMode
import io.github.oviron.flint.common.GlobalState
import io.github.oviron.flint.common.Logger
import io.github.oviron.flint.common.modules.moduleLoader
import io.github.oviron.flint.service.models.VpnOptions
import io.github.oviron.flint.service.models.CIDR
import io.github.oviron.flint.service.models.toCIDR
import io.github.oviron.flint.service.modules.NetworkObserveModule
import io.github.oviron.flint.service.modules.NotificationModule
import io.github.oviron.flint.service.modules.WakeLockModule
import io.github.oviron.libmihomo.Clash
import io.github.oviron.libmihomo.TunInterface
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import java.net.Inet4Address
import java.net.Inet6Address
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.URL
import android.net.VpnService as SystemVpnService

class VpnService : SystemVpnService(), IBaseService,
    CoroutineScope by CoroutineScope(SupervisorJob() + Dispatchers.Default) {

    private val loader = moduleLoader {
        install(NetworkObserveModule(this@VpnService))
        install(NotificationModule(this@VpnService))
        install(WakeLockModule(this@VpnService))
    }

    override fun onCreate() {
        super.onCreate()
        LibraryLoader.load(this)
        handleCreate()
    }

    // Another VPN app took over, or the person hit Disconnect in the system VPN
    // dialog. The platform's binder (onBind) calls this; the default only stops
    // the service, leaving the tunnel and the app to be told.
    override fun onRevoke() {
        GlobalState.log("VPN revoked by the system, stopping")
        revoke()
    }

    override fun onDestroy() {
        loader.cancel()
        handleDestroy()
        super.onDestroy()
    }

    private val connectivity by lazy {
        getSystemService<ConnectivityManager>()
    }
    private fun resolverProcess(
        protocol: Int,
        source: InetSocketAddress,
        target: InetSocketAddress,
    ): String {
        val nextUid = connectivity?.getConnectionOwnerUid(protocol, source, target) ?: -1
        if (nextUid == -1) {
            return ""
        }
        // Emit "uid\npackage" so the core revives metadata.Uid rule matching.
        // firstOrNull guards the empty getPackagesForUid array of Android 11+.
        // Asked each time, not cached: the core calls from many threads, and a uid
        // freed by an uninstall may go to another app while the tunnel runs.
        val packageName = runCatching {
            packageManager?.getPackagesForUid(nextUid)?.firstOrNull() ?: ""
        }.getOrDefault("")
        return "$nextUid\n$packageName"
    }

    private fun parseInetSocketAddress(address: String): InetSocketAddress {
        val url = URL("https://$address")
        return InetSocketAddress(InetAddress.getByName(url.host), url.port)
    }

    private val tunBridge = object : TunInterface {
        override fun protect(fd: Int) {
            this@VpnService.protect(fd)
        }

        override fun resolverProcess(
            protocol: Int,
            source: String,
            target: String,
            uid: Int,
        ): String = resolverProcess(
            protocol,
            parseInetSocketAddress(source),
            parseInetSocketAddress(target),
        )
    }

    val VpnOptions.address
        get(): String = buildString {
            append(IPV4_ADDRESS)
            if (ipv6) {
                append(",")
                append(IPV6_ADDRESS)
            }
        }

    val VpnOptions.dns
        get(): String {
            if (dnsHijacking) {
                return NET_ANY
            }
            return buildString {
                append(DNS)
                if (ipv6) {
                    append(",")
                    append(DNS6)
                }
            }
        }

    private val binder = LocalBinder()

    @Volatile
    override var destroyed = false

    override val gate = RunGate()

    inner class LocalBinder : Binder() {
        fun getService(): VpnService = this@VpnService
    }

    // The system binds with SERVICE_INTERFACE and revokes the VPN through the
    // binder it got (LAST_CALL_TRANSACTION); only the platform's own binder turns
    // that into onRevoke. RemoteService binds without the action and gets ours.
    override fun onBind(intent: Intent): IBinder? =
        if (isSystemVpnBind(intent.action)) super.onBind(intent) else binder

    @Suppress(
        "LongMethod",
        "CyclomaticComplexMethod",
        "CognitiveComplexMethod",
        "NestedBlockDepth",
    )
    private suspend fun handleStart(options: VpnOptions, run: Long) {
        val tunnel = with(Builder()) {
            val cidr = IPV4_ADDRESS.toCIDR()
            addAddress(cidr.address, cidr.prefixLength)
            Logger.d(
                "addAddress", "address: ${cidr.address} prefixLength:${cidr.prefixLength}"
            )
            val routes = userRoutes(options.routeAddress, options.ipv6)
            addRoutes(routes.filter { it.address is Inet4Address }, NET_ANY)
            if (options.ipv6) {
                try {
                    val cidr = IPV6_ADDRESS.toCIDR()
                    Logger.d(
                        "addAddress6", "address: ${cidr.address} prefixLength:${cidr.prefixLength}"
                    )
                    addAddress(cidr.address, cidr.prefixLength)
                } catch (_: Exception) {
                    Logger.d(
                        "addAddress6", "IPv6 is not supported."
                    )
                }
                addRoutes(routes.filter { it.address is Inet6Address }, NET_ANY6)
            }
            addDnsServer(DNS)
            if (options.ipv6) {
                addDnsServer(DNS6)
            }
            setMtu(options.mtu)
            options.accessControlProps.let { accessControl ->
                if (accessControl.enable) {
                    when (accessControl.mode) {
                        AccessControlMode.ACCEPT_SELECTED -> {
                            // A profile shared across devices may list apps absent
                            // on this one; an unhandled NameNotFoundException here
                            // aborts the whole builder before establish() -> dead tunnel.
                            (accessControl.acceptList + packageName).forEach { pkg ->
                                try {
                                    addAllowedApplication(pkg)
                                } catch (_: PackageManager.NameNotFoundException) {
                                    GlobalState.log("VPN allow-list: skipping not-installed app $pkg")
                                }
                            }
                        }

                        AccessControlMode.REJECT_SELECTED -> {
                            (accessControl.rejectList - packageName).forEach { pkg ->
                                try {
                                    addDisallowedApplication(pkg)
                                } catch (_: PackageManager.NameNotFoundException) {
                                    GlobalState.log("VPN deny-list: skipping not-installed app $pkg")
                                }
                            }
                        }
                    }
                }
            }
            setSession("Flint")
            setBlocking(false)
            setMetered(false)
            if (options.allowBypass) {
                allowBypass()
            }
            if (options.systemProxy) {
                if (hasOtherUserProfiles()) {
                    GlobalState.log("Skip http proxy: other user profiles cannot reach loopback")
                } else {
                    GlobalState.log("Open http proxy")
                    setHttpProxy(
                        ProxyInfo.buildDirectProxy(
                            "127.0.0.1", options.port, options.bypassDomain
                        )
                    )
                }
            }
            establishWithRetry()
        }
        // Under the gate: a revoke that came while establish() waited ends the
        // start here, and one that comes now waits until the core holds the tunnel.
        val error = gate.whileOpen(run) {
            Clash.startTUN(
                fd = tunnel.detachFd(),
                cb = tunBridge,
                device = "Flint",
                stack = options.stack,
                address = options.address,
                dns = options.dns,
                mtu = options.mtu,
            ).orEmpty() // null from the core is a tunnel that started
        }
        if (error == null) {
            tunnel.close()
            throw revokedDuringStart()
        }
        // The core answers why it could not start the tunnel; the service then stops.
        if (error.isNotEmpty()) throw IllegalStateException("TUN start failed: $error")
    }

    // The routes of one family, or all of it ([any]) when none was listed for it.
    private fun Builder.addRoutes(routes: List<CIDR>, any: String) = addFamilyRoutes(
        routes,
        addAll = { addRoute(any, 0) },
        add = { addRoute(it.address, it.prefixLength) },
    )

    // Other profiles of this user (work, clone) get the VPN proxy too but cannot reach our loopback,
    // so their requests hang; the tunnel captures their traffic anyway.
    private fun hasOtherUserProfiles(): Boolean = runCatching {
        getSystemService<UserManager>()?.userProfiles?.any { it != Process.myUserHandle() } ?: false
    }.getOrDefault(true)

    // establish() returns null for a moment while a previous tunnel (ours or another
    // VPN's) is torn down: platform behaviour, not ours, so it is waited out rather
    // than failed. The attempts fit well inside LifecycleTimeouts.SERVICE_START_MS.
    private suspend fun Builder.establishWithRetry(): ParcelFileDescriptor {
        repeat(ESTABLISH_ATTEMPTS - 1) { attempt ->
            runCatching { establish() }
                .onFailure { GlobalState.log("VPN establish attempt ${attempt + 1} failed: $it") }
                .getOrNull()?.let { return it }
            delay(ESTABLISH_RETRY_MS)
        }
        return establish() ?: throw IllegalStateException("Establish VPN rejected by system")
    }

    override suspend fun start(): String? = startOrStop {
        val run = beginRun()
        gate.whileOpen(run) { loader.load() } ?: throw revokedDuringStart()
        handleStart(RemoteService.session.options ?: throw IllegalStateException("VPN options missing"), run)
    }

    override fun tearDown() {
        loader.cancel()
        if (Clash.isLoaded()) Clash.stopTun()
        stopSelf()
    }

    companion object {
        private const val IPV4_ADDRESS = "172.19.0.1/30"
        private const val IPV6_ADDRESS = "fdfe:dcba:9876::1/126"
        private const val DNS = "172.19.0.2"
        private const val DNS6 = "fdfe:dcba:9876::2"
        private const val NET_ANY = "0.0.0.0"
        private const val NET_ANY6 = "::"
        private const val ESTABLISH_ATTEMPTS = 3
        private const val ESTABLISH_RETRY_MS = 300L
    }
}

// Whether a bind is the system's own (VpnService.SERVICE_INTERFACE), not RemoteService's.
internal fun isSystemVpnBind(action: String?): Boolean = action == SystemVpnService.SERVICE_INTERFACE
