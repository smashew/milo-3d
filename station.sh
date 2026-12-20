#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .tools/armor
cp game/dock.tscn game/octo.tscn game/*.gd game/*.gdshader game/*.cfg game/project.godot .tools/armor/
sed 's/flight.gd/workshop.gd/' game/flight.tscn > .tools/armor/flight.tscn
sed -i '' 's/Milo.s First Flight/Milo Secret Station/g' .tools/armor/project.godot
sed -i '' 's/com.milo.firstflight/com.milo.station/' .tools/armor/export_presets.cfg
sed -i '' 's/octo.gd/metal.gd/' .tools/armor/octo.tscn
sed -i '' 's/flight.tscn/dock.tscn/' .tools/armor/project.godot
.tools/Godot.app/Contents/MacOS/Godot --headless --path .tools/armor --export-release macOS "../../Milo Secret Station.app"
