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

// A telemetry endpoint property; quotes and backslashes would break BuildConfig.
fun telemetryProperty(name: String): String {
    val value = providers.gradleProperty(name).orNull.orEmpty().trim()
    require(value.none { it == '"' || it == '\\' }) { "$name must not hold quotes or backslashes" }
    return value
}

// Whole days, so the build day changes BuildConfig once a day, not every build.
val DAY_MS = 24L * 60 * 60 * 1000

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
        // Telemetry endpoints built in (defaults in gradle.properties, -P to
        // override, empty to build without), and the build day: built-in
        // endpoints are used for 180 days after it (telemetry/Telemetry.kt).
        buildConfigField("String", "TELEMETRY_DSN", "\"${telemetryProperty("flintTelemetryDsn")}\"")
        buildConfigField("String", "STATS_URL", "\"${telemetryProperty("flintStatsUrl")}\"")
        buildConfigField("String", "STATS_KEY", "\"${telemetryProperty("flintStatsKey")}\"")
        buildConfigField("long", "BUILD_DAY_MS", "${System.currentTimeMillis() / DAY_MS * DAY_MS}L")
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

// sentry_flutter brings sentry-android with its NDK module. Native crashes reach
// us as tombstones (TombstoneIntegration, Java side), and sentry-native's signal
// handlers would sit beside the Go runtime's own in :remote; it also adds
// several megabytes of .so per ABI. Replay stays: the plugin compiles against it.
configurations.configureEach {
    exclude(group = "io.sentry", module = "sentry-android-ndk")
    exclude(group = "io.sentry", module = "sentry-native-ndk")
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
    // Crash reports of both processes (telemetry/Telemetry.kt); the Dart side's
    // sentry_flutter sends through this same SDK.
    implementation(libs.sentry.android.core)
    testImplementation(libs.junit)
}
