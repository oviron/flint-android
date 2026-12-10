package io.github.oviron.flint.service.models

import io.github.oviron.flint.common.AccessControlMode
import io.github.oviron.flint.common.gson
import org.junit.Assert.assertEquals
import org.junit.Test

// The app reads VPN options from what Dart wrote (the accepted snapshot,
// lib/models/core.dart's VpnOptions.toJson) with Gson.
class VpnOptionsJsonTest {
    private val dartJson = """
        {"enable":true,"port":7890,"ipv6":false,"dnsHijacking":true,
         "accessControlProps":{"enable":true,"mode":"acceptSelected",
           "acceptList":["org.example.a"],"rejectList":[],"sort":"none",
           "isFilterSystemApp":true,"isFilterNonInternetApp":true},
         "allowBypass":true,"systemProxy":false,"bypassDomain":["localhost"],
         "stack":"mixed","routeAddress":["10.0.0.0/8"],"mtu":1280}
    """.trimIndent()

    private val options = VpnOptions(
        enable = true,
        port = 7890,
        ipv6 = false,
        dnsHijacking = true,
        accessControlProps = AccessControlProps(
            enable = true,
            mode = AccessControlMode.ACCEPT_SELECTED,
            acceptList = listOf("org.example.a"),
            rejectList = emptyList(),
        ),
        allowBypass = true,
        systemProxy = false,
        bypassDomain = listOf("localhost"),
        stack = "mixed",
        routeAddress = listOf("10.0.0.0/8"),
        mtu = 1280,
    )

    @Test
    fun `Dart's options read as written`() {
        assertEquals(options, gson.fromJson(dartJson, VpnOptions::class.java))
    }

    @Test
    fun `options survive a round trip`() {
        assertEquals(options, gson.fromJson(gson.toJson(options), VpnOptions::class.java))
    }

    @Test
    fun `the reject mode has Dart's name`() {
        val reject = options.copy(accessControlProps = options.accessControlProps.copy(mode = AccessControlMode.REJECT_SELECTED))
        assertEquals(true, gson.toJson(reject).contains("\"mode\":\"rejectSelected\""))
    }
}
