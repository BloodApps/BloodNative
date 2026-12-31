#!/usr/bin/env bash
# Boots an emulator, installs the APK of build.sh and checks the answer of the probe.
# Needs ANDROID_HOME with the command-line tools, and KVM.
#
# The image is x86-64 Android 11 with Google APIs: it runs arm64 libraries by translation,
# and Blood builds no x86-64 Android library.
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${ANDROID_HOME:?set it to the Android SDK}"

# Not the language of the image, so that only reading the setting can give it.
expected=de-DE
image="system-images;android-30;google_apis;x86_64"
app=org.bloodapps.bloodnative.probe
out=build/android
apk=$out/probe.apk

[ -f "$apk" ] || { echo "$apk is missing: run tests/android/build.sh first" >&2; exit 1; }
[ -w /dev/kvm ] || { echo "/dev/kvm is not writable: the emulator needs KVM" >&2; exit 1; }

tools="$ANDROID_HOME/cmdline-tools/latest/bin"
export PATH="$ANDROID_HOME/platform-tools:$PATH"
export ANDROID_SERIAL=emulator-5554
export ANDROID_AVD_HOME="$PWD/$out/avd"

# `yes` ends with a broken pipe, which must not count as a failure.
set +o pipefail
yes | "$tools/sdkmanager" --install platform-tools emulator "$image" >"$out/sdkmanager.log" ||
  { tail -50 "$out/sdkmanager.log" >&2; exit 1; }
set -o pipefail
mkdir -p "$ANDROID_AVD_HOME"
echo no | "$tools/avdmanager" create avd --force -n bnprobe -k "$image"

"$ANDROID_HOME/emulator/emulator" -avd bnprobe -port 5554 -no-window -no-audio \
  -no-boot-anim -no-snapshot -gpu swiftshader_indirect >"$out/emulator.log" 2>&1 &
emulator=$!

finish() {
  status=$?
  if [ "$status" != 0 ]; then
    echo "----- emulator log -----"
    tail -100 "$out/emulator.log" || true
    echo "----- crashes -----"
    timeout 30 adb logcat -d -b crash || true
    echo "----- logcat -----"
    timeout 30 adb logcat -d -t 1000 || true
    echo "----- probe -----"
    timeout 30 adb logcat -d -s bnprobe || true
  fi
  kill "$emulator" 2>/dev/null || true
}
trap finish EXIT

echo "Waiting for the emulator to boot"
SECONDS=0
until [ "$(timeout 10 adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do
  kill -0 "$emulator" 2>/dev/null || { echo "The emulator stopped" >&2; exit 1; }
  [ "$SECONDS" -lt 600 ] || { echo "The emulator did not boot in 10 minutes" >&2; exit 1; }
  sleep 5
done

property() { timeout 30 adb shell getprop "$1" | tr -d '\r'; }

abis=$(property ro.product.cpu.abilist)
case ",$abis," in
  *,arm64-v8a,*) ;;
  *) echo "The image cannot run arm64-v8a, only $abis" >&2; exit 1 ;;
esac

# Only root may set the language of the system.
timeout 60 adb root
timeout 60 adb wait-for-device
for name in persist.sys.locale ro.product.locale; do
  [ "$(property "$name")" != "$expected" ] ||
    { echo "$name is already $expected: the test could not fail" >&2; exit 1; }
done
timeout 30 adb shell setprop persist.sys.locale "$expected"
[ "$(property persist.sys.locale)" = "$expected" ] || { echo "Could not set the language" >&2; exit 1; }

timeout 180 adb install "$apk"
timeout 30 adb logcat -c
timeout 60 adb shell am start -n "$app/android.app.NativeActivity"

SECONDS=0
while [ "$SECONDS" -lt 60 ]; do
  log=$(timeout 30 adb logcat -d -v raw -s bnprobe | tr -d '\r')
  if grep -qx "language=$expected" <<<"$log"; then
    echo "The probe answered language=$expected"
    exit 0
  fi
  if answer=$(grep -E '^(language|trap)=' <<<"$log"); then
    echo "Wrong answer: $answer (expected language=$expected)" >&2
    exit 1
  fi
  sleep 1
done
echo "The probe gave no answer in 60 seconds" >&2
exit 1
