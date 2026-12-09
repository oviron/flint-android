package io.github.oviron.flint.common

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class VpnOwnershipTest {

    @Test
    fun `from Android 11 a VPN network is ours only when we own it`() {
        assertTrue(isOwnVpnNetwork(sdk = 30, isVpn = true, ownerUid = { 10144 }, uid = 10144))
        assertFalse(isOwnVpnNetwork(sdk = 37, isVpn = true, ownerUid = { 10200 }, uid = 10144))
    }

    @Test
    fun `on Android 10 the owner is never read`() {
        val unreadable = { throw NoSuchMethodError("getOwnerUid") }
        assertTrue(isOwnVpnNetwork(sdk = 29, isVpn = true, ownerUid = unreadable, uid = 10144))
    }

    @Test
    fun `a network that is not a VPN is never ours`() {
        val unread = { throw AssertionError("owner read for a non-VPN network") }
        assertFalse(isOwnVpnNetwork(sdk = 29, isVpn = false, ownerUid = unread, uid = 10144))
        assertFalse(isOwnVpnNetwork(sdk = 37, isVpn = false, ownerUid = unread, uid = 10144))
    }
}
