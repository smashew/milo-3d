#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .tools/armor
cp game/octo.tscn game/*.gd game/*.gdshader game/*.cfg game/project.godot .tools/armor/
sed 's/flight.gd/tiger.gd/' game/flight.tscn > .tools/armor/flight.tscn
sed -i '' 's/Milo.s First Flight/Milo Metal Octopus/g' .tools/armor/project.godot
sed -i '' 's/com.milo.firstflight/com.milo.octo/' .tools/armor/export_presets.cfg
.tools/Godot.app/Contents/MacOS/Godot --headless --path .tools/armor --export-release macOS "../../Milo Metal Octopus.app"
