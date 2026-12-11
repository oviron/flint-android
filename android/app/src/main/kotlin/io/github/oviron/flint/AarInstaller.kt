package io.github.oviron.flint

import android.content.Context
import io.github.oviron.flint.common.ActiveLibs
import java.io.File
import java.util.zip.ZipFile

// Checks a downloaded wrapper .aar against the pinned signing keys ([AarVerifier]),
// then extracts its per-ABI .so into app-internal storage.
object AarInstaller {
    // setup.dart reads this line to check the cores it fetches.
    internal const val SIGNER_FPR = "1139C91B6525883E6783DCF04A94DA488A4C5033"
    private const val PUBKEY_ASSET = "oviron-signing.pub.asc"
    private const val HYBRID_PUBKEY_ASSET = "oviron-signing-hybrid.pub"

    class InstallException(message: String) : Exception(message)

    data class InstallSpec(
        val aar: File,
        val asc: File,
        val expectedSha256: String,
        val abi: String,
        val requiredSo: List<String>,
        val dirName: String,
        val version: String = "",
        val sig: File? = null,
    )

    fun install(context: Context, spec: InstallSpec): File {
        verify(context, spec)
        val libsRoot = File(context.filesDir, "libs").apply { mkdirs() }
        val tmp = File(libsRoot, "${spec.dirName}.tmp")
        if (tmp.exists()) tmp.deleteRecursively()
        tmp.mkdirs()
        extractSo(spec.aar, spec.abi, spec.requiredSo, tmp)
        for (so in spec.requiredSo) {
            if (!File(tmp, so).exists()) {
                tmp.deleteRecursively()
                throw InstallException("missing $so for ${spec.abi} in AAR")
            }
        }
        val dest = File(libsRoot, spec.dirName)
        // Read-only, as target 37 loads them, and recorded as checked before
        // they move into place: :remote loads them only while they hash as now,
        // and the settings list only folders with a record.
        spec.requiredSo.forEach { File(tmp, it).setReadOnly() }
        ActiveLibs.recordVerified(context, dest, spec.requiredSo, filesIn = tmp)
        if (dest.exists()) dest.deleteRecursively()
        if (!tmp.renameTo(dest)) {
            tmp.deleteRecursively()
            throw InstallException("failed to finalize ${dest.absolutePath}")
        }
        return dest
    }

    private fun verify(context: Context, spec: InstallSpec) {
        val verifier = AarVerifier(
            signerFingerprint = SIGNER_FPR,
            pgpKeyRing = context.assets.open(PUBKEY_ASSET).use { it.readBytes() },
            hybridPublicKey = context.assets.open(HYBRID_PUBKEY_ASSET).bufferedReader().use { it.readLines() },
        )
        verifier.reject(spec.aar, spec.asc, spec.sig, spec.expectedSha256, spec.version)
            ?.let { throw InstallException(it) }
    }

    private fun extractSo(aar: File, abi: String, requiredSo: List<String>, dest: File) {
        ZipFile(aar).use { zip ->
            for (so in requiredSo) {
                val entry = zip.getEntry("jni/$abi/$so") ?: continue
                zip.getInputStream(entry).use { ins ->
                    File(dest, so).outputStream().use { out -> ins.copyTo(out) }
                }
            }
        }
    }
}
