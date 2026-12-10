package io.github.oviron.flint.service

import android.content.Intent
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.ProxyInfo
import android.os.Binder
import android.os.IBinder
import android.os.Parcel
import android.os.ParcelFileDescriptor
import android.os.Process
import android.os.RemoteException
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

    // Another VPN app took over, or the user hit Disconnect in the system VPN
    // dialog. The default implementation only closes the fd; stopping outright
    // is what drives the disconnect path that clears run state.
    override fun onRevoke() {
        GlobalState.log("VPN revoked by the system, stopping")
        stopSelf()
        super.onRevoke()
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

    inner class LocalBinder : Binder() {
        fun getService(): VpnService = this@VpnService

        // Not dead code: onBind hands this binder to the system's bind too (action
        // android.net.VpnService), and the system revokes the VPN by sending it
        // LAST_CALL_TRANSACTION, which Binder does not know. That is how a revoke
        // is seen: the base class's binder, which would call onRevoke, is never
        // returned.
        override fun onTransact(code: Int, data: Parcel, reply: Parcel?, flags: Int): Boolean {
            try {
                val isSuccess = super.onTransact(code, data, reply, flags)
                if (!isSuccess) {
                    GlobalState.log("VpnService disconnected")
                    handleDestroy()
                }
                return isSuccess
            } catch (e: RemoteException) {
                GlobalState.log("VpnService onTransact $e")
                return false
            }
        }
    }

    override fun onBind(intent: Intent): IBinder {
        return binder
    }

    @Suppress(
        "LongMethod",
        "CyclomaticComplexMethod",
        "CognitiveComplexMethod",
        "NestedBlockDepth",
    )
    private suspend fun handleStart(options: VpnOptions) {
        val fd = with(Builder()) {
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
            establishWithRetry().detachFd()
        }
        val error = Clash.startTUN(
            fd = fd,
            cb = tunBridge,
            device = "Flint",
            stack = options.stack,
            address = options.address,
            dns = options.dns,
            mtu = options.mtu,
        )
        // The core answers why it could not start the tunnel; the service then stops.
        if (!error.isNullOrEmpty()) throw IllegalStateException("TUN start failed: $error")
    }

    // The routes the person listed, each that does not parse logged and left out.
    // A family (IPv4, IPv6) listed of which none parses is no start: its routes
    // would fall back to all of it, sending all of that traffic through a
    // tunnel meant for a few networks. A route counts in the family it parses
    // to (::ffff:192.0.2.1 is IPv4); one that does not parse, by its text.
    // IPv6 counts only with IPv6 on, as its routes are not used otherwise.
    private fun userRoutes(listed: List<String>, ipv6: Boolean): List<CIDR> {
        val parsed = listed.map { route ->
            route to runCatching { route.toCIDR() }
                .onFailure { GlobalState.log("VPN route $route skipped: ${it.message}") }
                .getOrNull()
        }
        val routes = parsed.mapNotNull { it.second }
        fun isV6(entry: Pair<String, CIDR?>) =
            entry.second?.let { it.address is Inet6Address } ?: (':' in entry.first)
        val families = parsed.groupBy { isV6(it) }
        for ((v6, entries) in families) {
            if (v6 && !ipv6) continue
            check(entries.any { it.second != null }) {
                "None of the ${if (v6) "IPv6" else "IPv4"} VPN routes is valid"
            }
        }
        return routes
    }

    // The routes of one family, or all of it ([any]) when none was listed for it.
    // One the system refuses is left out; a family of which it refuses all is no
    // start, for the same reason as above.
    private fun Builder.addRoutes(routes: List<CIDR>, any: String) {
        if (routes.isEmpty()) {
            addRoute(any, 0)
            return
        }
        val added = routes.count { route ->
            runCatching { addRoute(route.address, route.prefixLength) }
                .onFailure { GlobalState.log("VPN route ${route.address.hostAddress}/${route.prefixLength} skipped: $it") }
                .isSuccess
        }
        check(added > 0) { "None of the VPN routes is valid" }
    }

    // Other profiles of this user (work, clone) get the VPN proxy too but cannot reach our loopback,
    // so their requests hang; the tunnel captures their traffic anyway.
    private fun hasOtherUserProfiles(): Boolean = runCatching {
        getSystemService<UserManager>()?.userProfiles?.any { it != Process.myUserHandle() } ?: false
    }.getOrDefault(true)

    // establish() returns null for a moment while a previous tunnel (ours or another VPN's) is torn down.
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
        loader.load()
        handleStart(State.options ?: throw IllegalStateException("VPN options missing"))
    }

    override fun stop() {
        handleDestroy(requested = true)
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
