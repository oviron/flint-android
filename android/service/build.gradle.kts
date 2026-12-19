import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.library")
    id("org.jetbrains.kotlin.android")
    id("kotlin-parcelize")
}

android {
    namespace = "io.github.oviron.flint.service"
    compileSdk = libs.versions.compileSdk.get().toInt()

    defaultConfig {
        minSdk = libs.versions.minSdk.get().toInt()
    }

    buildFeatures {
        aidl = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // The service logs through android.util.Log, which the JVM tests only have as stubs.
    testOptions {
        unitTests.isReturnDefaultValues = true
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}


dependencies {
    implementation(project(":common"))
    implementation(libs.gson)
    implementation(libs.androidx.core)
    implementation(libs.kotlinx.coroutines.android)
    compileOnly(fileTree("../core/libs") { include("libmihomo-android-v*.aar", "libconcord-android-v*.aar") })
    testImplementation(fileTree("../core/libs") { include("libmihomo-android-v*.aar", "libconcord-android-v*.aar") })
    testImplementation(libs.junit)
    testImplementation(libs.kotlinx.coroutines.test)
}
