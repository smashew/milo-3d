# Secret Station for iPhone and iPad

Open `build/ios/SecretStation.xcodeproj` from the project root. Keep it beside its frameworks and SecretStation.pck. This is a native Godot build using Metal, with the same station, bosses, and flight course as the Mac game. The app runs in landscape on iOS or iPadOS 16 or later with an A12 or newer processor. The 3D viewport expands to fill the screen while the controls stay inset from the edges. Workshop progress stays on the device.

## Run in Xcode

1. Install Xcode and iOS platform support, open it, and finish Apple's first-launch setup.
2. Choose the SecretStation scheme. For a simulator, select an installed iPhone or iPad simulator and click Run.
3. For a device, add your Apple Account in Xcode Settings. Select the SecretStation target and choose your team under Signing & Capabilities. Automatic signing is enabled. If the bundle ID is unavailable, change it to your own unique ID.
4. Connect and trust the device, enable Developer Mode if prompted, select it as the run destination, and click Run.

## Controls

- The hangar illustration shows the base fighter. Tap 3D ship to inspect the rotating model with your fitted upgrades. Tap Hangar to return.
- Tap a boss name or Race. The station also converts blasters to armor and back, and builds mech arms from parts.
- Drag the left thumbstick to steer. Small movements give fine control, and diagonal drags combine both axes. In the race, tap Boost for a burst or hold it for half a second to brake. Finish all eight rings to reach the eye boss.
- In combat, select 1, 2, or 3. Tap Fire for one shot or hold for automatic fire. During a flyover one shot is queued until the ship levels out. On the robot, push the stick up or down to arc over or under it. The two Orbit buttons circle it.
- Against the tiger, shoot the three claw waves, push up during dizziness, then fire at the head. Against the metal octopus, remove all eight arms and tap Turn to see the rear target.
- Tap Pause to take a break. Station leaves a fight without a reward.

## Deploy to a physical iPhone

Once Xcode shows a signing team and an available, trusted iPhone, run `bash ios/deploy-iphone.sh`. This uses the current Xcode project and its existing game pack. It requests automatic provisioning, verifies the signature, installs the app, and checks the process after ten seconds. If multiple phones are connected, pass the desired UDID as the first argument. Confirm the workshop appears and try starting a race on the phone.

The unsigned app produced by check-device.sh cannot be installed directly. Use the signed deployment command or Xcode Run.

## Rebuild

Run from the repository root. Godot 4.8 and its verified iOS template are already in .tools on this Mac. Elsewhere set GODOT to the Godot executable and IOS_TEMPLATE to ios.zip extracted from the matching Godot export templates.

```sh
bash ios/build.sh test
bash ios/build.sh preview
bash ios/build.sh export
bash ios/check-simulator.sh
```

Preview supports mouse clicks in the desktop Godot player. The test uses synthetic touch events and a separate editor save. The simulator check compiles a generic unsigned simulator build using Xcode. It does not install on a device.

Export stages a copy in .tools/ios-game. Edit the original scripts in game/ and the iOS settings in ios/. The exporter retains the team and bundle ID selected in the existing Xcode project. Set APPLE_TEAM_ID and BUNDLE_ID to override them.

### Apple Silicon simulator

The 4.8 template used here labels the simulator library as universal but ships only Intel code in that slice. The bundled device slice contains arm64 and uses Metal. The local simulator build uses Godot's OpenGL ES renderer. The device build stays on the official template.

The local build directory already contains the simulator fallback. For a fresh checkout, unpack Godot's 4.8-stable source into `.tools/godot-4.8-stable` and install SCons and zstandard into `.tools/scons` using Python 3.12. Use a dedicated source copy because the simulator build script changes its renderer selection. Do not use that copy to build for devices.

```sh
PYTHON=python3.12 bash ios/simulator-engine.sh
bash ios/build.sh export
bash ios/check-device.sh
bash ios/check-simulator.sh
bash ios/run-simulator.sh iPhone
bash ios/run-simulator.sh iPad
```

The two checks compile unsigned builds for device and simulator. The last two commands install and launch the simulator build. To see the game, open Simulator from Xcode's developer tools. Physical installs still require signing. The source for the simulator engine is [Godot 4.8-stable](https://github.com/godotengine/godot/tree/4.8-stable).

## Simulator regression checks

Open **SecretStation.xcodeproj** for the game. Checks.xcodeproj is a generated test harness. When the simulator engine exists, export reinstalls it automatically. The simulator uses lower-detail geometry, a static sky, simplified shaders and a 1× framebuffer to reduce CPU rendering time. The first 3D ship view can still stutter while shaders compile. The simulator shader templates in `ios/sim-shaders.py` are specific to this game’s opaque meshes and HUD. Review them before introducing skeletal animation, compressed mesh attributes, instanced geometry or new canvas shaders. Physical iOS builds use the original Metal engine and full artwork.

From the project root, with the exported game available, run these checks.

```sh
python3 ios/gameplay.py
python3 ios/verify.py
bash ios/ui-test.sh 'iPhone 18 Pro'
bash ios/check-device.sh
```

The gameplay suite uses disposable saves and accelerated Godot tests for the eight rings, the original alien and the four workshop bosses. It also checks acceleration, banking, elbow alignment, recoil, pausing and camera framing at the edges of the arena. Xcode UI testing uses a separate simulator save. It taps through a robot victory, checks the reward and upgrade totals, holds Fire against the other three bosses, launches the race, drags the stick and returns home. The test fails if the recorded sequence differs. Screenshots are attached to the test result in build/UI/Logs/Test. The device build check is unsigned and never contacts a phone.

To launch normally after testing, run `bash ios/run-simulator.sh 'iPhone 18 Pro'` or click Run in Xcode with the SecretStation scheme. Use an installed simulator name on other Macs.

## Ship inspection and rendering checks

From the station, tap **3D ship**. Drag sideways to turn the ship and vertically to tilt it. It resumes turning after three seconds. Tap **Hangar** to return to mission selection.

The device renderer uses alloy panels and a view-dependent reflection map. The simulator approximates rim lighting and highlights at mesh vertices and skips both texture lookups. Both renderers batch rigid geometry separately from moving parts. See [performance measurements](PERFORMANCE.md) for the tradeoffs.

After exporting and building the simulator app, use a unique run name for each benchmark.

```sh
bash ios/benchmark.sh review-01 'iPhone 18 Pro'
```

This temporarily installs an instrumented pack, runs two passes and restores the simulator app from DerivedData. The report in `.tools/bench-review-01/report` lists pass, scene, frames per second, 95th percentile frame time in milliseconds, draw calls and visible primitives. Run separately from UI tests and builds.
