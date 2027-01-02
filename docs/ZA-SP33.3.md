# ZA-SP33.3 · Creature anatomy in motion

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

The Ouwe logger and Drulepuul keep their existing designs. This round gives eight other creatures more individual silhouettes and checks how the limbs join as each creature moves.

## What to look for

- **Korrel.** Broad forearms end in cupped palms with opposing thumbs. Short haunches, separate shins and splayed toes give the guard a low stance. The elbow stays attached even if a water hit puts the guard to sleep mid-throw.
- **Zaandwupper.** Follow the thigh, calf and heel tendon from the crouch through the landing. The elbow folds at takeoff so the forearm keeps its length.
- **Druul apien.** Watch the long fingers spread and the tail curl. One continuous surface replaces the rigid links. Each climber drives its own skeleton while sharing the mesh and skin.
- **Zaandkieper and Zaandskipper.** The keeper shifts its weight over plated knees. The skipper's tapered arms lead into curled claws beyond the cuffs.
- **Beddezeiker, Oorwurm and Skallebieter.** The roller folds its legs under the shell without flipping the shins each stride. The earwig has a narrower waist and overlapping tail plates. The boss sets its hooked feet close to the floor along the nineteen body segments.

The [joint helpers](../project/campaign/sand_guard_view.gd) use the bend direction and existing hand and foot targets to place the joints. The [mesh builder](../project/campaign/sand_sculpt.gd) also supports bone weights for the climber. Gameplay movement, projectile origins, attack timing, hitboxes, damage, difficulty, saves and networking are unchanged.

## Linux verification

Godot 4.8 stable 6b1d9928d passed 277 focused checks across ten suites. [Creature joints](../tests/creature_joints.gd) contributed 9, creature meshes 75, guard footing 10, Zaandwupper 21, Zaandkieper 16, Zaandskipper 18, Druul apien 22, Beddezeiker 36, Oorwurm 41 and Skallebieter 29.

Two combat tests also failed on the previous revision. The Zaandskipper test now reselects the pistol after passing the rifle pickup. The Skallebieter test checks the cost of one pistol shot against the water available immediately before firing. Both pass with the existing weapon settings.

| Idle sample with one of each of the fifteen species | ZA-SP33.2 | ZA-SP33.3 |
| --- | ---: | ---: |
| Visible triangles | 293,812 | 308,632 |
| Visible mesh instances | 380 | 370 |

The sample gained 5.0% in triangles. The counts measure geometry only. The side-by-side video uses matched animation inputs with Godot Compatibility on Mesa llvmpipe. The Sandglass image stages two creatures in the level for inspection.

## Still to check on Mac mini M1

Watch a Korrel throw in Sun Gate, sidestep a Zaandwupper on Pennant Walk and check the tail silhouette during a wall climb. Compare frame times in a crowded fight. The campaign playthrough remains [ZA-SP34](ZA-SP33.md#manual-checks-and-next-round).
