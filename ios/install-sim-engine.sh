#!/bin/bash
# Only replace the simulator archive. Keep the stock Metal device library intact.
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
lib=build/ios/SecretStation.xcframework/ios-arm64_x86_64-simulator/libgodot.a
engine=.tools/godot-4.8-stable/bin/libgodot.ios.template_release.arm64.simulator.a
xcrun lipo -verify_arch arm64 "$engine"
if xcrun lipo -verify_arch arm64 "$lib"; then
  xcrun lipo "$lib" -replace arm64 "$engine" -output "$lib.universal"
else
  xcrun lipo -create "$engine" "$lib" -output "$lib.universal"
fi
mv "$lib.universal" "$lib"
xcrun lipo -info "$lib"
