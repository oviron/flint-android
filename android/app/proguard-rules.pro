# Crash reports (Bugsink) cannot map obfuscated names back: keep names and
# line numbers, so a stack reads as the source. Shrinking stays. The code is
# GPL and public; obfuscation hid nothing.
-dontobfuscate
-keepattributes SourceFile,LineNumberTable

# Gson reflection — model + service.models are full Gson-serialized
# tree, every field must survive R8 to allow reflective access.
-keep class io.github.oviron.flint.models.** { *; }
-keep class io.github.oviron.flint.service.models.** { *; }
# Pending crash records, read back by Gson (common/telemetry/PendingCrashes.kt).
-keep class io.github.oviron.flint.common.telemetry.PendingCrash { *; }
-keep class io.github.oviron.flint.common.telemetry.CrashFrame { *; }

# libmihomo JNI surface — libmihomo-jni.so's JNI_OnLoad calls FindClass
# on these symbols + GetMethodID on their methods. R8 pruning here
# SIGABRTs :remote at load time. The pinned .aar's consumer rules keep
# them too; they stay listed here because scripts/check_minified.sh reads
# this list to check the release mapping keeps each name.
-keep interface io.github.oviron.libmihomo.TunInterface { *; }
-keep interface io.github.oviron.libmihomo.InvokeInterface { *; }
-keep class io.github.oviron.libmihomo.Clash { *; }

# libconcord JNI surface — libconcord-jni.so's JNI_OnLoad calls FindClass
# on these symbols + GetMethodID on their methods.
-keep interface io.github.oviron.libconcord.PlatformHost { *; }
-keep interface io.github.oviron.libconcord.SessionCallback { *; }
-keep class io.github.oviron.libconcord.Concord { *; }

# BouncyCastle (AarVerifier): only the lightweight API is used, which R8 can follow
# without keeps (scripts/check_minified.sh runs it shrunk). Silence its references
# to JDK classes absent on Android.
-dontwarn org.bouncycastle.**
-dontwarn javax.naming.**
