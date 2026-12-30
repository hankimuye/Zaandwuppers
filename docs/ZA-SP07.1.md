# ZA-SP07.1 · Combat movement

**30 December 2026 · Sand Kingdom 1-1 to 1-3**

## What to watch

**Korrel.** Open [Sun Gate](../project/sun_gate_trial.tscn) with F6 and walk into range of the first guard. It keeps moving while it gathers sand, plants its feet for the deep crouch and jumps towards the farther patrol post. A jump can cover up to 2.3 m horizontally. Once airborne it can stop short of cover but cannot reverse direction. The throw still leaves the hand on the rise. Try aiming near the landing spot.

**Zaandkieper.** In [Kiln Steps](../project/kiln_steps_trial.tscn) all seven heavy guards patrol slowly at 0.68 m/s and move at 1.48 m/s when they see the player in range. They hold their ground for the 1.2 s wind-up and the first 0.4 s after release. A change of direction can still beat the lob.

Both guards stay between assigned posts. They cannot chase a player across the map. The Drulepuul retains its flank and rush. Attack timing, damage, soaking thresholds and supplies are unchanged. The small Kiln Yard trial keeps its heavy guard at a fixed distance for comparisons.

## Automated Linux checks

Godot 4.8 stable `6b1d9928d`, Jolt, 60 physics ticks per second. The [13 movement checks](../tests/guard_movement.gd) passed. Against a stationary player, the Sun Gate guard used its full 2.65 m lane and released both throws 0.88 m above its starting height. The Kiln Steps entrance guard threw from positions 3.53 m apart. Each guard landed two hits in eight seconds. The checks also cover pausing, sleep, a ledge and a low obstacle.

The [attack comparison](../tests/attack_variation.gd) passed 13 checks. Its seven-metre setup now moves the Korrel's posts with the guard and fixes both endpoints at the comparison position. The separate movement test exercises the real lanes. The 17 Sun Gate patrol checks, nine hit reactions, three throw timing cases and Kiln Yard pistol run passed.

### Continuous runs with the basic pistol

These runs used the existing keyboard and mouse scripts from spawn to the scorecard. Direct routes leave optional encounters intact.

| Level | Route | Time | Shots | Peak drowsiness | Water left |
| --- | --- | ---: | ---: | ---: | ---: |
| Sun Gate | West · Medium | 60.9 s | 19 | 24% | 8 |
| Bucket Bazaar | East · Medium | 80.0 s | 22 | 36% | 7 |
| Kiln Steps | West · Medium | 71.3 s | 31 | 44% | 7 |
| Kiln Steps | East · Hard | 69.8 s | 37 | 34% | 7 |
| Kiln Steps | Full · Medium | 222.3 s | 79 | 42% | 6 |

The full route cleared all 30 guards, the secret and both pearls over 839.2 m. The [previous full run](ZA-SP07.md) also used 79 shots and peaked at 30% drowsiness. The east Hard run went the other way, from 64% to 34%. Timing and approach matter. These runs establish that the routes still work with the pistol. Human difficulty remains open.

From the repository root, run the focused movement check and the full circuit with these commands.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/guard_movement.gd
godot --headless --path project --fixed-fps 20 --script ../tests/kiln_steps_run.gd -- full medium
```

The silent comparison shows two staged eight-second fights with the same stationary player positions and a narrower camera view in both builds. Linux software OpenGL used Compatibility, reduced shadows and no multisampling for capture.

**Manual Mac mini M1 verification pending.** Check the footwork at ordinary camera settings, how easy the two warnings are to distinguish, aiming with the pistol and frame pacing around the upper galleries.
