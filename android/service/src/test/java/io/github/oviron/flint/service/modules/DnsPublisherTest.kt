package io.github.oviron.flint.service.modules

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

class DnsPublisherTest {
    private val sent = mutableListOf<String>()
    private val publisher = DnsPublisher { synchronized(sent) { sent += it } }
    private val observer = publisher.begin()

    @Test
    fun `the core hears only of a change`() {
        publisher.publish(observer, emptyList())
        publisher.publish(observer, listOf("192.0.2.1:53", "192.0.2.1:53", "[2001:db8:0:0:0:0:0:1]:53"))
        publisher.publish(observer, listOf("192.0.2.1:53", "192.0.2.1:53", "[2001:db8:0:0:0:0:0:1]:53"))
        publisher.publish(observer, emptyList())
        assertEquals(listOf("192.0.2.1:53,[2001:db8:0:0:0:0:0:1]:53", ""), sent)
    }

    // The network callbacks and the module's install and uninstall run on
    // different threads; each change still reaches the core once.
    @Test
    fun `changes from many threads are sent once each`() {
        val pool = Executors.newFixedThreadPool(8)
        repeat(1_000) { i -> pool.execute { publisher.publish(observer, listOf("192.0.2.${i % 2}:53")) } }
        pool.shutdown()
        pool.awaitTermination(10, TimeUnit.SECONDS)
        // Each send is a change from the one before.
        sent.zipWithNext().forEach { (a, b) -> assertTrue(a != b) }
    }

    @Test
    fun `a network that is losing its link ranks as unavailable for that while`() {
        assertEquals(true, NetworkInfo().isAvailable(now = 1))
        val info = NetworkInfo(losingUntilMs = 1_000)
        assertEquals(false, info.isAvailable(now = 1_000))
        assertEquals(true, info.isAvailable(now = 1_001))
    }

    // The core's DNS is one per process: an observer of a tunnel that ended,
    // its last word late, must not overwrite the servers the new one set.
    @Test
    fun `an old observer publishing after a new one began is ignored`() {
        publisher.publish(observer, listOf("192.0.2.1:53"))
        val next = publisher.begin()
        publisher.publish(next, listOf("192.0.2.2:53"))
        publisher.publish(observer, emptyList())
        publisher.publish(observer, listOf("192.0.2.1:53"))
        assertEquals(listOf("192.0.2.1:53", "192.0.2.2:53"), sent)
    }
}
