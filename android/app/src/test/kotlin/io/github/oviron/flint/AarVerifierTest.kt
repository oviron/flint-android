package io.github.oviron.flint

import org.bouncycastle.bcpg.ArmoredOutputStream
import org.bouncycastle.bcpg.HashAlgorithmTags
import org.bouncycastle.bcpg.PublicKeyAlgorithmTags
import org.bouncycastle.crypto.generators.RSAKeyPairGenerator
import org.bouncycastle.crypto.params.RSAKeyGenerationParameters
import org.bouncycastle.math.ec.rfc8032.Ed25519
import org.bouncycastle.openpgp.PGPPublicKeyRing
import org.bouncycastle.openpgp.PGPSignature
import org.bouncycastle.openpgp.PGPSignatureGenerator
import org.bouncycastle.openpgp.operator.bc.BcPGPContentSignerBuilder
import org.bouncycastle.openpgp.operator.bc.BcPGPKeyPair
import org.bouncycastle.pqc.crypto.mldsa.MLDSAKeyGenerationParameters
import org.bouncycastle.pqc.crypto.mldsa.MLDSAKeyPairGenerator
import org.bouncycastle.pqc.crypto.mldsa.MLDSAParameters
import org.bouncycastle.pqc.crypto.mldsa.MLDSAPrivateKeyParameters
import org.bouncycastle.pqc.crypto.mldsa.MLDSAPublicKeyParameters
import org.bouncycastle.pqc.crypto.mldsa.MLDSASigner
import org.bouncycastle.util.encoders.Base64
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assume.assumeTrue
import org.junit.BeforeClass
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.ByteArrayOutputStream
import java.io.File
import java.math.BigInteger
import java.security.MessageDigest
import java.security.SecureRandom
import java.util.Date

class AarVerifierTest {
    @get:Rule
    val tmp = TemporaryFolder()

    private val data = ByteArray(300_000) { (it * 31 + 7).toByte() }

    @Test
    fun `a signed aar passes`() {
        val files = signed(data)
        assertNull(test.verifier.reject(files.aar, files.asc, files.sig, sha256(data), VERSION))
    }

    @Test
    fun `an aar changed after signing fails the GPG check`() {
        val files = signed(data)
        val changed = data.copyOf().also { it[it.size / 2] = (it[it.size / 2] + 1).toByte() }
        files.aar.writeBytes(changed)
        assertEquals(
            "GPG signature verification failed",
            test.verifier.reject(files.aar, files.asc, files.sig, sha256(changed), VERSION),
        )
    }

    @Test
    fun `an aar that is not the pinned one fails the SHA-256 check`() {
        val files = signed(data)
        val error = test.verifier.reject(files.aar, files.asc, files.sig, "00".repeat(32), VERSION)
        assertTrue(error, error!!.startsWith("SHA-256 mismatch"))
    }

    @Test
    fun `a missing asc fails`() {
        val files = signed(data)
        files.asc.delete()
        assertEquals(
            "GPG signature is missing",
            test.verifier.reject(files.aar, files.asc, files.sig, sha256(data), VERSION),
        )
    }

    @Test
    fun `a missing sig fails for a version that has one`() {
        val files = signed(data)
        assertEquals(
            "Hybrid .aar.sig is required for v$VERSION",
            test.verifier.reject(files.aar, files.asc, null, sha256(data), VERSION),
        )
        files.sig.delete()
        assertEquals(
            "Hybrid .aar.sig is missing",
            test.verifier.reject(files.aar, files.asc, files.sig, sha256(data), VERSION),
        )
    }

    @Test
    fun `an older version passes on GPG alone`() {
        val files = signed(data)
        assertNull(test.verifier.reject(files.aar, files.asc, null, sha256(data), "0.3.15"))
    }

    @Test
    fun `a signature by another GPG key fails`() {
        val other = TestKeys.generate()
        val files = signed(data, keys = other)
        // The verifier trusts the pinned key only, even when the ring holds the signer.
        val verifier = AarVerifier(test.fingerprint, other.pgpRing, test.hybridPublic)
        assertEquals(
            "GPG signature verification failed",
            verifier.reject(files.aar, files.asc, files.sig, sha256(data), VERSION),
        )
    }

    @Test
    fun `a broken Ed25519 or ML-DSA-65 half fails`() {
        val files = signed(data)
        val lines = files.sig.readLines()
        for (index in 1..2) {
            val broken = lines.toMutableList()
            val (prefix, body) = broken[index].split(':', limit = 2)
            val bytes = Base64.decode(body).also { it[0] = (it[0] + 1).toByte() }
            broken[index] = "$prefix:${Base64.toBase64String(bytes)}"
            files.sig.writeText(broken.joinToString("\n"))
            assertEquals(
                "Hybrid Ed25519 + ML-DSA-65 signature verification failed",
                test.verifier.reject(files.aar, files.asc, files.sig, sha256(data), VERSION),
            )
        }
    }

    @Test
    fun `a sig of another format fails`() {
        val files = signed(data)
        files.sig.writeText(files.sig.readText().replaceFirst("v1", "v2"))
        assertFalse(test.verifier.reject(files.aar, files.asc, files.sig, sha256(data), VERSION) == null)
    }

