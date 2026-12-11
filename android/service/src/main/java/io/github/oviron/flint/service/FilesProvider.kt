package io.github.oviron.flint.service

import android.database.Cursor
import android.database.MatrixCursor
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import android.provider.DocumentsProvider
import io.github.oviron.flint.common.DocumentRoot
import io.github.oviron.flint.common.isPirateIconEnabled
import java.io.File
import java.io.FileNotFoundException

class FilesProvider : DocumentsProvider() {

    companion object {
        private const val DEFAULT_ROOT_ID = "0"

        private val DEFAULT_DOCUMENT_COLUMNS = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
            DocumentsContract.Document.COLUMN_FLAGS,
            DocumentsContract.Document.COLUMN_SIZE,
        )
        private val DEFAULT_ROOT_COLUMNS = arrayOf(
            DocumentsContract.Root.COLUMN_ROOT_ID,
            DocumentsContract.Root.COLUMN_FLAGS,
            DocumentsContract.Root.COLUMN_ICON,
            DocumentsContract.Root.COLUMN_TITLE,
            DocumentsContract.Root.COLUMN_SUMMARY,
            DocumentsContract.Root.COLUMN_DOCUMENT_ID
        )

        // What the person owns of the app's files folder: their profiles and
        // scripts. The rest (the config the core runs and its transaction, the
        // cores, the database, telemetry and crash files) is Flint's.
        private val EXPOSED = setOf("profiles", "scripts")
    }

    // Only the exposed folders are documents: an ID is a path, and one that
    // leads out of them (`..`, a link) names nothing. Read-only: a profile
    // changed behind the app's back would run without the checks it applies.
    private val documents: DocumentRoot
        get() = DocumentRoot(context?.filesDir ?: throw FileNotFoundException("No files folder"), EXPOSED)

    override fun onCreate(): Boolean {
        return true
    }

    override fun queryRoots(projection: Array<String>?): Cursor {
        return MatrixCursor(projection ?: DEFAULT_ROOT_COLUMNS).apply {
            newRow().apply {
                add(DocumentsContract.Root.COLUMN_ROOT_ID, DEFAULT_ROOT_ID)
                add(DocumentsContract.Root.COLUMN_FLAGS, DocumentsContract.Root.FLAG_LOCAL_ONLY)
                val icon = if (context?.isPirateIconEnabled() == true) {
                    R.drawable.ic_service_pirate
                } else {
                    R.drawable.ic_service
                }
                add(DocumentsContract.Root.COLUMN_ICON, icon)
                add(DocumentsContract.Root.COLUMN_TITLE, "Flint")
                add(DocumentsContract.Root.COLUMN_SUMMARY, "Data")
                add(DocumentsContract.Root.COLUMN_DOCUMENT_ID, DocumentRoot.ROOT_ID)
            }
        }
    }


    override fun queryChildDocuments(
        parentDocumentId: String,
        projection: Array<String>?,
        sortOrder: String?
    ): Cursor {
        val result = MatrixCursor(resolveDocumentProjection(projection))
        val documents = documents
        val parentFile = documents.resolve(parentDocumentId)
        parentFile.listFiles()?.filter(documents::contains)?.forEach { file ->
            includeFile(result, file)
        }
        return result
    }

    override fun queryDocument(documentId: String, projection: Array<String>?): Cursor {
        val result = MatrixCursor(resolveDocumentProjection(projection))
        val file = documents.resolve(documentId)
        // The row keeps the ID asked for, which the resolved path may spell otherwise.
        includeFile(result, if (documentId == DocumentRoot.ROOT_ID) file else File(documentId))
        return result
    }

    override fun isChildDocument(parentDocumentId: String, documentId: String): Boolean =
        documents.isChild(parentDocumentId, documentId)

    override fun openDocument(
        documentId: String,
        mode: String,
        signal: CancellationSignal?
    ): ParcelFileDescriptor {
        val file = documents.resolve(documentId)
        if (!DocumentRoot.isReadOnly(mode)) throw FileNotFoundException("${file.name} is read-only")
        return ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
    }

    private fun includeFile(result: MatrixCursor, file: File) {
        result.newRow().apply {
            add(DocumentsContract.Document.COLUMN_DOCUMENT_ID, documents.idOf(file))
            add(DocumentsContract.Document.COLUMN_DISPLAY_NAME, file.name)
            add(DocumentsContract.Document.COLUMN_SIZE, file.length())
            // No write, no delete, no create: what openDocument allows.
            add(DocumentsContract.Document.COLUMN_FLAGS, 0)
            add(DocumentsContract.Document.COLUMN_MIME_TYPE, getDocumentType(file))
        }
    }

    private fun getDocumentType(file: File): String {
        return if (file.isDirectory) {
            DocumentsContract.Document.MIME_TYPE_DIR
        } else {
            "application/octet-stream"
        }
    }

    private fun resolveDocumentProjection(projection: Array<String>?): Array<String> {
        return projection ?: DEFAULT_DOCUMENT_COLUMNS
    }
}
