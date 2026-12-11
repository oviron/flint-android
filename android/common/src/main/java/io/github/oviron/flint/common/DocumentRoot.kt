package io.github.oviron.flint.common

import java.io.File
import java.io.FileNotFoundException

/**
 * The folder a documents provider exposes, and of it only the [exposed]
 * folders right under it. A document ID is an absolute path (or [ROOT_ID] for
 * the folder itself); one that does not resolve inside an exposed folder,
 * through `..` or a symbolic link, names no document.
 */
class DocumentRoot(folder: File, exposed: Set<String>) {
    private val root: File = folder.canonicalFile
    private val folders: List<String> = exposed.map { File(root, it).path }

    /** The file [documentId] names, its links resolved. */
    fun resolve(documentId: String): File {
        if (documentId == ROOT_ID) return root
        val file = File(documentId).canonicalFile
        if (!contains(file)) throw FileNotFoundException("$documentId is not a document here")
        return file
    }

    /** The document ID of [file]: [ROOT_ID] for the folder, else its path. */
    fun idOf(file: File): String = if (file.canonicalFile == root) ROOT_ID else file.absolutePath

    /** Whether [file], its links resolved, is the folder or inside an exposed folder. */
    fun contains(file: File): Boolean {
        val path = file.canonicalPath
        return path == root.path || folders.any { path == it || path.startsWith(it + File.separator) }
    }

    /** Whether [documentId] is below [parentDocumentId], both documents. */
    fun isChild(parentDocumentId: String, documentId: String): Boolean {
        val parent = runCatching { resolve(parentDocumentId) }.getOrNull() ?: return false
        val child = runCatching { resolve(documentId) }.getOrNull() ?: return false
        return child.path.startsWith(parent.path + File.separator)
    }

    companion object {
        const val ROOT_ID = "/"

        /** Whether [mode] (as openDocument gets it) only reads: documents here are not written. */
        fun isReadOnly(mode: String): Boolean = mode == "r"
    }
}
