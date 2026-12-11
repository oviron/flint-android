package io.github.oviron.flint.common.modules

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class ModuleLoaderTest {
    private val events = mutableListOf<String>()

    private inner class Recorded(private val name: String, private val fails: Boolean = false) : Module() {
        override fun onInstall() {
            events += "install $name"
            check(!fails) { "$name refused" }
        }

        override fun onUninstall() {
            events += "uninstall $name"
        }
    }

    @Test
    fun `modules install in order and uninstall in reverse`() {
        val loader = moduleLoader {
            install(Recorded("network"))
            install(Recorded("notification"))
            install(Recorded("wake"))
        }
        loader.load()
        // Installed by the time load returns.
        assertEquals(listOf("install network", "install notification", "install wake"), events)
        events.clear()
        loader.cancel()
        assertEquals(listOf("uninstall wake", "uninstall notification", "uninstall network"), events)
    }

    @Test
    fun `a load or a cancel the second time in a row does nothing`() {
        val loader = moduleLoader { install(Recorded("a")) }
        loader.load()
        loader.load()
        loader.cancel()
        loader.cancel()
        assertEquals(listOf("install a", "uninstall a"), events)
    }

    // The foreground refusal of NotificationModule reaches the start this way.
    @Test
    fun `a module that fails to install fails the load, and a cancel undoes what was begun`() {
        val loader = moduleLoader {
            install(Recorded("network"))
            install(Recorded("notification", fails = true))
            install(Recorded("wake"))
        }
        val error = assertThrows(IllegalStateException::class.java) { loader.load() }
        assertEquals("notification refused", error.message)
        assertEquals(listOf("install network", "install notification"), events)
        events.clear()
        loader.cancel()
        assertEquals(listOf("uninstall notification", "uninstall network"), events)
    }

    @Test
    fun `an uninstall that fails does not keep the others from theirs`() {
        val loader = moduleLoader {
            install(Recorded("first"))
            install(object : Module() {
                override fun onUninstall() = error("stuck")
            })
        }
        loader.load()
        loader.cancel()
        assertEquals(listOf("install first", "uninstall first"), events)
    }

    @Test
    fun `a load after a cancel installs fresh modules`() {
        var made = 0
        val loader = moduleLoader { install(Recorded("m${++made}")) }
        loader.load()
        loader.cancel()
        loader.load()
        assertEquals(listOf("install m1", "uninstall m1", "install m2"), events)
    }
}
