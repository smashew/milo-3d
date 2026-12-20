#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -z "${DEVELOPER_DIR:-}" && -d /Applications/Xcode.app/Contents/Developer ]]; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi
if ! xcrun --sdk iphonesimulator --show-sdk-path >/dev/null; then
  echo 'Install Xcode and its iOS platform, then rerun this check.' >&2
  exit 1
fi
xcodebuild -project build/ios/SecretStation.xcodeproj -scheme SecretStation \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$PWD/build/DerivedData" CODE_SIGNING_ALLOWED=NO build
