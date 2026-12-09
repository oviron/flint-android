pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    // AGP and Kotlin take their versions from gradle/libs.versions.toml, which
    // a settings plugins block cannot read through `libs`.
    val catalog = file("gradle/libs.versions.toml").readText()
    fun catalogVersion(name: String): String =
        requireNotNull(Regex("""(?m)^$name\s*=\s*"([^"]+)"""").find(catalog)) {
            "$name not set in gradle/libs.versions.toml"
        }.groupValues[1]
    plugins {
        id("com.android.application") version catalogVersion("agp")
        id("org.jetbrains.kotlin.android") version catalogVersion("kotlin")
    }

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

// An R8 newer than AGP's own, on the classpath AGP loads from: Kotlin 2.4
// metadata needs R8 9.1.29 or newer, AGP 8.12 bundles 8.12.
buildscript {
    val catalog = file("gradle/libs.versions.toml").readText()
    val r8 = requireNotNull(Regex("""(?m)^r8\s*=\s*"([^"]+)"""").find(catalog)) {
        "r8 not set in gradle/libs.versions.toml"
    }.groupValues[1]
    repositories {
        google()
    }
    dependencies {
        classpath("com.android.tools:r8:$r8")
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") apply false
    id("org.jetbrains.kotlin.android") apply false
}


include(":app")
include(":service")
include(":common")
