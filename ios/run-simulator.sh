#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
device="${1:-iPhone}"
udid=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = [d for key, rows in json.load(sys.stdin)["devices"].items() if "iOS-" in key for d in rows if d["name"].startswith(sys.argv[1]) or d["udid"]==sys.argv[1]]
if not devices: sys.exit("No matching simulator installed")
print(sorted(devices,key=lambda d: d["state"]!="Booted")[0]["udid"])
' "$device")
app=build/DerivedData/Build/Products/Debug-iphonesimulator/SecretStation.app
bash ios/check-simulator.sh
xcrun simctl bootstatus "$udid" -b
xcrun simctl install "$udid" "$app"
id=$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")
xcrun simctl launch --terminate-running-process "$udid" "$id"
