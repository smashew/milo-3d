# Simulator rendering performance

The iPhone 18 Pro simulator was tested on an Apple M5 using the same benchmark, resolution, art and game code before and after the renderer change. Each run starts a new app process and visits all six scenes twice. The second pass shows steady gameplay more closely. The original column predates the visual upgrade and uses an earlier ship view. The before column uses the upgraded visuals and the prior renderer.

## Second pass

Frame rates are in FPS. The last column shows the slower of the two updated p95 frame times. Lower times are better.

| Scene | Original | Before fix | Run 1 | Run 2 | Worst updated p95 (ms) |
|---|---:|---:|---:|---:|---:|
| Ship | 3.4 | 3.0 | 60.0 | 60.0 | 17.1 |
| Robot | 27.0 | 6.0 | 60.0 | 60.0 | 17.1 |
| Gorilla | 37.0 | 5.6 | 60.0 | 60.0 | 17.1 |
| Tiger | 40.3 | 31.8 | 60.0 | 60.0 | 17.1 |
| Octopus | 19.5 | 20.0 | 51.2 | 50.5 | 20.8 |
| Race | 20.0 | 4.0 | 60.0 | 60.0 | 17.2 |

## First pass

| Scene | Before fix | Run 1 | Run 2 |
|---|---:|---:|---:|
| Ship | 2.0 | 25.4 | 11.3 |
| Robot | 2.8 | 60.0 | 60.0 |
| Gorilla | 2.7 | 60.0 | 60.0 |
| Tiger | 2.8 | 60.0 | 60.0 |
| Octopus | 2.2 | 38.2 | 48.3 |
| Race | 2.9 | 60.0 | 60.0 |

## Interpretation

A process sample during the original run showed LLVM register allocation and GL shader interpretation. The simulator engine now specializes the vertex and fragment templates for the game's opaque meshes and textured UI. It retains the material shader code and normal transform for nonuniform scaling. The device Metal engine is unchanged.

The first ship inspection still stutters during shader compilation. The octopus has about 500 draw calls and is still the most expensive fight. Future checks should target those two cases. Sample windows last at least 3.5 real seconds per scene after a 1.5-second game timer. Faster runs advance through more animation frames, so draw counts can differ slightly. The before run included a two-second profiler sample during startup. The warm passes were unprofiled.

See [benchmark instructions](README.md#ship-inspection-and-rendering-checks). Device frame rates and sustained thermal performance require separate hardware measurements.


## Flight and boss animation update

One further iPhone 18 Pro simulator run included the angled chase camera, articulated arms, attack animation, ship banking and projected sights. The same test script and instrumented pack process were used.

| Scene | First pass FPS | Second pass FPS | Second pass p95 (ms) |
|---|---:|---:|---:|
| Ship | 15.9 | 60.0 | 16.7 |
| Robot | 60.0 | 60.0 | 17.9 |
| Gorilla | 60.0 | 60.0 | 18.0 |
| Tiger | 60.0 | 60.0 | 18.2 |
| Octopus | 48.3 | 50.4 | 21.5 |
| Race | 60.0 | 60.0 | 17.9 |

The warmed octopus result is within 0.1 FPS of the prior slower run. The warmed combat and race frame times at the 95th percentile increased by about 0.7–1.1 ms. Repeat longer runs to distinguish host variation from animation cost. The benchmark follows the same scripted scene starts as before. It does not cover every combination of attacks and player inputs.

The second run after the edge framing correction also held 60 FPS on the warm pass for the ship, race, robot, gorilla and tiger. The octopus averaged 49.8 FPS with 21.9 ms p95. Ship inspection averaged 14.3 FPS on first entry. Both runs preceded a HUD-only change to the position of damage messages and size of combat prompts. The scripted benchmark does not fire weapons. The separate simulator touch suite covers sustained fire.
