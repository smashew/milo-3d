#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .tools/armor
cp game/*.gd game/*.gdshader game/*.cfg game/project.godot .tools/armor/
sed 's/flight.gd/armor.gd/' game/flight.tscn > .tools/armor/flight.tscn
sed -i '' 's/Milo.s First Flight/Milo Triple Strike/g' .tools/armor/project.godot
sed -i '' 's/com.milo.firstflight/com.milo.triple/' .tools/armor/export_presets.cfg
.tools/Godot.app/Contents/MacOS/Godot --headless --path .tools/armor --export-release macOS "../../Milo Triple Strike.app"
