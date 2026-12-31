# ZA-SP28 · Pinnevoegel

**31 December 2026 · Kingdom of Dreams · Standalone enemy trial**

Open [pinnevoegel_trial.tscn](../project/pinnevoegel_trial.tscn) in Godot 4.8 and press **F6**. Moon Court starts on Medium with the water pistol. Entering the fourth campaign hall still leads to the temporary 4-1 encounter.

## A fight in two courts

Shoot the copper-crested Korrel once in the first court. Watch the crescent patterns on its butterfly partner turn turquoise. Two spirals of wind travel towards the Korrel. On the final beat, blue droplets lift away and the sand lightens. If it can see you, the butterfly now prepares a countershot. The crescents turn amber and its aim is fixed. Step sideways.

At the next pair, try hitting the butterfly while the spirals are visible. A single pistol jet through a wing cuts the wind and leaves the Korrel damp. The butterfly folds its wings and falters for 1.05 seconds. Aim for the face during that opening. A third Korrel on the right can join the fight.

You can also finish a Korrel before the last wingbeat. It stays asleep. Only the key under the great crescent is required to exit. The gate is behind the starting point. For a full score, explore the eastern flower beds and the starlit alcove west of the second court.

## Tuning

| Difficulty | Soak to sleep | Clean pistol headshots | Fan time | Maximum soak removed | Sand warning |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 8 | 4 | 1.50 s | 2 | 0.86 s |
| Medium | 10 | 5 | 1.18 s | 3 | 0.68 s |
| Hard | 12 | 6 | 0.90 s | 3 | 0.52 s |

A body or wing hit counts once. The head takes double jet damage. The butterfly patrols in a figure eight, approaches from the side and retreats towards the opposite side after firing. It fires a loose pinch at 15 m/s for 16 drowsiness. Range, a solid obstacle or a sleeping partner can break the fan. The butterfly must wait 4.5 seconds after each attempt before trying again.

In the first Medium run the butterfly recovered after a successful rescue and the pistol put it to sleep before it could retaliate. It now starts its amber warning immediately after a successful rescue if it has a clear shot and no pinch in flight. Keeping the same route, peak drowsiness rose from 24% to 28% on Medium and from 24% to 40% on Hard. Interrupting the rescue still gives the full opening.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, Compatibility. The [input driver](../tests/pinnevoegel_run.gd) sends keyboard and mouse events. Times are simulated. The driver knows the map, follows moving heads and can fire as soon as the weapon is ready. Water includes reserves.

| Route | Time | Distance | Pistol shots | Attacks | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy | 36.9 s | 134.4 m | 14 | 4 | 12% | 11 |
| Medium | 38.4 s | 134.4 m | 19 | 4 | 28% | 8 |
| Hard | 39.0 s | 134.4 m | 21 | 6 | 40% | 7 |
| Medium, key only | 14.9 s | 83.8 m | 0 | 14 | 0% | 18 |

Each full route allowed one rescue, interrupted the next, refilled at the east barrel and finished with **5/5 guards, 1/1 secret and 2/2 pearls**. The sprint reached the exit with zero in all three categories. Its straight approach let the runner avoid every attack. Quilt Gardens should give the player reasons to change direction, seek cover or trade a longer path for supplies.

The [51 staged checks](../tests/pinnevoegel.gd) exercise all three fan timings, partial drying, pause, recovery, an interrupt in the last physics tick, head and moving wing hits, both alarm directions, occlusion, range, an unpaired guard, sleep and scoring, landing, a fresh trial and dodging a fixed shot. The Bell Yard Medium pistol route also passed after the shared wetness change.

A rendered pass revealed lotus petals concealing the western pearl. The complete planting row now sits behind the alcove. Applying the night environment to the player camera cleared two texture cleanup errors on exit under Linux software rendering. The silent video combines scripted gameplay with separate camera angles and slowed wingbeats.

Run from the repository root. Replace `medium` with `easy` or `hard` for the other full routes.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/pinnevoegel.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/pinnevoegel_run.gd -- medium
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/pinnevoegel_run.gd -- medium key
```

## ZA-SP28.1 · Moon Court lighting

The crescent is the main landmark. A [golden halo](../project/levels/moon_halo.gdshader) follows both arcs, using the same tip angle as the sculpted moon. The [court](../project/levels/moon_court.gd) places smaller gold halos on the star jewels and windows, with a soft rose light in each lotus. These share [one material](../project/levels/dream_glow.gdshader) and one MultiMesh. Both effects respect depth, so a guard or wall in front of a light stays in silhouette. Exposure, the clear night sky, enemy signals and the HUD are unchanged.

In the Kingdom of Dreams, reserve the strongest glow for landmarks. Keep the smaller pools of colour near glass and flowers so players can pick out the wing signals in a fight.

Compared 16 matching views with and without the halos on Linux using Godot 4.8 Compatibility and Mesa llvmpipe. These include the crescent head-on and at an angle, the alcove, the gate, windows at close range and both butterfly signals. The effect added one draw call for the small halos and one when the moon was in view. The Medium pistol run produced the same event log and results as ZA-SP28.

## Manual Mac mini M1 checks pending

Check whether the first rescue makes sense without instructions, whether the stretch from Korrel to butterfly is comfortable with a mouse, and whether the two wing signals remain distinct at a distance against the moon. Check the brightness on the Mac display and measure frame times near the crescent during flight, water impacts and simultaneous throws. Automated runs do not establish human difficulty.

## Next round

**ZA-SP29 · Quilt Gardens, 4-1.** Build the first full-size Kingdom of Dreams level around stitched paths, a loose-seam secret and two approaches to the key. Introduce the butterfly pair before adding crossfire. Test a fresh pistol from the fourth hall, the return route and the handoff to 4-2 with gear and locked difficulty intact.
