# ZA-SP18 · Lantern Vault

**30 December 2026 · Underground Labyrinth 2-4 · Playable prototype**

Finish Whispering Forks and press **Enter** to carry on with your bridge difficulty and equipment. For a fresh Medium run, open [lantern_vault_trial.tscn](../project/lantern_vault_trial.tscn) in Godot 4.8 and press **F6**. The [Lamp Gallery](ZA-SP17.md) remains available for practice.

## Finding the key

The first Kraolesketer circles a hanging lamp in a clear lane. Its wings spread and four spots brighten before it dives. Let it commit, walk sideways and turn to catch it braking low. The pressure blaster is on the left, the double barrel and water-rocket launcher on the right. A renewable barrel stands behind you on the left.

Two [enamel lamps](../project/levels/vault_lamps.gd) mark the choice at the end of the lane. Their shapes repeat at the climbs and in the key room. Each entrance has two Korrels that alert one another.

- **Amber star.** Take the stairs on the left. Watch the wall above the first landing. The next flight climbs to 12 m, where a Korrel covers the second moth. Dodge the rolling Beddezeiker before descending to the key room.
- **Turquoise crescent.** Turn right into the lower court. A Korrel on a balcony can throw into the moth's dive lane. At the far end an Oorwurm guards the foot of the stair. Climb to the 6 m gallery and leave room to sidestep the Beddezeiker under the last crescent.
- **Below the lamps.** Turn left just before the crescent stair to explore the cellar. A pearl lies below the east gallery. Cross under the key room and compare the three lamps in the west recess. The dark one marks the passage to the secret and the other pearl. The lower cuts also connect to the start of the star route.
- **Return.** Take the key between the lamps. Shutters on the [great lantern](../project/levels/vault_beacon.gd) open over 1.75 seconds and the brass rings turn. The crossing beneath it leads past the last moth to three short drops and the exit gate. Only the key is required.

## Layout and encounter

The [level](../project/levels/lantern_vault.gd) has **9,375.94 m²** of connected walking surface. The survey samples the standing player capsule at 0.25 m intervals with the gate locked, crates intact and mobile guards excluded. It counts overlapping floors separately. Four flights link the lower court, key gallery and high walk. The open shafts bring daylight down to the upper routes. The gallery floor covers the cellar.

The [roster](../project/campaign/lantern_vault_guards.tscn) has **64 guards** across eight species. There are 21 Korrels, 11 Zaandkiepers, nine Drulepuuls, six Zaandwuppers, five Druul apien, four Beddezeikers, four Oorwurms and four Kraolesketers. Each direct route passes three moths. The first can be fought alone. Later dives overlap with ranged attacks.

The [solo encounter](../project/campaign/lantern_vault_encounter.tscn) supplies 21 renewable barrels including the starting station, six finite vats with 12 units each, 21 loose waterpacks and six more in 13 breakable crates. Weapon pickups, guards, secrets and scores stay separate from the map. The [arches and piers](../project/levels/vault_trim.gd) are shared with Lamp Gallery. The lantern uses the exit gate's existing clock. Its moving parts have no collision or damage logic.

## Automated Linux verification

Godot 4.8 stable, Compatibility renderer and Jolt. The [route driver](../tests/lantern_vault_routes.gd) sends keyboard, mouse and trigger input. It knows the map, tracks moving targets and aims for head hits. All attempts start with just the pistol and use ordinary pickups and refills. A temporary single-worker test copy limited contention during capture. The project settings are unchanged.

| Difficulty | Route | Time | Travel | Pistol shots | Attacks | Peak drowsiness | Water left |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy | Star | 120.2 s | 313.0 m | 55 | 21 | 30% | 10 |
| Easy | Crescent | 121.5 s | 310.0 m | 56 | 22 | 12% | 10 |
| Medium | Star | 131.2 s | 314.8 m | 74 | 25 | 30% | 10 |
| Medium | Crescent | 129.5 s | 309.0 m | 77 | 29 | 30% | 10 |
| Medium | Full sweep | 360.1 s | 1,012.5 m | 181 | 70 | 60% | 9 |
| Hard | Star | 135.5 s | 314.8 m | 80 | 32 | 30% | 9 |
| Hard | Crescent | 133.7 s | 307.2 m | 86 | 40 | 54% | 9 |

Times measure simulated play. Attacks count starts of visible enemy attacks, including dives, rolls and burrows. Shells can absorb hits before drowsiness increases. Water includes the reserve.

The six direct runs each put 27 guards to sleep. The Medium sweep cleared the star walk, doubled back to the fork and entered the cellar from the crescent side. It returned via the east gallery and finished with **64 of 64 guards, both pearls and the secret**. The lowest logged water supply after a fight was three units on the first star landing. A renewable refill stands by the next climb.

On Hard, the Beddezeiker beneath the crescent forced two sidesteps. On the approach to the key, drowsiness reached 54%. The entire star run peaked at 30%. The difference gives the player a reason to try the other route. Keep this placement until the first human playtest.

The [122 layout and encounter checks](../tests/lantern_vault_floor.gd) cover both shared alarms, the four stairs, three overlapping floors, walking space under the moth orbits, the five climber lanes, pickups, barrels and the dark-lamp passage. Both pearls and the secret registered. The exit blocked a keyless attempt and accepted the key with all three optional scores at zero. Pausing froze the beacon while the shutters were opening and resuming let it finish.

The [129 campaign checks](../tests/island_progress.gd) include Hard entry from 2-3, the 0.72 s hover and 18.5 m/s dive, retry with the original rotary gun selected, replay isolation and a disk resume. Taking the water-rocket launcher and finishing 2-4 carried the selected launcher, three earlier upgrades, eight water units and 36% drowsiness into the temporary 2-5 encounter. The third hall stayed locked. Bridge slots, the save format and standalone gateway saves are unchanged.

The gameplay clip shows sections of a Medium crescent run with a short look up at the beacon. The still uses a separate camera in the same Godot scene with the shutters open.

### Repeat a focused check

From the repository root, after importing the project in Godot 4.8, use the relevant command.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/lantern_vault_floor.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/lantern_vault_routes.gd -- moon medium
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/island_progress.gd
```

Replace `moon` with `star` for the upper route or `full` for the Medium sweep. Use `easy`, `medium` or `hard` for a direct run.

## Outstanding manual Mac mini M1 checks

Can a new player spot the wing warning, distinguish the two climbs and read the opening lantern from the key? Check side steps on the narrow bridge, water with less precise aim and whether the cellar rewards the extra time. Measure frame times during the mixed encounters and around the moving lantern. The Linux runs establish feasibility. Human pacing, enjoyment and Mac performance are still open.

## Next round

ZA-SP19 · Ommelebommele Stien, Underground Labyrinth 2-5. Follow the underground approach to the stone, combine wall climbers and diving moths around its base, hide the cradle niche and verify the return to the courtyard with the Sunken World unlocked.
