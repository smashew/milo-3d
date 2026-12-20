# Milo’s First Flight

Open **First Flight.app**. Space starts the flight and holding it boosts. Steer with the arrow keys. Esc pauses or resumes. R goes back to the start. Collect eight rings. Missed rings come back automatically.

The ship, course, sound and sky are original procedural placeholders. Milo gets to choose what comes next.

## Local development

The Godot 4.8 stable arm64 editor and macOS export template are in .tools. Launch the source with `.tools/Godot.app/Contents/MacOS/Godot --path game`. Add --editor to edit visually.

Run `.tools/Godot.app/Contents/MacOS/Godot --headless --path game --script ../test.gd` to simulate a flight. Quit the game before rebuilding with `sh build.sh`. The export preset points at the template in this checkout by absolute path. Update both template paths if moving the folder.

The build is signed locally for this Mac. It has no network features, accounts, purchases or tracking.

## Native iPhone and iPad version

[Secret Station for iOS](ios/README.md) includes the workshop, four mechanical bosses, and the original eight-ring race with touch controls. The Godot iOS export uses a separate staging directory and leaves the Mac builds unchanged.
