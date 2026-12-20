#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .tools/armor
cp game/*.gd game/*.gdshader game/*.cfg game/project.godot .tools/armor/
sed 's/flight.gd/tiger.gd/' game/flight.tscn > .tools/armor/flight.tscn
sed -i '' 's/Milo.s First Flight/Milo Mech Tiger/g' .tools/armor/project.godot
sed -i '' 's/com.milo.firstflight/com.milo.tiger/' .tools/armor/export_presets.cfg
.tools/Godot.app/Contents/MacOS/Godot --headless --path .tools/armor --export-release macOS "../../Milo Mech Tiger.app"
