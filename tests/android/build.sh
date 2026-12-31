#!/usr/bin/env bash
# Builds the probe for Android into build/android/probe.apk, on x86-64 Linux.
# Needs ANDROID_HOME with build-tools 36.0.0 and platform android-34, ANDROID_NDK_HOME and a JDK.
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${ANDROID_HOME:?set it to the Android SDK}" "${ANDROID_NDK_HOME:?set it to the Android NDK}"
PATH="$(./setup.sh):$PATH"

out=build/android
lib=$out/apk/lib/arm64-v8a
rm -rf "$out"
mkdir -p "$lib"

# The entry is the exported function, not the package.
blood build probe.probe_language --emit cdylib --target android-arm64 \
  --emit-header "$out/probe.h" -o "$lib/libapp.so"

clang="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android28-clang"
"$clang" -shared -fPIC -Wall -Wextra -Werror -I"$out" tests/android/host.c \
  -L"$lib" -lapp -llog -landroid -Wl,--no-undefined -Wl,-z,max-page-size=16384 -o "$lib/libhost.so"

tools="$ANDROID_HOME/build-tools/36.0.0"
"$tools/aapt2" link -I "$ANDROID_HOME/platforms/android-34/android.jar" \
  --manifest tests/android/AndroidManifest.xml -o "$out/unaligned.apk"
(cd "$out/apk" && zip -q -r ../unaligned.apk lib)
"$tools/zipalign" -P 16 -f 4 "$out/unaligned.apk" "$out/aligned.apk"

# A test key that lives for this build only, so that no key is stored or published.
key="$out/throwaway.keystore"
trap 'rm -f "$key"' EXIT
keytool -genkeypair -keystore "$key" -storepass android -keypass android \
  -alias probe -keyalg RSA -keysize 2048 -validity 30 -dname "CN=probe"
"$tools/apksigner" sign --ks "$key" --ks-pass pass:android --out "$out/probe.apk" "$out/aligned.apk"
"$tools/apksigner" verify "$out/probe.apk"
"$tools/zipalign" -c -P 16 4 "$out/probe.apk"
echo "Built $out/probe.apk"
