package io.github.oviron.flint.plugins

import android.content.Context
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.pm.PackageInfoCompat
import java.io.File
import java.security.MessageDigest
import java.util.zip.ZipFile

// What decides whether an APK may replace this app.
internal data class ApkIdentity(
    val packageName: String,
    val versionName: String?,
    val versionCode: Long,
    // SHA-256 of each signing certificate.
    val signers: Set<String>,
)

// Checks a downloaded update before it reaches the installer: it must be in
// the updates cache, this app, the version Dart asked for, newer than the one
// installed, signed by the same keys, and able to run on this Android. A
// refused APK is deleted.
internal object ApkVerifier {
    fun installedAbis(context: Context): List<String> {
        val apkAbi = apkAbi(context.applicationInfo.publicSourceDir)
            ?: context.applicationInfo.nativeLibraryDir?.let { abiOfNativeLibDir(File(it).name) }
        return if (apkAbi != null) listOf(apkAbi) else Build.SUPPORTED_ABIS.toList()
    }

    private fun apkAbi(apkPath: String?): String? {
        if (apkPath.isNullOrEmpty()) return null
        return runCatching {
            ZipFile(File(apkPath)).use { zip -> abiOfEntries(zip.entries().asSequence().map { it.name }) }
        }.getOrNull()
    }

    // The ABI of the first native library (lib/<abi>/<name>.so) among [names].
    fun abiOfEntries(names: Sequence<String>): String? = names
        .filter { it.startsWith("lib/") && it.endsWith(".so") }
        .map { it.split('/') }
        .firstOrNull { it.size == 3 && it[1].isNotEmpty() }
        ?.get(1)

    fun abiOfNativeLibDir(dirName: String): String? = when (dirName) {
        "arm64" -> "arm64-v8a"
        "arm" -> "armeabi-v7a"
        "x86_64" -> "x86_64"
        "x86" -> "x86"
        else -> null
    }

    // Whether [file] is a file inside [dir], links and `..` resolved.
    fun isInside(file: File, dir: File): Boolean {
        val canonical = file.canonicalFile
        return canonical.isFile && canonical.path.startsWith(dir.canonicalPath + File.separator)
    }

    // Why [archive] may not replace [installed]; null when it may.
    fun refusal(installed: ApkIdentity, archive: ApkIdentity, expectedVersion: String): String? = when {
        archive.packageName != installed.packageName -> "APK package name mismatch"
        archive.versionName != expectedVersion -> "APK version name mismatch"
        archive.versionCode <= installed.versionCode -> "APK version code is not newer than installed"
        installed.signers.isEmpty() || archive.signers != installed.signers -> "APK signing certificate mismatch"
        else -> null
    }

    fun verify(context: Context, apkFile: File, expectedVersion: String) {
        val updatesDir = File(context.cacheDir, "updates")
        if (!isInside(apkFile, updatesDir)) throw SecurityException("APK path outside updates cache")
        val apk = apkFile.canonicalFile

        val pm = context.packageManager
        val installed = installedPackageInfo(pm, context.packageName)
        val archive = archivePackageInfo(pm, apk.path)
        if (archive == null) {
            // An APK for a newer Android does not parse here at all.
            refuseIfNewerAndroid(apk, ApkMinSdk.of(apk))
            failVerification(apk, "Invalid or unsigned APK archive")
        }
        refusal(identity(installed), identity(archive), expectedVersion)?.let { failVerification(apk, it) }
        refuseIfNewerAndroid(apk, archive.applicationInfo?.minSdkVersion)
    }

    // Not installed, and not kept: this device cannot run it.
    private fun refuseIfNewerAndroid(apkFile: File, minSdk: Int?) {
        try {
            ApkMinSdk.check(minSdk, Build.VERSION.SDK_INT)
        } catch (e: ApkMinSdk.NewerAndroidRequired) {
            apkFile.delete()
            throw e
        }
    }

    private fun failVerification(apkFile: File, reason: String): Nothing {
        apkFile.delete()
        throw SecurityException(reason)
    }

    private fun identity(info: PackageInfo) = ApkIdentity(
        packageName = info.packageName,
        versionName = info.versionName,
        versionCode = PackageInfoCompat.getLongVersionCode(info),
        signers = signingCertDigests(info),
    )

    private fun installedPackageInfo(pm: PackageManager, packageName: String): PackageInfo {
        return when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> pm.getPackageInfo(
                packageName,
                PackageManager.PackageInfoFlags.of(PackageManager.GET_SIGNING_CERTIFICATES.toLong()),
            )
            else -> {
                @Suppress("DEPRECATION")
                pm.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
            }
        }
    }

    private fun archivePackageInfo(pm: PackageManager, apkPath: String): PackageInfo? {
        return when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> pm.getPackageArchiveInfo(
                apkPath,
                PackageManager.PackageInfoFlags.of(PackageManager.GET_SIGNING_CERTIFICATES.toLong()),
            )
            else -> {
                @Suppress("DEPRECATION")
                pm.getPackageArchiveInfo(apkPath, PackageManager.GET_SIGNING_CERTIFICATES)
            }
        }
    }

    private fun signingCertDigests(info: PackageInfo): Set<String> {
        val signingInfo = info.signingInfo ?: return emptySet()
        val signatures = signingInfo.apkContentsSigners ?: signingInfo.signingCertificateHistory
            ?: return emptySet()
        return signatures.map { sig ->
            val digest = MessageDigest.getInstance("SHA-256").digest(sig.toByteArray())
            digest.joinToString("") { "%02x".format(it) }
        }.toSet()
    }
}