    @Test
    fun `the hybrid signature is required from v0_3_16 on`() {
        assertFalse(AarVerifier.requiresHybridSig("0.3.15"))
        assertTrue(AarVerifier.requiresHybridSig("0.3.16"))
        assertTrue(AarVerifier.requiresHybridSig("0.4.0-rc1"))
        assertTrue(AarVerifier.requiresHybridSig("1.0.0"))
    }

    // The bundled wrapper setup.dart fetched (android/core/libs), checked against the
    // keys the app ships, when it is there.
    @Test
    fun `the pinned aar passes with the shipped keys`() {
        val aar = File("../core/libs").listFiles()
            ?.firstOrNull { it.name.startsWith("libmihomo-android-v") && it.name.endsWith(".aar") }
        assumeTrue("no pinned .aar in android/core/libs", aar != null)
        aar!!
        val version = aar.name.removePrefix("libmihomo-android-v").removeSuffix(".aar")
        val asc = File("${aar.path}.asc")
        val sig = File("${aar.path}.sig")
        val verifier = AarVerifier(
            AarInstaller.SIGNER_FPR,
            File("src/main/assets/oviron-signing.pub.asc").readBytes(),
            File("src/main/assets/oviron-signing-hybrid.pub").readLines(),
        )
        val sha = sha256(aar.readBytes())
        assertNull(verifier.reject(aar, asc, sig, sha, version))

        val changed = tmp.newFile("changed.aar")
        aar.copyTo(changed, overwrite = true)
        changed.appendBytes(byteArrayOf(0))
        assertEquals(
            "GPG signature verification failed",
            verifier.reject(changed, asc, sig, sha256(changed.readBytes()), version),
        )
    }

    private class Signed(val aar: File, val asc: File, val sig: File)

    private fun signed(bytes: ByteArray, keys: TestKeys = test): Signed {
        val dir = tmp.newFolder()
        val aar = File(dir, "test.aar").apply { writeBytes(bytes) }
        val asc = File(dir, "test.aar.asc").apply { writeBytes(keys.gpgSign(bytes)) }
        val sig = File(dir, "test.aar.sig").apply { writeText(keys.hybridSign(bytes)) }
        return Signed(aar, asc, sig)
    }

    private class TestKeys(
        private val pgp: BcPGPKeyPair,
        private val edPrivate: ByteArray,
        private val mlPrivate: MLDSAPrivateKeyParameters,
        val hybridPublic: List<String>,
    ) {
        val pgpRing: ByteArray = ByteArrayOutputStream().also { out ->
            ArmoredOutputStream(out).use { PGPPublicKeyRing(listOf(pgp.publicKey)).encode(it) }
        }.toByteArray()

        val fingerprint: String = pgp.publicKey.fingerprint.joinToString("") { "%02X".format(it) }

        val verifier = AarVerifier(fingerprint, pgpRing, hybridPublic)

        fun gpgSign(bytes: ByteArray): ByteArray {
            val generator = PGPSignatureGenerator(
                BcPGPContentSignerBuilder(PublicKeyAlgorithmTags.RSA_GENERAL, HashAlgorithmTags.SHA256),
            )
            generator.init(PGPSignature.BINARY_DOCUMENT, pgp.privateKey)
            generator.update(bytes)
            return ByteArrayOutputStream().also { out ->
                ArmoredOutputStream(out).use { generator.generate().encode(it) }
            }.toByteArray()
        }

        fun hybridSign(bytes: ByteArray): String {
            val ed = ByteArray(Ed25519.SIGNATURE_SIZE)
            Ed25519.sign(edPrivate, 0, bytes, 0, bytes.size, ed, 0)
            val ml = MLDSASigner().run {
                init(true, mlPrivate)
                update(bytes, 0, bytes.size)
                generateSignature()
            }
            return "v1\ned25519:${Base64.toBase64String(ed)}\nmldsa65:${Base64.toBase64String(ml)}\n"
        }

        companion object {
            fun generate(): TestKeys {
                val random = SecureRandom()
                val rsa = RSAKeyPairGenerator().run {
                    init(RSAKeyGenerationParameters(BigInteger.valueOf(0x10001), random, 2048, 80))
                    generateKeyPair()
                }
                val pgp = BcPGPKeyPair(PublicKeyAlgorithmTags.RSA_GENERAL, rsa, Date())
                val edPrivate = ByteArray(Ed25519.SECRET_KEY_SIZE).also { Ed25519.generatePrivateKey(random, it) }
                val edPublic = ByteArray(Ed25519.PUBLIC_KEY_SIZE).also { Ed25519.generatePublicKey(edPrivate, 0, it, 0) }
                val ml = MLDSAKeyPairGenerator().run {
                    init(MLDSAKeyGenerationParameters(random, MLDSAParameters.ml_dsa_65))
                    generateKeyPair()
                }
                val mlPublic = (ml.public as MLDSAPublicKeyParameters).encoded
                return TestKeys(
                    pgp,
                    edPrivate,
                    ml.private as MLDSAPrivateKeyParameters,
                    listOf(
                        "ed25519:${Base64.toBase64String(edPublic)}",
                        "mldsa65:${Base64.toBase64String(mlPublic)}",
                    ),
                )
            }
        }
    }

    companion object {
        private const val VERSION = "0.3.16"

        private lateinit var test: TestKeys

        @BeforeClass
        @JvmStatic
        fun keys() {
            test = TestKeys.generate()
        }

        private fun sha256(bytes: ByteArray): String =
            MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) }
    }
}
