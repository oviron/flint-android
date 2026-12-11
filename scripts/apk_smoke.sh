#!/usr/bin/env bash
# Boot-smoke one APK on an emulator: install it, start its launcher entry,
# wait until the app's own window has the focus (the splash screen is gone),
# then watch it for a while. Fails on a crash of the app or of its :remote
# process (the crash buffer: Java exceptions, native aborts, JNI and ART
# checks), or if the app is not running at the end. Catches R8-keep and JNI
# signature drift.
#
#   apk_smoke.sh <apk>
#
# SMOKE_READY_S (default 120) bounds the wait for the main screen and
# SMOKE_OBSERVE_S (default 20) the watch after it. With more than one device
# attached, set ANDROID_SERIAL.
set -euo pipefail

apk=${1:-}
[ -n "$apk" ] || { echo "usage: apk_smoke.sh <apk>" >&2; exit 2; }
[ -f "$apk" ] || { echo "::error::no APK at $apk"; exit 1; }
ready_s=${SMOKE_READY_S:-120}
observe_s=${SMOKE_OBSERVE_S:-20}
echo "Smoke target: $apk"

aapt2=$(find "$ANDROID_HOME/build-tools" -maxdepth 2 -name aapt2 | sort -V | tail -1)
pkg=$("$aapt2" dump packagename "$apk")
echo "Package: $pkg"

# A crash record names its process: "Process: <name>, PID" for a Java
# exception, "Cmdline: <name>" and ">>> <name> <<<" in a native tombstone.
pkg_re=${pkg//./\\.}
crash_re="(Process: |Cmdline: |>>> )$pkg_re(:remote)?(,| |$)"

crashed() {
  local log
  log=$(adb logcat -d -b crash 2>/dev/null || true)
  if grep -Eq "$crash_re" <<<"$log"; then
    echo "::error::APK smoke found a crash of $pkg:"
    printf '%s\n' "$log" | head -60
    return 0
  fi
  return 1
}

alive() { adb shell pidof "$pkg" >/dev/null 2>&1; }

# The focused window, as "<package>/<activity>" once the app's own window has
# it; the splash screen is titled "Splash Screen <package>".
focused() {
  local win
  win=$(adb shell dumpsys window 2>/dev/null || true)
  grep -q "mCurrentFocus=.* $pkg/" <<<"$win"
}

adb logcat -b all -c || true
adb install -r -d "$apk"
# The launcher entry is whichever icon alias is enabled.
launcher=$(adb shell cmd package resolve-activity --brief \
  -a android.intent.action.MAIN -c android.intent.category.LAUNCHER "$pkg" | tail -n1 | tr -d '\r')
[[ "$launcher" == "$pkg/"* ]] || { echo "::error::no launcher activity in $pkg: $launcher"; exit 1; }
adb shell am start -W -n "$launcher"

start=$SECONDS
until focused; do
  if crashed; then exit 1; fi
  if [ $((SECONDS - start)) -ge "$ready_s" ]; then
    echo "::error::$pkg showed no main screen within ${ready_s}s"
    adb shell dumpsys window 2>/dev/null | grep -E "mCurrentFocus|mFocusedApp" || true
    exit 1
  fi
  sleep 2
done
echo "Main screen after $((SECONDS - start))s; watching for ${observe_s}s"

start=$SECONDS
while [ $((SECONDS - start)) -lt "$observe_s" ]; do
  if crashed; then exit 1; fi
  sleep 2
done
if crashed; then exit 1; fi
if ! alive; then
  echo "::error::process $pkg not running ${observe_s}s after its main screen"
  exit 1
fi
echo "APK smoke OK: $pkg reached its main screen and stayed up, no crash"
