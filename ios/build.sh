#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
stage="$root/.tools/ios-game"
godot="${GODOT:-$root/.tools/Godot.app/Contents/MacOS/Godot}"
template="${IOS_TEMPLATE:-$root/.tools/ios.zip}"
out="$root/build/ios"
mkdir -p "$stage" "$out"
cp game/*.gd game/*.gdshader game/dock.tscn ios/intro.tscn ios/project.godot ios/orbit.png ios/hangar.png ios/alloy.png ios/reflection.png ios/icon.svg "$stage/"
cp game/flight.tscn "$stage/race.tscn"
sed 's/flight.gd/workshop.gd/' game/flight.tscn > "$stage/flight.tscn"
sed 's/octo.gd/metal.gd/' game/octo.tscn > "$stage/octo.tscn"
# Keep identifiers selected in Xcode when regenerating this project's files.
project="$out/SecretStation.xcodeproj/project.pbxproj"
existing_setting() {
  if [[ -f "$project" ]]; then
    awk -v name="$1" '$1 == name && $2 == "=" {gsub(/[";]/, "", $3); if ($3 != "") {print $3; exit}}' "$project"
  fi
}
team="${APPLE_TEAM_ID:-$(existing_setting DEVELOPMENT_TEAM)}"
bundle="${BUNDLE_ID:-$(existing_setting PRODUCT_BUNDLE_IDENTIFIER)}"
team="${team:-UNASSIGNED}"
bundle="${bundle:-com.smashew.milo.secretstation}"
[[ "$team" =~ ^[A-Z0-9]{10}$ && "$bundle" =~ ^[a-zA-Z0-9.-]+$ ]] || { echo "Check APPLE_TEAM_ID and BUNDLE_ID." >&2; exit 1; }
sed -e "s|@TEMPLATE@|$template|g" -e "s/@TEAM@/$team/g" -e "s/@BUNDLE@/$bundle/g" ios/export_presets.cfg > "$stage/export_presets.cfg"
case "${1:-export}" in
  stage) exit 0 ;;
  preview) exec "$godot" --path "$stage" -- --touch-test ;;
  test) exec "$godot" --headless --path "$stage" --script "$root/ios/mobile_test.gd" -- --touch-test ;;
  export) ;;
  *) echo "Usage: bash ios/build.sh [stage|test|preview|export]" >&2; exit 2 ;;
esac
test -f "$template" || { echo "Missing iOS template: $template" >&2; exit 1; }
"$godot" --headless --path "$stage" --export-release iOS "$out/SecretStation.ipa"
project="$out/SecretStation.xcodeproj/project.pbxproj"
if [[ "$team" == UNASSIGNED ]]; then
  # The exporter requires a team, but Xcode should offer the local team picker.
  sed -i '' '/DevelopmentTeam = UNASSIGNED;/d; s/DEVELOPMENT_TEAM = UNASSIGNED;/DEVELOPMENT_TEAM = "";/' "$project"
  /usr/libexec/PlistBuddy -c 'Delete :teamID' "$out/SecretStation/export_options.plist"
fi
# This game does not ask for photo library, microphone, or camera access.
info="$out/SecretStation/SecretStation-Info.plist"
for key in NSPhotoLibraryUsageDescription NSMicrophoneUsageDescription NSCameraUsageDescription; do
  if [[ "$(plutil -extract "$key" raw "$info" 2>/dev/null)" == "" ]]; then
    plutil -remove "$key" "$info" || true
  fi
done
plutil -lint "$project" "$out/SecretStation/SecretStation-Info.plist" "$out/PrivacyInfo.xcprivacy"
test -s "$out/SecretStation.pck"
test -s "$out/SecretStation.xcframework/ios-arm64/libgodot.a"
test -s "$out/SecretStation.xcframework/ios-arm64_x86_64-simulator/libgodot.a"
if [[ -s .tools/godot-4.8-stable/bin/libgodot.ios.template_release.arm64.simulator.a ]]; then
  bash ios/install-sim-engine.sh
fi
echo "Exported $out/SecretStation.xcodeproj"
