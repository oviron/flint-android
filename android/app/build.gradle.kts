import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val localPropertiesFile = rootProject.file("local.properties")
val localProperties = Properties().apply {
    if (localPropertiesFile.exists()) {
        localPropertiesFile.inputStream().use { load(it) }
    }
}

val mStoreFile: File = file("keystore.jks")
val mStorePassword: String? = localProperties.getProperty("storePassword")
val mKeyAlias: String? = localProperties.getProperty("keyAlias")
val mKeyPassword: String? = localProperties.getProperty("keyPassword")
val isRelease =
    mStoreFile.exists() && mStorePassword != null && mKeyAlias != null && mKeyPassword != null

// `-PflintChannel=canary` (or ORG_GRADLE_PROJECT_flintChannel) makes the release
// build the CI canary: its own package beside the stable app, signed with the
// release key. Without that key it fails instead of falling back to `.dev`.
val isCanary = providers.gradleProperty("flintChannel").orNull == "canary"

// Bundled wrapper version read from the pinned .aar filename (the single source of
// truth, per setup.dart). Surfaced to the in-app version picker so the user can tell
// the bundled core from an available update. Empty string when no .aar is present.
fun aarBundledVersion(dirPath: String, prefix: String): String {
    val aar = file(dirPath).listFiles()
        ?.firstOrNull { it.name.startsWith(prefix) && it.name.endsWith(".aar") }
    return aar?.name?.removePrefix(prefix)?.removeSuffix(".aar") ?: ""
}


android {
    namespace = "io.github.oviron.flint"
    compileSdk = libs.versions.compileSdk.get().toInt()
    ndkVersion = libs.versions.ndkVersion.get()

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.oviron.flint"
        minSdk = libs.versions.minSdk.get().toInt()
        targetSdk = libs.versions.targetSdk.get().toInt()
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = "Flint"
        manifestPlaceholders["appIcon"] = "@mipmap/ic_launcher"
        manifestPlaceholders["appIconRound"] = "@mipmap/ic_launcher_round"
        manifestPlaceholders["appIconPirate"] = "@mipmap/ic_launcher_pirate"
        manifestPlaceholders["appIconPirateRound"] = "@mipmap/ic_launcher_pirate_round"
        buildConfigField(
            "String", "BUNDLED_MIHOMO_VERSION",
            "\"${aarBundledVersion("../core/libs", "libmihomo-android-v")}\"",
        )
    }

    signingConfigs {
        if (isRelease) {
            create("release") {
                storeFile = mStoreFile
                storePassword = mStorePassword
                keyAlias = mKeyAlias
                keyPassword = mKeyPassword
            }
        }
    }

    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
        resources {
            // BouncyCastle's X.509 path reviewer messages: AarVerifier never reaches them.
            excludes += "org/bouncycastle/x509/CertPathReviewerMessages*"
            // bcprov, bcpg and bcutil each carry the same BouncyCastle licence.
            pickFirsts += "META-INF/LICENSE.md"
        }
    }

    buildTypes {
        debug {
            isMinifyEnabled = false
            applicationIdSuffix = ".dev"
            manifestPlaceholders["appLabel"] = "Flint Dev"
            manifestPlaceholders["appIcon"] = "@mipmap/ic_launcher_dev"
            manifestPlaceholders["appIconRound"] = "@mipmap/ic_launcher_dev_round"
            manifestPlaceholders["appIconPirate"] = "@mipmap/ic_launcher_pirate_dev"
            manifestPlaceholders["appIconPirateRound"] = "@mipmap/ic_launcher_pirate_dev_round"
        }

        release {
            isMinifyEnabled = true
            isShrinkResources = true
            if (isCanary) {
                if (!isRelease) {
                    throw GradleException("A canary build needs the release keystore")
                }
                signingConfig = signingConfigs.getByName("release")
                applicationIdSuffix = ".canary"
                manifestPlaceholders["appLabel"] = "Flint Canary"
                manifestPlaceholders["appIcon"] = "@mipmap/ic_launcher_canary"
                manifestPlaceholders["appIconRound"] = "@mipmap/ic_launcher_canary_round"
                manifestPlaceholders["appIconPirate"] = "@mipmap/ic_launcher_pirate_canary"
                manifestPlaceholders["appIconPirateRound"] = "@mipmap/ic_launcher_pirate_canary_round"
            } else if (isRelease) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                signingConfig = signingConfigs.getByName("debug")
                applicationIdSuffix = ".dev"
                manifestPlaceholders["appLabel"] = "Flint Dev"
                manifestPlaceholders["appIcon"] = "@mipmap/ic_launcher_dev"
                manifestPlaceholders["appIconRound"] = "@mipmap/ic_launcher_dev_round"
                manifestPlaceholders["appIconPirate"] = "@mipmap/ic_launcher_pirate_dev"
                manifestPlaceholders["appIconPirateRound"] = "@mipmap/ic_launcher_pirate_dev_round"
            }

            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

flutter {
    source = "../.."
}


dependencies {
    implementation(project(":service"))
    implementation(project(":common"))
    implementation(libs.core.splashscreen)
    implementation(libs.gson)
    implementation(libs.kotlinx.coroutines.android)
    // QR codes: CameraX for the camera, zxing-cpp to read them (QrScannerPlugin).
    implementation(libs.camera.camera2)
    implementation(libs.camera.lifecycle)
    implementation(libs.zxing.cpp)
    implementation(fileTree("../core/libs") { include("libmihomo-android-v*.aar") })
    // On-device detached OpenPGP + hybrid Ed25519/ML-DSA-65 verification of downloaded wrapper .aar (LibraryPlugin).
    implementation(libs.bouncycastle.bcpg)
    implementation(libs.bouncycastle.bcprov)
    testImplementation(libs.junit)
}
