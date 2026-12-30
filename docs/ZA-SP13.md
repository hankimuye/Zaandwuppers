# ZA-SP13 · Beddezeiker

**30 December 2026 · Standalone encounter for Underground Labyrinth 2-2**

> [ZA-SP14](ZA-SP14.md#the-second-charge) has since shortened recovery and added the second charge to the practice run. The figures below describe the original trial.

Open [beddezeiker_trial.tscn](../project/beddezeiker_trial.tscn) and press **F6**. The Drum House starts on Medium with twelve units of water, one pistol and one armoured woodlouse. The island campaign still has six full-size realm prototypes. The checkpoint after Chalk Shaft still leads to the temporary 2-2 encounter.

## Playing the encounter

Watch the legs. The Beddezeiker moves sideways as it closes in. When the legs fold and the nine plates curl into a ball, the direction is fixed. Walk across its path. Turning after it passes gives a clear shot at the pale ribbed belly between the kicking legs. If the roll hits you, it gets back on its feet without exposing that target.

The key is below the sorting drums. Take the west pearl near the crate and look behind the east hopper for the second pearl and the secret. A refill barrel stands to the left of the entrance. The key alone opens the return gate. No perfect score or special jump is needed.

## Trial tuning

| Behaviour | Setting |
| --- | --- |
| Patrol and approach | Patrol at 1.5 m/s. Circle at 2.4 m/s within sight. Begin the tuck within 10.5 m after at least 0.62 s of tracking. |
| Warning | Hold the line for 0.95 s. The shell closes during the tuck. |
| Roll | Start at 5 m/s, accelerate at 25 m/s² up to 15 m/s and travel 2.45 m past the marked position if unobstructed. |
| Contact | One shield charge or 32 percentage points of drowsiness. The grit is harmless. |
| Miss | Tip over in 0.38 s. Remain on the back for about 2.44 s on Easy, 2.10 s on Medium and 1.79 s on Hard. |
| Recovery | Right the shell over 0.40 s and unfold over 0.46 s. Approach from the other side. |
| Soak threshold | 6 on Easy, 8 on Medium, 10 on Hard. A pistol body hit adds one point. A head or exposed belly hit adds two. |

A jet or splash against the closed shell makes the plates shiver without adding soak. A paid shot always spends water. The rolling body stops the jet even while protected. The head and belly cannot both grant the weak-point bonus on a single stream. A fully soaked Beddezeiker stops fighting, closes its eyes and settles in a puddle.

## Placement for Rattleworks

Use a flat lane with clear space to either side and room behind the player. Keep the first charge visible from the approach and leave space to turn and aim within the pistol's ten-metre reach. Place later rolls on level landings between ramps. The [roll](../project/campaign/beddezeiker_roll.gd) checks support near the leading edge and stops before a stair or drop. Walls, intact crates, the ore hopper and other bodies interrupt the charge. The creature has no slope traversal or route planning around obstructions.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, 60 physics ticks per second. Compatibility visuals were checked using software OpenGL.

The [continuous runs](../tests/beddezeiker_run.gd) use only keyboard and mouse events after selecting a starting difficulty. Each run walked forward, hit the face, fired a second jet into the closed shell, stepped left at walking speed, turned and fired into the belly. The player took the shield after the fight and reached the exit with the single guard asleep, both pearls and the secret.

| Difficulty | Time | Distance | Pistol shots | Water left | Peak drowsiness |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 16.4 s | 54.1 m | 4 | 8 | 0% |
| Medium | 16.7 s | 54.1 m | 5 | 7 | 0% |
| Hard | 17.1 s | 54.1 m | 6 | 6 | 0% |

- [31 focused checks](../tests/beddezeiker.gd) cover the moving head, shell, paid pistol and rocket deflections, acceleration, pause, a single direct hit, shielding, a miss, the exposed target, a second charge, cover, edge support and sleep on all three difficulties.
- [13 guard movement checks](../tests/guard_movement.gd) and [nine hit reaction checks](../tests/hit_reaction.gd) passed after the changes to the common ground and soak checks.

Run from the repository root. Replace `medium` with `easy` or `hard` for the other two routes.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/beddezeiker.gd
godot --headless --path project --fixed-fps 20 --script ../tests/beddezeiker_run.gd -- medium
```

The silent preview shows the Medium run at normal speed followed by a close camera replay at two-thirds speed. It uses 960 × 540 with reduced shadows and multisampling off. The still uses a separate in-engine camera.

## Manual Mac mini M1 checks pending

Watch a first encounter with sound off. Check whether the player reads the tuck, understands the deflection and has time to turn for the belly. The scripted run knows the attack timing and aims at the moving targets. The zero-damage result establishes a usable counter. Human difficulty, mouse feel and frame times remain open.

**Proposed ZA-SP14.** Build Rattleworks with alternative approaches to the sorting floor, a split-drum secret and a shorter route back. Verify the transition from Chalk Shaft with carried gear and a separate pistol start.
