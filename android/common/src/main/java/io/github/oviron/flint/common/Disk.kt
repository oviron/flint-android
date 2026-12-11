package io.github.oviron.flint.common

import java.io.File
import java.io.IOException
import java.io.RandomAccessFile
import java.nio.channels.FileChannel
import java.nio.file.StandardOpenOption

// File steps that are on disk when they return: a file's data is synced
// before its rename, and the directory after it. A power loss after any step
// therefore leaves exactly the steps before it, in their order, which is what
// a protocol built of these steps (PendingConfig) recovers from.
interface Disk {
    // Puts what [fill] writes in place of [target], whole or not at all.
    fun write(target: File, fill: (File) -> Unit)

    fun rename(from: File, to: File)

    fun delete(file: File)
}

object SyncedDisk : Disk {
    override fun write(target: File, fill: (File) -> Unit) {
        val tmp = File(target.parentFile, "${target.name}.tmp")
        try {
            fill(tmp)
            syncFile(tmp)
            if (!tmp.renameTo(target)) throw IOException("cannot replace $target")
            syncDir(target.parentFile)
        } finally {
            tmp.delete()
        }
    }

    override fun rename(from: File, to: File) {
        if (!from.renameTo(to)) throw IOException("cannot rename $from")
        syncDir(to.parentFile)
    }

    override fun delete(file: File) {
        if (!file.exists()) return
        if (!file.delete()) throw IOException("cannot delete $file")
        syncDir(file.parentFile)
    }

    // Data and size of [file] on disk.
    fun syncFile(file: File) = RandomAccessFile(file, "rw").use { it.fd.sync() }

    // The entries of [dir] on disk: a rename or a new file in it survives a
    // power loss. Android (Linux) opens a directory for this; a JVM that cannot
    // (a desktop running the tests) has nothing more to do.
    fun syncDir(dir: File?) {
        if (dir == null) return
        try {
            forceDir(dir)
        } catch (_: IOException) {
            // Not a directory this JVM can open.
        }
    }

    // [paths], files and directories, on disk (the app's own files, such as the
    // network rules' bundles before the mirror that names them, or a restore's
    // before its journal goes). A path not there is passed over; one that
    // cannot be synced throws, so the caller never takes it as on disk.
    // [strict] off is for a desktop JVM, which cannot open a directory.
    fun sync(paths: List<File>, strict: Boolean = onAndroid) = paths.forEach {
        if (it.isDirectory) {
            if (strict) forceDir(it) else syncDir(it)
        } else if (it.isFile) {
            syncFile(it)
        }
    }

    private fun forceDir(dir: File) = FileChannel.open(dir.toPath(), StandardOpenOption.READ).use { it.force(true) }

    // ART names itself Dalvik.
    private val onAndroid = System.getProperty("java.vm.name") == "Dalvik"
}
