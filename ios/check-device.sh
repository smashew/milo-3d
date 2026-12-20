#!/bin/bash
# Compile for an actual iPhone or iPad without requiring signing credentials.
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
xcodebuild -project build/ios/SecretStation.xcodeproj -scheme SecretStation \
  -configuration Release -destination 'generic/platform=iOS' \
  -derivedDataPath "$PWD/build/DerivedData" CODE_SIGNING_ALLOWED=NO build
