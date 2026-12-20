#!/bin/bash
# Build, verify, install, then launch the Debug app on a paired physical phone.
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
project=build/ios/SecretStation.xcodeproj
test -d "$project" || bash ios/build.sh export
phone=$(xcrun xcdevice list --timeout 5 | python3 -c '
import json,sys
phones=[d for d in json.load(sys.stdin)
        if d.get("simulator") is False and d.get("platform")=="com.apple.platform.iphoneos"
        and d.get("modelCode","").startswith("iPhone") and (not sys.argv[1] or d["identifier"]==sys.argv[1])]
if not phones: sys.exit("No physical iPhone found. Connect and unlock it, then trust this Mac.")
ready=[d for d in phones if d.get("available")]
if not ready: sys.exit(phones[0].get("error",{}).get("description","iPhone unavailable. Check pairing and Developer Mode in Xcode."))
if len(ready)>1: sys.exit("Multiple iPhones available. Pass the intended UDID as the first argument.")
print(ready[0]["identifier"])
' "${1:-}")
options=(-project "$project" -scheme SecretStation -configuration Debug
  -destination "platform=iOS,id=$phone" -derivedDataPath "$PWD/build/DeviceData")
if [[ -n "${APPLE_TEAM_ID:-}" ]]; then options+=("DEVELOPMENT_TEAM=$APPLE_TEAM_ID"); fi
if [[ -n "${BUNDLE_ID:-}" ]]; then options+=("PRODUCT_BUNDLE_IDENTIFIER=$BUNDLE_ID"); fi
xcodebuild "${options[@]}" -allowProvisioningUpdates -allowProvisioningDeviceRegistration build
app="$PWD/build/DeviceData/Build/Products/Debug-iphoneos/SecretStation.app"
codesign --verify --deep --strict "$app"
test -s "$app/embedded.mobileprovision"
id=$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")
xcrun devicectl device install app --device "$phone" "$app"
xcrun devicectl device process launch --device "$phone" --terminate-running-process "$id"
sleep 10
if ! xcrun devicectl device info processes --device "$phone" | grep -F 'SecretStation.app/SecretStation'; then
  echo "Could not verify Secret Station stayed open. Check the phone and Xcode device logs." >&2
  exit 1
fi
echo "Secret Station is running on the iPhone."
