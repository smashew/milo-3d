#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
device="${2:-iPhone 18 Pro}"
id=com.smashew.milo.secretstation
original="$PWD/build/DerivedData/Build/Products/Debug-iphonesimulator/SecretStation.app"
dest="$PWD/.tools/bench-${1:-$(date +%s)}"
mkdir "$dest"
bash ios/build.sh stage
cp -R .tools/ios-game "$dest/game"
sed -i '' '/^func _ready():/a\
	call_deferred("measure")
' "$dest/game/mobile_controls.gd"
cat ios/benchmark.gd >> "$dest/game/mobile_controls.gd"
ditto "$original" "$dest/SecretStation.app"
.tools/Godot.app/Contents/MacOS/Godot --headless --path "$dest/game" --export-pack iOS "$dest/SecretStation.app/SecretStation.pck" >"$dest/export.log" 2>&1
xcrun simctl bootstatus "$device" -b
xcrun simctl install "$device" "$dest/SecretStation.app"
restore() {
 xcrun simctl terminate "$device" "$id" >/dev/null 2>&1 || true
 xcrun simctl install "$device" "$original"
}
trap restore EXIT
log="$(xcrun simctl get_app_container "$device" "$id" data)/Documents/bench.txt"
: > "$log"
xcrun simctl launch --terminate-running-process "$device" "$id"
sleep 6
for i in {1..100}; do
 if grep -qs done "$log"; then cat "$log" > "$dest/report"; cat "$dest/report"; exit 0; fi
 sleep 2
done
exit 1
