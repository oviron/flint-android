package io.github.oviron.flint.common.networkrules

// "Connect at boot" with network rules on. The rules own on and off, so the
// boot does not start the VPN itself: its wish waits for the rules' first
// decision (in this process, after the boot or the app's update), which
// carries it out as the app's own auto-start would. Leaving the VPN as it is,
// the wish starts it; wanting it on, the rules start it themselves with the
// profile they pick; keeping it off, or holding the start back for a profile
// the app could not build, the wish goes. The wish is kept for its boot
// ([bootId]), so one from an earlier boot never fires. The two boot receivers
// race: whichever is heard second meets the other's word here.
class BootStart(private val store: Store, private val bootId: () -> Long) {
    interface Store {
        // The boot whose wish waits for the rules' first decision.
        var wishBoot: Long?
    }

    private val lock = Any()

    // Whether a boot start is due for the rules' first decision in this
    // process, once made; null before.
    private var firstDecision: Boolean? = null

    // "Connect at boot" is heard. True when the rules' first decision came
    // first and leaves the VPN as it is: the caller starts it now.
    fun wanted(): Boolean = synchronized(lock) {
        val due = firstDecision
        if (due == null) {
            store.wishBoot = bootId()
            return false
        }
        // Carried out once: a second wish finds it done.
        firstDecision = false
        due
    }

    // The rules decided [decision] ([held]: a start held back). True when it
    // is their first and this boot's wish waits for it: the caller starts the
    // VPN. Any later one finds the wish done.
    fun decided(decision: NetworkDecision, held: Boolean = false): Boolean = synchronized(lock) {
        if (firstDecision != null) return false
        val due = decision == NetworkDecision.LEAVE_AS_IS && !held
        // A wish of an earlier boot is none.
        val waiting = store.wishBoot == bootId()
        if (store.wishBoot != null) store.wishBoot = null
        // Without a wish yet, one heard later meets this decision.
        firstDecision = due && !waiting
        due && waiting
    }
}
