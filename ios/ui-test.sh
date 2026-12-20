#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
python3 ios/ui-project.py
xcrun simctl bootstatus "${1:-iPhone 18 Pro}" -b
started=$(date "+%Y-%m-%d %H:%M:%S")
xcodebuild -project build/ios/Checks.xcodeproj -scheme Controls -destination "platform=iOS Simulator,name=${1:-iPhone 18 Pro}" -derivedDataPath "$PWD/build/UI" -parallel-testing-enabled NO test
bundle=$(plutil -extract CFBundleIdentifier raw build/UI/Build/Products/Debug-iphonesimulator/SecretStation.app/Info.plist)
data=$(xcrun simctl get_app_container "${1:-iPhone 18 Pro}" "$bundle" data)
python3 - "$data/Documents/controls.log" <<'PY'
import sys
from pathlib import Path
log=Path(sys.argv[1]).read_text()
print(log)
shots=[line.split()[0] for line in log.splitlines() if line.startswith("shot:")]
actual=[line.split()[0] for line in log.splitlines() if not line.startswith("shot:")]
if shots.count("shot:boss")<7 or shots.count("shot:metal")<2:
    sys.exit("No sustained fire in simulator")
expected="""dock-0-0-0-0 robot-1-20 paused robot-1-20 robot-10-20 robot-10-10
robot-10-0 dock-3-1-0-0 dock-0-1-0-1 dock-0-0-1-1 dock-0-1-0-1
gorilla dock-0-1-0-1 tiger dock-0-1-0-1 metal dock-0-1-0-1 start race steered dock-0-1-0-1""".split()
if actual!=expected:
    sys.exit("Simulator did not reach the expected gameplay states")
print("PASS simulator touch and game state transitions")
PY
xcrun simctl spawn "${1:-iPhone 18 Pro}" log show --start "$started" --style compact --predicate 'process == "SecretStation"' >build/UI/runtime.log
if grep -E 'secretstation:ERROR|shader compilation failed|SCRIPT ERROR' build/UI/runtime.log; then
  echo "Runtime rendering or script error" >&2
  exit 1
fi
