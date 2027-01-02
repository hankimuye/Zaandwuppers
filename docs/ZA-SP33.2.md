# ZA-SP33.2 · Sculpted sand creatures

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

The Ouwe logger's brow flows into its muzzle. The Drulepuul's bucket looks worn at the rim and around its rivets. These two details guided this pass. The face should hold together in shadow and each material should show how it wears.

## What changed

- **Korrel.** The brow, cheek and hooked beak form a single head around recessed eyes. Overlapping shell plates frame the crown. A twisted sling passes through a shell clasp. The feet have rounded heels and dark claw tips.
- **Zaandwupper.** A wider brow runs back into the plates at the temples. The red scarf folds under the chin and gathers around a brass compass clasp. Its trim shares the cloth mesh.
- **Shared surfaces.** Fine sand, eroded layers and flecks of quartz soften with distance. Shells catch light along curved growth lines. Rope shows fibres and fittings have patches of patina. Wet sand still darkens on impact.
- **Eyes.** Eleven species have amber irises with a narrow pupil and a small reflection. These fade into a single readable glow at range. Antennae and warning lights retain their separate amber finish. The Mogge and Inkeldekinkeldekoria keep their own eye designs. The Ouwe logger and Klaas Vaak retain their dedicated shaders.

The [profile builder](../project/campaign/sand_sculpt.gd) smooths normals and adds intermediate rings selectively when building the cached meshes. The Skallebieter uses extra rings around its head and jaws while its nineteen body segments and legs keep their original counts. Klaas Vaak's dense costume also keeps its authored sections. The [surface shader](../project/campaign/sand_surface.gdshader) filters fine details as their projected size shrinks.

The changes are confined to presentation. Hitboxes, movement, attack timing, damage, difficulty, saves and network behaviour are unchanged.

## Linux verification

Godot 4.8 stable 6b1d9928d passed 185 focused checks. The [creature mesh test](../tests/creature_meshes.gd) covers all fifteen live views, including cached geometry, separate materials, finite poses, wet hits and sleep isolation. It passed 75 checks. [Guard footing](../tests/guard_footing.gd) passed 10, [Drulepuul](../tests/drulepuul.gd) 26, [Zaandwupper](../tests/zaandwupper.gd) 21 and [Ouwe logger](../tests/logger.gd) 53.

| Visible triangles in the idle pose | ZA-SP33.1 | ZA-SP33.2 |
| --- | ---: | ---: |
| Korrel | 12,232 | 16,768 |
| Zaandwupper | 8,424 | 15,784 |
| Drulepuul | 21,084 | 22,476 |
| Skallebieter | 41,284 | 43,788 |
| One of each of the fifteen species | 255,156 | 293,812 |

This fixed sample gained 15.1% in triangles and retained 380 visible mesh instances. Actual cost depends on the encounter. Comparison renders used the same camera and lighting for both versions under Mesa llvmpipe. A staged group in Sandglass also showed the new materials in shadow from two directions and after a water hit. The group is only for visual inspection.

## Still to check on Mac mini M1

1. Circle a Korrel at [Sun Gate](../project/sun_gate_trial.tscn) and sidestep a jumping Zaandwupper on [Pennant Walk](../project/pennant_trial.tscn). Check the eyes, crest and scarf during motion, especially as the creature changes direction.
2. Compare dry and soaked creatures across the shade boundary in [Sandglass](../project/sandglass_trial.tscn). Check distant glints for shimmer and frame times during a crowded fight.

The next campaign playthrough remains [ZA-SP34](ZA-SP33.md#manual-checks-and-next-round).
