package io.github.oviron.flint

import android.content.Context
import org.bouncycastle.math.ec.rfc8032.Ed25519
import org.bouncycastle.openpgp.PGPObjectFactory
import org.bouncycastle.openpgp.PGPPublicKey
import org.bouncycastle.openpgp.PGPPublicKeyRingCollection
import org.bouncycastle.openpgp.PGPSignatureList
import org.bouncycastle.openpgp.PGPUtil
import org.bouncycastle.openpgp.operator.bc.BcKeyFingerprintCalculator
import org.bouncycastle.openpgp.operator.bc.BcPGPContentVerifierBuilderProvider
import org.bouncycastle.pqc.crypto.mldsa.MLDSAParameters
import org.bouncycastle.pqc.crypto.mldsa.MLDSAPublicKeyParameters
import org.bouncycastle.pqc.crypto.mldsa.MLDSASigner
import org.bouncycastle.util.encoders.Base64
import java.io.File
import java.security.MessageDigest
import java.util.zip.ZipFile

// On-device equivalent of setup.dart's build-time check: SHA-256 + detached OpenPGP
// (and hybrid Ed25519 + ML-DSA-65 when .sig is present) signature verification of a
// downloaded wrapper .aar against the pinned signing keys, then extraction of the
// per-ABI .so into app-internal storage. Uses BouncyCastle's lightweight (Bc* / crypto)
// operators so no JCE provider registration is required.
object AarInstaller {
    private const val SIGNER_FPR = "1139C91B6525883E6783DCF04A94DA488A4C5033"
    private const val PUBKEY_ASSET = "oviron-signing.pub.asc"
    private const val HYBRID_PUBKEY_ASSET = "oviron-signing-hybrid.pub"
    private const val HYBRID_SIG_VERSION = "v1"
    private const val ED25519_PREFIX = "ed25519:"
    private const val MLDSA65_PREFIX = "mldsa65:"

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

    internal fun requiresHybridSig(version: String): Boolean {
        val parts = version.substringBefore('-').split('.').map { it.toIntOrNull() ?: 0 }
        val minParts = listOf(0, 3, 16)
        for (i in minParts.indices) {
            val v = parts.getOrElse(i) { 0 }
            if (v != minParts[i]) return v > minParts[i]
        }
        return true
    }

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
        if (dest.exists()) dest.deleteRecursively()
        if (!tmp.renameTo(dest)) {
            tmp.deleteRecursively()
            throw InstallException("failed to finalize ${dest.absolutePath}")
        }
        return dest
    }

    private fun verify(context: Context, spec: InstallSpec) {
        val sha = sha256(spec.aar)
        val error = when {
            !sha.equals(spec.expectedSha256, ignoreCase = true) ->
                "SHA-256 mismatch: expected ${spec.expectedSha256}, got $sha"
            !verifyDetached(context, spec.aar, spec.asc) ->
                "GPG signature verification failed"
            spec.version.isNotEmpty() && requiresHybridSig(spec.version) && spec.sig == null ->
                "Hybrid .aar.sig is required for v${spec.version}"
            spec.sig != null && !verifyHybridDetached(context, spec.aar, spec.sig) ->
                "Hybrid Ed25519 + ML-DSA-65 signature verification failed"
            else -> null
        }
        if (error != null) throw InstallException(error)
    }

    private fun verifyHybridDetached(context: Context, data: File, sigFile: File): Boolean {
        val pubLines = context.assets.open(HYBRID_PUBKEY_ASSET).bufferedReader().use { it.readLines() }
        val (edPubBytes, mlPubBytes) = parseHybridLines(pubLines, requireVersion = false) ?: return false
        val (edSigBytes, mlSigBytes) = parseHybridLines(sigFile.readLines(), requireVersion = true) ?: return false

        if (edPubBytes.size != Ed25519.PUBLIC_KEY_SIZE || edSigBytes.size != Ed25519.SIGNATURE_SIZE) {
            return false
        }
        return runCatching {
            val aarBytes = data.readBytes()
            val edOk = Ed25519.verify(edSigBytes, 0, edPubBytes, 0, aarBytes, 0, aarBytes.size)
            val mlVerifier = MLDSASigner().apply {
                init(false, MLDSAPublicKeyParameters(MLDSAParameters.ml_dsa_65, mlPubBytes))
                update(aarBytes, 0, aarBytes.size)
            }
            edOk && mlVerifier.verifySignature(mlSigBytes)
        }.getOrDefault(false)
    }

    private fun parseHybridLines(lines: List<String>, requireVersion: Boolean): Pair<ByteArray, ByteArray>? {
        val nonEmpty = lines.map { it.trim() }.filter { it.isNotEmpty() }
        val expectedCount = if (requireVersion) 3 else 2
        if (nonEmpty.size != expectedCount) return null
        if (requireVersion && nonEmpty[0] != HYBRID_SIG_VERSION) return null
        val payload = if (requireVersion) nonEmpty.drop(1) else nonEmpty
        var ed: ByteArray? = null
        var ml: ByteArray? = null
        for (line in payload) {
            when {
                line.startsWith(ED25519_PREFIX) && ed == null -> {
                    ed = runCatching { Base64.decode(line.removePrefix(ED25519_PREFIX)) }.getOrNull()
                }
                line.startsWith(MLDSA65_PREFIX) && ml == null -> {
                    ml = runCatching { Base64.decode(line.removePrefix(MLDSA65_PREFIX)) }.getOrNull()
                }
                else -> return null
            }
        }
        return if (ed != null && ml != null) ed to ml else null
    }

    private fun sha256(f: File): String {
        val md = MessageDigest.getInstance("SHA-256")
        f.inputStream().use { ins ->
            val buf = ByteArray(8192)
            var n = ins.read(buf)
            while (n > 0) {
                md.update(buf, 0, n)
                n = ins.read(buf)
            }
        }
        return md.digest().joinToString("") { "%02x".format(it) }
    }

    private fun verifyDetached(context: Context, data: File, asc: File): Boolean {
        val keyRings = context.assets.open(PUBKEY_ASSET).use { pk ->
            PGPPublicKeyRingCollection(PGPUtil.getDecoderStream(pk), BcKeyFingerprintCalculator())
        }
        val sig = asc.inputStream().use { s ->
            val factory = PGPObjectFactory(PGPUtil.getDecoderStream(s), BcKeyFingerprintCalculator())
            (factory.nextObject() as? PGPSignatureList)?.takeIf { !it.isEmpty }?.get(0)
        } ?: return false
        // Trust ONLY the pinned key: select it by the signature's keyID, then assert its
        // fingerprint. This replicates setup.dart importing only the pinned key.
        val key: PGPPublicKey = keyRings.getPublicKey(sig.keyID) ?: return false
        val fpr = key.fingerprint.joinToString("") { "%02X".format(it) }
        if (!fpr.equals(SIGNER_FPR, ignoreCase = true)) return false
        sig.init(BcPGPContentVerifierBuilderProvider(), key)
        data.inputStream().use { ins ->
            val buf = ByteArray(8192)
            var n = ins.read(buf)
            while (n > 0) {
                sig.update(buf, 0, n)
                n = ins.read(buf)
            }
        }
        return sig.verify()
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
