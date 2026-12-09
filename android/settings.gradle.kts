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

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") apply false
    id("org.jetbrains.kotlin.android") apply false
}


include(":app")
include(":service")
include(":common")
