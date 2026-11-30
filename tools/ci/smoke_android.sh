#!/usr/bin/env bash
# Launch smoke test for a release APK on a running emulator: install it,
# start its launcher activity and fail if it crashes or is not running
# 20 s later. Catches release-only startup crashes (R8 stripping something
# the app needs) that unit and widget tests cannot see.
#
#   tools/ci/smoke_android.sh <apk> <package>
set -euo pipefail
apk=$1
pkg=$2

adb install -r "$apk"
adb logcat -c
activity=$(adb shell cmd package resolve-activity --brief "$pkg" | tail -n 1 | tr -d '\r')
echo "launching $activity"
adb shell am start -W -n "$activity"
sleep 20

if adb logcat -d | grep -qE "FATAL EXCEPTION|ANR in $pkg"; then
  echo "::error::$pkg crashed at launch"
  adb logcat -d | grep -A40 -E "FATAL EXCEPTION|ANR in" | head -n 80
  exit 1
fi
pid=$(adb shell pidof "$pkg" | tr -d '\r' || true)
if [ -z "$pid" ]; then
  echo "::error::$pkg is not running 20 s after launch"
  adb logcat -d | tail -n 80
  exit 1
fi
echo "$pkg launched and is still running (pid $pid)"
