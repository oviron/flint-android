#!/usr/bin/env bash
# Checks a minified release build (dart setup.dart android) where R8 can break
# it without failing the build:
#  - the classes libmihomo-jni.so finds by name over JNI keep their names;
#  - AarVerifier, shrunk by the same R8 with the app's rules, still accepts the
#    pinned wrapper and refuses broken ones.
# Run from anywhere after the build; needs java, curl and the Gradle cache.
set -euo pipefail
cd "$(dirname "$0")/.."

mapping=build/app/outputs/mapping/release/mapping.txt
[ -f "$mapping" ] || { echo "::error::no $mapping; build the release APK first"; exit 1; }
r8_version=$(sed -n 's/^# compiler_version: //p' "$mapping" | head -1)
echo "R8 $r8_version"

aar=$(find android/core/libs -name 'libmihomo-android-v*.aar' | head -1)
[ -n "$aar" ] || { echo "::error::no pinned wrapper in android/core/libs"; exit 1; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
unzip -p "$aar" classes.jar > "$work/wrapper.jar"
wrapper_classes=$(unzip -Z1 "$work/wrapper.jar")

# JNI: every class or interface kept by name in proguard-rules.pro under
# io.github.oviron.libmihomo is in the wrapper and mapped to itself.
fail=0
checked=0
while read -r name; do
  checked=$((checked + 1))
  if ! grep -qxF "${name//.//}.class" <<<"$wrapper_classes"; then
    echo "::error::proguard-rules.pro keeps $name, which the wrapper does not have"
    fail=1
  elif grep -qxF "$name -> $name:" "$mapping"; then
    echo "ok    kept: $name"
  else
    echo "::error::$name is renamed or removed by R8"
    fail=1
  fi
done < <(sed -En 's/^-keep (class|interface) (io\.github\.oviron\.libmihomo\.[A-Za-z0-9_$]+) .*/\2/p' \
  android/app/proguard-rules.pro)
[ "$checked" -gt 0 ] || { echo "::error::no JNI keep rules found in proguard-rules.pro"; exit 1; }
[ "$fail" = 0 ] || exit 1

# The R8 that built the APK, as a command-line tool.
curl -fsSL -o "$work/r8.jar" \
  "https://dl.google.com/android/maven2/com/android/tools/r8/$r8_version/r8-$r8_version.jar"

catalog=android/gradle/libs.versions.toml
version_of() { sed -n "s/^$1 = \"\(.*\)\"/\1/p" "$catalog"; }
jar_in_cache() {
  local jar
  jar=$(find "$HOME/.gradle/caches/modules-2/files-2.1" -name "$1" | head -1)
  [ -n "$jar" ] || { echo "::error::$1 is not in the Gradle cache" >&2; exit 1; }
  echo "$jar"
}
bc=$(version_of bouncycastle)
libs=(
  "$(jar_in_cache "bcprov-jdk18on-$bc.jar")"
  "$(jar_in_cache "bcpg-jdk18on-$bc.jar")"
  "$(jar_in_cache "bcutil-jdk18on-$bc.jar")"
  "$(jar_in_cache "kotlin-stdlib-$(version_of kotlin).jar")"
)

classes=build/app/tmp/kotlin-classes/release
mkdir -p "$work/app" "$work/check"
cp "$classes"/io/github/oviron/flint/AarVerifier*.class "$work/app/"
(cd "$work" && mkdir -p in/io/github/oviron/flint && mv app/*.class in/io/github/oviron/flint/ \
  && jar cf app.jar -C in .)
javac -cp "$work/app.jar" -d "$work/check" scripts/MinifiedAarVerifierCheck.java
jar cf "$work/check.jar" -C "$work/check" .

optimize=$(find build/app/intermediates/default_proguard_files -name 'proguard-android-optimize.txt-*' | head -1)
[ -n "$optimize" ] || { echo "::error::AGP's proguard-android-optimize.txt not found"; exit 1; }
cat > "$work/check.pro" <<'RULES'
-keep class MinifiedAarVerifierCheck { public static void main(java.lang.String[]); }
-dontwarn java.**
-dontwarn org.jetbrains.annotations.**
RULES
java -cp "$work/r8.jar" com.android.tools.r8.R8 --classfile --release \
  --lib "${JAVA_HOME:?}" --output "$work/shrunk.jar" \
  --pg-conf "$optimize" --pg-conf android/app/proguard-rules.pro --pg-conf "$work/check.pro" \
  "$work/check.jar" "$work/app.jar" "${libs[@]}" > "$work/r8.log" 2>&1 \
  || { cat "$work/r8.log"; exit 1; }
# Signed BouncyCastle manifests no longer match the shrunk classes.
zip -q -d "$work/shrunk.jar" 'META-INF/*.SF' 'META-INF/*.RSA' 'META-INF/*.DSA' >/dev/null 2>&1 || true

version=${aar##*-v}; version=${version%.aar}
fingerprint=$(sed -n 's/.*const val SIGNER_FPR = "\([0-9A-F]\{40\}\)".*/\1/p' \
  android/app/src/main/kotlin/io/github/oviron/flint/AarInstaller.kt)
assets=android/app/src/main/assets
java -cp "$work/shrunk.jar" MinifiedAarVerifierCheck "$fingerprint" \
  "$assets/oviron-signing.pub.asc" "$assets/oviron-signing-hybrid.pub" "$aar" "$version" "$work"
echo "Minified build checks passed"
