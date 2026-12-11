package io.github.oviron.flint.common

import org.junit.Assert.assertThrows
import org.junit.Assume.assumeFalse
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File
import java.io.IOException

// What the app asks to put on disk (syncFiles) is on disk when the call
// returns, or the call fails: a restore must not drop its journal on a sync
// that did not happen.
class SyncedDiskTest {
    @get:Rule
    val tmp = TemporaryFolder()

    @Test
    fun `a directory that cannot be synced fails the call`() {
        val dir = tmp.newFolder("locked")
        dir.setReadable(false)
        try {
            // Root reads it anyway.
            assumeFalse(dir.canRead())
            assertThrows(IOException::class.java) { SyncedDisk.sync(listOf(dir), strict = true) }
        } finally {
            dir.setReadable(true)
        }
    }

    @Test
    fun `a path no longer there is passed over`() {
        SyncedDisk.sync(listOf(File(tmp.root, "gone")), strict = true)
    }
}
