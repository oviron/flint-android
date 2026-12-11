package io.github.oviron.flint.common

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.io.FileNotFoundException
import java.nio.file.Files

class DocumentRootTest {
    private lateinit var base: File
    private lateinit var folder: File
    private lateinit var outside: File
    private lateinit var documents: DocumentRoot

    @Before
    fun setUp() {
        base = Files.createTempDirectory("document-root").toFile().canonicalFile
        folder = File(base, "files").apply { mkdirs() }
        File(folder, "profiles").mkdirs()
        File(folder, "profiles/1.yaml").writeText("proxies: []")
        outside = File(base, "shared_prefs/secret.xml").apply {
            parentFile!!.mkdirs()
            writeText("secret")
        }
        File(folder, "config.yaml").writeText("secret: yes")
        File(folder, "libs/mihomo-v1").mkdirs()
        documents = DocumentRoot(folder, exposed = setOf("profiles"))
    }

    @After
    fun tearDown() {
        base.deleteRecursively()
    }

    @Test
    fun `the root ID and paths inside resolve`() {
        assertEquals(folder, documents.resolve(DocumentRoot.ROOT_ID))
        assertEquals(File(folder, "profiles/1.yaml"), documents.resolve("${folder.path}/profiles/1.yaml"))
        assertEquals(folder, documents.resolve(folder.path))
    }

    @Test
    fun `the folder is the root ID, anything else its path`() {
        assertEquals(DocumentRoot.ROOT_ID, documents.idOf(folder))
        assertEquals(File(folder, "profiles").path, documents.idOf(File(folder, "profiles")))
    }

    @Test(expected = FileNotFoundException::class)
    fun `dot-dot out of the folder is refused`() {
        documents.resolve("${folder.path}/profiles/../../shared_prefs/secret.xml")
    }

    @Test(expected = FileNotFoundException::class)
    fun `an absolute path elsewhere is refused`() {
        documents.resolve(outside.path)
    }

    @Test(expected = FileNotFoundException::class)
    fun `a sibling folder sharing the prefix is refused`() {
        val sibling = File(base, "files-other").apply { mkdirs() }
        documents.resolve(sibling.path)
    }

    @Test(expected = FileNotFoundException::class)
    fun `a link inside pointing outside is refused`() {
        val link = File(folder, "link")
        Files.createSymbolicLink(link.toPath(), outside.toPath())
        documents.resolve(link.path)
    }

    @Test
    fun `a link inside pointing inside resolves to its target`() {
        val link = File(folder, "link")
        Files.createSymbolicLink(link.toPath(), File(folder, "profiles").toPath())
        assertEquals(File(folder, "profiles"), documents.resolve(link.path))
        assertTrue(documents.contains(link))
    }

    @Test
    fun `a child is below its parent, inside the folder only`() {
        val profiles = "${folder.path}/profiles"
        assertTrue(documents.isChild(DocumentRoot.ROOT_ID, "$profiles/1.yaml"))
        assertTrue(documents.isChild(profiles, "$profiles/1.yaml"))
        assertFalse(documents.isChild(profiles, profiles))
        assertFalse(documents.isChild("$profiles/1.yaml", profiles))
        assertFalse(documents.isChild(DocumentRoot.ROOT_ID, outside.path))
        assertFalse(documents.isChild(base.path, outside.path))
    }

    // Profiles are the person's own; the config the core runs, the cores, the
    // telemetry and crash files are Flint's and stay out of the file picker.
    @Test
    fun `only the exposed folders are documents`() {
        assertTrue(documents.contains(File(folder, "profiles/1.yaml")))
        assertFalse(documents.contains(File(folder, "config.yaml")))
        assertFalse(documents.contains(File(folder, "libs/mihomo-v1")))
        assertFalse(documents.isChild(DocumentRoot.ROOT_ID, "${folder.path}/config.yaml"))
    }

    @Test(expected = FileNotFoundException::class)
    fun `a file of Flint's own is refused`() {
        documents.resolve("${folder.path}/config.yaml")
    }

    @Test(expected = FileNotFoundException::class)
    fun `a folder that only shares an exposed name's prefix is refused`() {
        File(folder, "profiles-old").mkdirs()
        documents.resolve("${folder.path}/profiles-old")
    }

    @Test
    fun `documents open for reading only`() {
        assertTrue(DocumentRoot.isReadOnly("r"))
        for (mode in listOf("w", "wt", "wa", "rw", "rwt")) assertFalse(mode, DocumentRoot.isReadOnly(mode))
    }
}
