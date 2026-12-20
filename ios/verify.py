"""Sanity-check a generated Xcode bundle without depending on a simulator."""
from pathlib import Path
import json
import plistlib
import xml.etree.ElementTree as ET

out = Path(__file__).resolve().parents[1] / "build" / "ios"
project = out / "SecretStation.xcodeproj"
app = out / "SecretStation"
settings = (project / "project.pbxproj").read_text()
assert "UNASSIGNED" not in settings
assert 'TARGETED_DEVICE_FAMILY = "1,2"' in settings
assert "SecretStation.pck" in settings
ET.parse(project / "xcshareddata/xcschemes/SecretStation.xcscheme")
ET.parse(app / "Launch Screen.storyboard")
info = plistlib.loads((app / "SecretStation-Info.plist").read_bytes())
for suffix in ["", "~ipad"]:
    assert set(info["UISupportedInterfaceOrientations" + suffix]) == {
        "UIInterfaceOrientationLandscapeLeft", "UIInterfaceOrientationLandscapeRight"
    }
for name in ("SecretStation", "AccessKit", "MoltenVK"):
    root = out / (name + ".xcframework")
    libs = plistlib.loads((root / "Info.plist").read_bytes())["AvailableLibraries"]
    for variant in (None, "simulator"):
        lib = next(lib for lib in libs if lib["SupportedPlatform"] == "ios"
                   and lib.get("SupportedPlatformVariant") == variant
                   and "arm64" in lib["SupportedArchitectures"])
        assert (root / lib["LibraryIdentifier"] / lib["LibraryPath"]).exists()
icons = app / "Images.xcassets/AppIcon.appiconset"
for icon in json.loads((icons / "Contents.json").read_text())["images"]:
    if "filename" in icon:
        assert (icons / icon["filename"]).is_file()
pack = (out / "SecretStation.pck").read_bytes()
for name in ("intro.tscn", "intro.gdc", "mobile_controls.gdc", "workshop.gdc", "metal.gdc", "dock.gdc",
             "race.tscn", "octo.tscn", "dock.tscn", "flight.tscn"):
    assert name.encode() in pack, name
print("PASS Xcode scheme, storyboard, arm64 device and simulator libraries, icons, scenes and controls")
