#!/usr/bin/env bash
# Builds the probe for iOS, runs it in a new simulator and checks its answer.
# Needs a Mac with Apple Silicon and Xcode with an iOS simulator runtime.
#
# The device build is only compiled and linked: running it needs a device and signing.
set -euo pipefail
cd "$(dirname "$0")/../.."
PATH="$(./setup.sh):$PATH"

# Not the language of a new simulator, so that only reading the setting can give it.
expected=de-DE
device="iPhone 17"
out=build/ios

# macOS has no `timeout`: this ends a command that hangs, with status 142.
limit() { perl -e 'alarm shift; exec @ARGV or die "cannot run $ARGV[0]: $!\n"' "$@"; }

build() { # Blood target, SDK, clang target
  local dir="$out/$1"
  mkdir -p "$dir"
  echo "Building for $1"
  # The entry is the exported function, not the package.
  blood build probe.probe_language --emit staticlib --target "$1" \
    --emit-header "$dir/probe.h" -o "$dir/libapp.a"
  # A static library carries no frameworks, so the program links CoreFoundation.
  if ! xcrun --sdk "$2" clang -target "$3" -Wall -Wextra -Werror -I"$dir" tests/ios/main.c \
    "$dir/libapp.a" -framework CoreFoundation -o "$dir/probe"; then
    echo "----- undefined symbols of libapp.a -----" >&2
    xcrun nm -u "$dir/libapp.a" | sort -u >&2 || true
    exit 1
  fi
}

rm -rf "$out"
build ios-arm64 iphoneos arm64-apple-ios17.4
build ios-sim-arm64 iphonesimulator arm64-apple-ios17.4-simulator
program="$PWD/$out/ios-sim-arm64/probe"

echo "Starting a new $device simulator"
udid=$(limit 300 xcrun simctl create bnprobe "$device")
finish() {
  status=$?
  if [ "$status" != 0 ]; then
    [ "$status" != 142 ] || echo "A command took too long and was stopped" >&2
    echo "----- crash reports -----"
    find "$HOME/Library/Logs/DiagnosticReports" -name 'probe*' -exec head -60 {} + || true
  fi
  limit 60 xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true
  limit 60 xcrun simctl delete "$udid" || true
  # The Bash 3.2 of macOS can lose the status in a trap.
  exit "$status"
}
trap finish EXIT
limit 60 xcrun simctl boot "$udid"
limit 600 xcrun simctl bootstatus "$udid" -b

# Runs the probe and leaves its line in `answer`. Through a file, because a program that
# hangs would keep a pipe open.
ask() {
  local status=0
  limit 120 xcrun simctl spawn "$udid" "$program" >"$out/answer" || status=$?
  answer=$(cat "$out/answer")
  echo "The probe printed: $answer"
  [ "$status" = 0 ] || { echo "The probe ended with status $status" >&2; exit "$status"; }
}

echo "Asking before the language is set"
ask
[ "$answer" != "language=$expected" ] ||
  { echo "The simulator already answers $expected: the test could not fail" >&2; exit 1; }

limit 60 xcrun simctl spawn "$udid" defaults write -g AppleLanguages -array "$expected"
echo "Asking after setting it to $expected"
ask
[ "$answer" = "language=$expected" ] ||
  { echo "Wrong answer: $answer (expected language=$expected)" >&2; exit 1; }
