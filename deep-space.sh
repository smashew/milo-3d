#!/bin/sh
set -eu
cd "$(dirname "$0")"
.tools/Godot.app/Contents/MacOS/Godot --headless --path game --export-release macOS "../Milo Deep Space.app"
