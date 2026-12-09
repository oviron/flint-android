package io.github.oviron.flint

import org.bouncycastle.math.ec.rfc8032.Ed25519
import org.bouncycastle.openpgp.PGPObjectFactory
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

// On-device equivalent of setup.dart's build-time check of a wrapper .aar: SHA-256,
// a detached OpenPGP signature by the pinned key and, when there is a .sig, the
// hybrid Ed25519 + ML-DSA-65 signature. BouncyCastle's lightweight (Bc* / crypto)
// API only, so no JCE provider is registered.
internal class AarVerifier(
    private val signerFingerprint: String,
    private val pgpKeyRing: ByteArray,
    private val hybridPublicKey: List<String>,
) {
    // Why [aar] is not to be trusted, or null when it is.
    fun reject(aar: File, asc: File, sig: File?, expectedSha256: String, version: String): String? {
        val sha = sha256(aar)
        return when {
            !sha.equals(expectedSha256, ignoreCase = true) ->
                "SHA-256 mismatch: expected $expectedSha256, got $sha"
            !asc.isFile -> "GPG signature is missing"
            !verifyDetached(aar, asc) -> "GPG signature verification failed"
            sig == null && version.isNotEmpty() && requiresHybridSig(version) ->
                "Hybrid .aar.sig is required for v$version"
            sig != null && !sig.isFile -> "Hybrid .aar.sig is missing"
            sig != null && !verifyHybridDetached(aar, sig) ->
                "Hybrid Ed25519 + ML-DSA-65 signature verification failed"
            else -> null
        }
    }

    private fun verifyHybridDetached(data: File, sigFile: File): Boolean {
        val (edPub, mlPub) = parseHybridLines(hybridPublicKey, requireVersion = false) ?: return false
        val (edSig, mlSig) = parseHybridLines(sigFile.readLines(), requireVersion = true) ?: return false
        if (edPub.size != Ed25519.PUBLIC_KEY_SIZE || edSig.size != Ed25519.SIGNATURE_SIZE) return false
        return runCatching {
            val ml = MLDSASigner().apply {
                init(false, MLDSAPublicKeyParameters(MLDSAParameters.ml_dsa_65, mlPub))
            }
            data.forEachChunk { buf, n -> ml.update(buf, 0, n) }
            // Pure Ed25519 hashes the signature's R, the key and the message together,
            // and BouncyCastle takes that message only whole: the AAR is read into
            // memory for it alone, after ML-DSA-65 has passed.
            ml.verifySignature(mlSig) &&
                data.readBytes().let { Ed25519.verify(edSig, 0, edPub, 0, it, 0, it.size) }
        }.getOrDefault(false)
    }

    private fun verifyDetached(data: File, asc: File): Boolean = runCatching {
        val keyRings = PGPPublicKeyRingCollection(
            PGPUtil.getDecoderStream(pgpKeyRing.inputStream()),
            BcKeyFingerprintCalculator(),
        )
        val sig = asc.inputStream().use { s ->
            val factory = PGPObjectFactory(PGPUtil.getDecoderStream(s), BcKeyFingerprintCalculator())
            (factory.nextObject() as? PGPSignatureList)?.takeIf { !it.isEmpty }?.get(0)
        } ?: return@runCatching false
        // Trust ONLY the pinned key: select it by the signature's keyID, then assert its
        // fingerprint. This replicates setup.dart importing only the pinned key.
        val key = keyRings.getPublicKey(sig.keyID) ?: return@runCatching false
        val fpr = key.fingerprint.joinToString("") { "%02X".format(it) }
        if (!fpr.equals(signerFingerprint, ignoreCase = true)) return@runCatching false
        sig.init(BcPGPContentVerifierBuilderProvider(), key)
        data.forEachChunk { buf, n -> sig.update(buf, 0, n) }
        sig.verify()
    }.getOrDefault(false)

    companion object {
        private const val HYBRID_SIG_VERSION = "v1"
        private const val ED25519_PREFIX = "ed25519:"
        private const val MLDSA65_PREFIX = "mldsa65:"

        // Wrappers from v0.3.16 on are published with a hybrid .sig; one without it is
        // refused rather than checked by GPG alone.
        fun requiresHybridSig(version: String): Boolean {
            val parts = version.substringBefore('-').split('.').map { it.toIntOrNull() ?: 0 }
            val minParts = listOf(0, 3, 16)
            for (i in minParts.indices) {
                val v = parts.getOrElse(i) { 0 }
                if (v != minParts[i]) return v > minParts[i]
            }
            return true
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
                    line.startsWith(ED25519_PREFIX) && ed == null ->
                        ed = runCatching { Base64.decode(line.removePrefix(ED25519_PREFIX)) }.getOrNull()
                    line.startsWith(MLDSA65_PREFIX) && ml == null ->
                        ml = runCatching { Base64.decode(line.removePrefix(MLDSA65_PREFIX)) }.getOrNull()
                    else -> return null
                }
            }
            return if (ed != null && ml != null) ed to ml else null
        }

        private fun sha256(f: File): String {
            val md = MessageDigest.getInstance("SHA-256")
            f.forEachChunk { buf, n -> md.update(buf, 0, n) }
            return md.digest().joinToString("") { "%02x".format(it) }
        }

        private inline fun File.forEachChunk(action: (ByteArray, Int) -> Unit) {
            inputStream().use { ins ->
                val buf = ByteArray(64 * 1024)
                while (true) {
                    val n = ins.read(buf)
                    if (n < 0) break
                    action(buf, n)
                }
            }
        }
    }
}
