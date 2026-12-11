#!/usr/bin/env bash
# Checks the split APKs `dart setup.dart android` put in dist/, for the stable
# and the canary workflows alike: one APK for each ABI and nothing else, each
# with the expected package, versionName and versionCode, 16-KB aligned native
# libraries (Android 15+), within the 95 MB budget, and, with --release-cert,
# signed with the release key.
#
#   check_apks.sh --package ID --version NAME --build N [--release-cert]
#
# N is the build number: Flutter gives each split versionCode ABI*1000+N.
# Needs ANDROID_HOME with build-tools.
set -euo pipefail
cd "$(dirname "$0")/.."

# SHA-256 of the release signing certificate (also in transfer/Siblings.kt).
release_cert=305a0187eab5bed4b2e07aad7d1daa497a9c5234aec72d9c9d26ea9e8a2a1940
max_kb=97280 # 95 MB

package='' version='' build='' check_cert=false
while [ $# -gt 0 ]; do
  case "$1" in
    --package) package=$2; shift 2 ;;
    --version) version=$2; shift 2 ;;
    --build) build=$2; shift 2 ;;
    --release-cert) check_cert=true; shift ;;
    *) echo "::error::check_apks.sh: unknown argument $1" >&2; exit 2 ;;
  esac
done
[ -n "$package" ] && [ -n "$version" ] && [[ "$build" =~ ^[0-9]+$ ]] || {
  echo "usage: check_apks.sh --package ID --version NAME --build N [--release-cert]" >&2
  exit 2
}

tools="$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)"
[ -n "$tools" ] || { echo "::error::no build-tools in $ANDROID_HOME"; exit 1; }

# The ABIs setup.dart builds, and the multiplier Flutter gives each split.
abis=(armeabi-v7a arm64-v8a x86_64)
abi_code() {
  case "$1" in
    armeabi-v7a) echo 1 ;;
    arm64-v8a) echo 2 ;;
    x86_64) echo 4 ;;
  esac
}

fail=0
error() { echo "::error::$*"; fail=1; }

expected_files=()
for abi in "${abis[@]}"; do
  apk="dist/Flint-$version-android-$abi.apk"
  expected_files+=("$apk")
  if [ ! -f "$apk" ]; then
    error "missing $apk"
    continue
  fi

  # Whole outputs, then matched: a reader that stops early would fail
  # the pipe under pipefail.
  badging=$("$tools/aapt2" dump badging "$apk")
  badging=${badging%%$'\n'*}
  echo "$badging"
  expected="package: name='$package' versionCode='$(($(abi_code "$abi") * 1000 + build))' versionName='$version'"
  [[ "$badging" == "$expected"* ]] || error "$apk: expected $expected"

  if $check_cert; then
    certs=$("$tools/apksigner" verify --print-certs "$apk") || certs=''
    grep -q "certificate SHA-256 digest: $release_cert" <<<"$certs" \
      || error "$apk is not signed with the release key"
  fi

  "$tools/zipalign" -P 16 -c 4 "$apk" \
    || error "$apk: native libraries are not 16-KB aligned"

  kb=$(du -k "$apk" | cut -f1)
  echo "$apk: ${kb} KB"
  [ "$kb" -le "$max_kb" ] || error "$apk exceeds the 95 MB budget"
done

shopt -s nullglob
for apk in dist/*.apk; do
  case " ${expected_files[*]} " in
    *" $apk "*) ;;
    *) error "unexpected $apk in dist/" ;;
  esac
done

exit $fail
