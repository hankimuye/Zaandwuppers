# ZA-SP26 · Funnel Court

**31 December 2026 · Sunken World 3-4 · Playable prototype**

Press **Enter** after Bell Foundry to keep your gear. For a fresh Medium run, open [funnel_court_trial.tscn](../project/funnel_court_trial.tscn) in Godot 4.8 and press **F6**. The first refill is four metres to the left. The pressure blaster is on the right.

## Read the storm

The first Zaandskipper guards the closed sluice. A shell lies between you and the guard. Move closer and watch the claws rise. The bright spiral at the bottom of its body and the ring on the floor give the player **1.8 seconds** to react.

- Strafe out of the ring. It stays where the guard marked the ground. Once the sand erupts you can cross it safely.
- Shoot the narrow base while it shines. A single pistol hit there interrupts the storm. A base hit also counts double throughout the fight. Eight clean base hits put a guard to sleep.

The first fight leaves space to try both responses. The other ten Zaandskippers hold their ground around the court. Their range and sight lines limit which storms can start. Later fights put the player between a marked patch of ground and a moving opponent. The original courtyard trial keeps its written warning. Here the guard and the floor carry the warning.

## Three ways to the pump

- **Red stairs.** Take the double barrel on the west side and climb six metres to the aqueduct. Before crossing the basin, look for a second flight to the lookout. The rotary gun, Double Damage and a pearl sit twelve metres above the yard. Cross the aqueduct and descend on the far bank. Two side stairs connect the upper path to the arcade and basin.
- **Turquoise spillway.** The water-bomb launcher sits by the east approach. Watch the wall above the path and the veteran Korrel backing up the Ouwe logger. Beyond the wave fight, two copper rims in the brickwork mark the ends of a drain. Follow the bend to the secret, the other pearl and a six-unit waterpack.
- **West arcade.** Pass the foot of the red stairs and keep to the outside of the court. The path runs beneath the lookout. Watch for a storm around the pillars and a rolling Beddezeiker on the far side.

Take the key under the pump. The wheel accelerates for 1.5 seconds and the sluice rises in 1.8 seconds. Follow the gold strips beneath the aqueduct and weave through the alternating openings in the rails. The exit is behind the starting point. Only the key is required. The side routes stay open for players returning for treasure.

## Scale and opposition

The connected floor measured **11,619.25 m²** on a 0.25 m grid from spawn with the sluice closed and the crates intact. The survey counts walkable layers separately. The [layout](../project/levels/funnel_court.gd), [guard placements](../project/campaign/funnel_court_guards.tscn) and [solo objectives and supplies](../project/campaign/funnel_court_encounter.tscn) are independent.

| Guard | Count |
| --- | ---: |
| Veteran Korrel | 16 |
| Drulepuul | 16 |
| Zaandskipper | 11 |
| Zaandkieper | 11 |
| Zaandwupper | 9 |
| Beddezeiker | 3 |
| Mogge | 2 |
| Druul apien | 2 |
| Ouwe logger | 1 |
| **Total** | **71** |

Two pairs of veterans share alarms near the start. Two Mogge and the Ouwe logger each have a Korrel partner. All five weapon upgrades are available. The rocket launcher sits to the west of the key. Eighteen crates hide supplies. Three of the 41 refill points hold twelve units each. The rest are renewable.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, Compatibility project. The [route driver](../tests/funnel_court_routes.gd) sends keyboard and mouse events to a fresh session. It knows the paths and aim points. Each run uses only the starting pistol. Times are simulated. Attacks count visible starts, including interrupted casts. Water includes reserves.

| Route | Mode | Time | Distance | Pistol shots | Attacks | Peak drowsiness | Water left |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Aqueduct | Easy | 148.1 s | 373.7 m | 112 | 26 | 24% | 18 |
| Aqueduct | Medium | 154.4 s | 373.7 m | 130 | 34 | 46% | 14 |
| Aqueduct | Hard | 155.3 s | 373.7 m | 133 | 38 | 68% | 14 |
| Spillway | Easy | 148.9 s | 360.1 m | 108 | 26 | 15% | 18 |
| Spillway | Medium | 158.4 s | 362.1 m | 127 | 34 | 24% | 14 |
| Spillway | Hard | 167.6 s | 366.4 m | 132 | 41 | 58% | 14 |
| Lookout | Medium | 165.2 s | 428.1 m | 132 | 35 | 46% | 14 |
| Drain | Medium | 166.1 s | 381.8 m | 129 | 35 | 70% | 14 |
| West arcade | Medium | 171.4 s | 438.3 m | 123 | 34 | 43% | 14 |
| Full sweep | Medium | 430.8 s | 1,231.6 m | 268 | 75 | 63% | 18 |

On Medium the aqueduct run cleared 33 guards, interrupted seven storms and refilled 13 times. The spillway run cleared 31, interrupted six and refilled 14 times. The lookout and drain each awarded one pearl. The drain also registered the secret. Its timing exposed the runner to more damage than either direct Hard run. The west arcade offered another way past the wave fight. A runner who knows every refill has water to spare on these paths. Human play is still needed to judge how easily a newcomer spots the barrels or reacts to the first storm.

The full sweep cleared **71/71 guards, 1/1 secret and 2/2 pearls** in one continuous run. The player explored the east bank and drain first, took the key, then returned through the sluice for the lookout and west arcade. The runner stopped 9 storms and refilled 30 times. The east detour left two units before the next barrel. Two west fights left one unit apiece. The last shot at Swirl emptied both tank and reserve. The runner reached the nearby Rope barrel and drew twelve units.

In a separate opening exercise, the player strafed clear of the first storm and interrupted the second. Eight shots put the guard to sleep with both shield charges intact and zero drowsiness. The original Zaandskipper and the new view each passed the same 18 combat checks in isolated trials, including interruption on the eruption tick.

The [186 layout checks](../tests/funnel_court_floor.gd) include five stair flights, layered walkways, supplies, partner alarms, pause, reload, rotor, sluice and a key-only finish. From reachable floor cells, the pistol can hit every guard, including the base of each of the 11 casters. A separate pickup check verifies that collecting the pearl leaves the pack available and that the pack fills an empty reserve.

The [208 progression checks](../tests/island_progress.gd) include entry from Bell Foundry on Hard, retry, disk resume, replay isolation and gear carry into the temporary 3-5 encounter. The rotary stays selected, the entrance limits apply and the fourth hall stays locked. The layout and progression checks place the player at the boundaries under test. The bridge checkpoint revision and original gateway trial saves are unchanged.

Run from the repository root in an isolated test profile.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/funnel_court_floor.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/funnel_court_routes.gd -- high medium
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/island_progress.gd
```

Choose `high` or `low` with `easy`, `medium` or `hard`. Use `lookout`, `drain`, `arcade`, `sweep` or `dodge` with `medium` for the extra routes and the opening exercise.

## Outstanding manual Mac mini M1 checks

Check whether new players aim low or leave the circle without a prompt. Watch whether they find the drain, distinguish the two upper stairways and recognise the return route from the key. Check whether a player who misses a shot in the west arcade can find the Hinge, Reef and Rope barrels under pressure. Compare the spillway and aqueduct with carried weapons. Measure frame times across the basin with the wheel turning. The silent Linux gameplay preview combines two scripted runs with a camera cutaway to the pump. It uses software rendering.

## Next round

**ZA-SP27 · Crown Reef, 3-5.** Build the reef terraces and the narrow shell-guarded passage. Hide a reward beneath the crown arch. Check a pistol finish on both paths and verify the return to the hub, the opening of the fourth hall and a fresh pistol at 4-1.
