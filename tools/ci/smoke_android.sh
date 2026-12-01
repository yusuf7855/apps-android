#!/usr/bin/env bash
# Launch smoke test for a release APK on a running emulator: install it,
# start its launcher activity and fail if it crashes or is not running
# 20 s later. Catches release-only startup crashes (R8 stripping something
# the app needs) that unit and widget tests cannot see.
#
#   tools/ci/smoke_android.sh <apk> <package>
#
# A crash (FATAL EXCEPTION / ANR) fails at once. A process that simply
# vanished without a crash (the emulator still booting its own services
# can kill it) gets one more launch: a real startup bug repeats.
set -euo pipefail
apk=$1
pkg=$2

adb install -r "$apk"
activity=$(adb shell cmd package resolve-activity --brief "$pkg" | tail -n 1 | tr -d '\r')

# What the log says about this app: crashes, ANRs, kills, deaths.
app_log() {
  adb logcat -d | grep -E "FATAL EXCEPTION|AndroidRuntime|ANR in $pkg|$pkg|lowmemorykiller|lmkd" |
    grep -vE "gs\.intelligence|IndexDataConverter" | tail -n 60 || true
}

for attempt in 1 2; do
  adb logcat -c
  adb shell am force-stop "$pkg"
  echo "launch $attempt: $activity"
  adb shell am start -W -n "$activity"
  sleep 20

  if adb logcat -d | grep -qE "FATAL EXCEPTION|ANR in $pkg"; then
    echo "::error::$pkg crashed at launch"
    adb logcat -d | grep -A40 -E "FATAL EXCEPTION|ANR in" | head -n 80
    exit 1
  fi
  pid=$(adb shell pidof "$pkg" | tr -d '\r' || true)
  if [ -n "$pid" ]; then
    echo "$pkg launched and is still running (pid $pid)"
    exit 0
  fi
  echo "::warning::$pkg is not running 20 s after launch $attempt (no crash in the log)"
  app_log
done
echo "::error::$pkg is not running 20 s after launch, twice"
exit 1
