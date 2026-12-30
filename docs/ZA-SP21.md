# ZA-SP21 · Reed Locks

**31 December 2026 · Sunken World 3-1 · Playable prototype**

Complete Ommelebommele Stien and enter the third hall. The new world starts with a full basic pistol and the difficulty chosen on the island. For a separate Medium run, open [reed_locks_trial.tscn](../project/reed_locks_trial.tscn) in Godot 4.8 and press **F6**.

## Two banks, one key

The fish on the closed sluice faces you across the quay. Let the first Mogge commit to its dive, then step sideways. The pressure blaster is on the left and the double barrel is on the right. At the two tollhouses the paving splits.

- **Red bank.** Climb twice to get above the western basin. Leave space to turn when the Mogge passes. Its Korrel partner can release a pinch after you dodge. Beyond the next gantry, let the Beddezeiker roll past before firing. Descend toward the wheel and watch the Zaandwupper on the landing.
- **Turquoise bank.** Stay to the right of the first stairs. The path bends around the reeds, with a climber above the first corner and a second mixed patrol near the windmill. Turn inland past the chain house and take the far stairs to the wheel.
- **Changing sides.** The middle bridge crosses the dry chamber above the return path. Use it to change banks or double back for supplies. The western wharf holds the water-bomb launcher. The rotary gun is on the eastern wharf.
- **Treasure.** On the west side go under the high walk and follow the narrow pier to the winch hut for the secret and one pearl. For the other, turn into the blind inlet behind the eastern chain house.
- **Home.** Take the gold key beneath the large wheel. Walk down the centre stairs, pass under the bridge and dodge between the capstans. A final Mogge and Korrel defend the approach to the raised fish gate. The exit is behind the starting point. Only the key is required.

## Layout and encounter

The [level](../project/levels/reed_locks.gd) has **10,461.81 m²** of connected floor with the sluice closed and crates intact. The survey uses player clearance at 0.25 m spacing, ignores moving guards and counts overlapping walkable surfaces separately. Seven flights connect the quay, the 6 m bridge and the 12 m walk. The surrounding water is scenery. Refill at a barrel by dipping the weapon and pressing **E** when the cue appears.

The [sluice](../project/levels/sluice.gd) rises 10 m in 1.6 seconds. Its two winches turn as the counterweights drop. The existing exit clock drives the whole assembly, including collision and pause. The overhead door still stops shots when the path is clear. Reed Quay and Reed Locks share [nautical fittings](../project/levels/lock_fittings.gd). The [marsh](../project/levels/lock_marsh.gd) groups the reeds and mill details into batches.

The [roster](../project/campaign/reed_locks_guards.tscn) contains **64 guards** across seven species. There are 24 Korrels including 13 veterans, 12 Drulepuuls, 11 Zaandkiepers, eight Mogges, four Zaandwuppers, three Beddezeikers and two Druul apien. Six Mogges have a Korrel partner. Hitting either calls the other subject to local sight. Separate guard pairs defend each side of the initial fork. The first Mogge fights alone.

The [encounter](../project/campaign/reed_locks_encounter.tscn) keeps its objectives and pickups separate from the map. There are 28 renewable barrels including the starting station, ten finite vats of 12 units each, 23 loose waterpacks and eight more in crates. Twelve of the 14 breakable crates hold supplies.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt physics and the Compatibility renderer. The [route driver](../tests/reed_locks_routes.gd) starts fresh, uses keyboard and mouse events and finishes each run under fire with only the basic pistol. It knows the level and tracks heads. Time is simulated, attacks count the starts of visible attacks and water includes reserve. The drowsiness meter excludes hits absorbed by shells.

| Route | Mode | Time | Distance | Pistol shots | Attacks | Peak drowsiness | Water left |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| West | Easy | 123.2 s | 392.1 m | 58 | 14 | 44% | 15 |
| West | Medium | 138.0 s | 392.2 m | 85 | 25 | 44% | 16 |
| West | Hard | 145.7 s | 393.3 m | 90 | 29 | 96% | 17 |
| East | Easy | 137.7 s | 391.5 m | 68 | 21 | 12% | 14 |
| East | Medium | 148.7 s | 391.5 m | 92 | 28 | 28% | 15 |
| East | Hard | 150.9 s | 392.6 m | 97 | 33 | 52% | 17 |
| Full sweep | Medium | 395.2 s | 1,222.2 m | 184 | 60 | 53% | 16 |

The western route soaked 27 guards and the eastern route 30. The eastern fights took more shots but left longer recovery gaps. The western Hard run went from 24% to 80% drowsiness fighting the leaper and reached 96% against the pair by the key. Stopping a metre earlier to shoot the leaper changed the timing and the player fell asleep at the next fight. The successful run kept moving another step. No enemy was weakened for the check. Both Hard runs used ten refills. Water was plentiful with accurate aim.

The full sweep took the maintenance pier, climbed the high walk, doubled back along the upper bridge and cleared the eastern wharf before approaching the key through the reeds. It finished with **64/64 guards, 1/1 secret and 2/2 pearls**. The first short routes bypassed over half the roster. A manual run should establish how much of the optional space a new player explores and whether sprinting past the patrols is too effective.

The [172 layout checks](../tests/reed_locks_floor.gd) cover the stairs, stacked decks, both alarm directions for each mixed patrol, two fork alarms, climbing lanes, pickup access, the locked sluice, overhead collision, pause and the key-only exit. A sight line blocked by a post and supplies inside a building were corrected. A separate Medium run of [Reed Quay](ZA-SP20.md) retained its full score after extracting the shared fittings.

The [157 campaign checks](../tests/island_progress.gd) include entry and disk resume on Hard, a fresh pistol on retry, isolation of replays and gear transfer into the temporary 3-2 encounter. The blaster carried over with the existing six-unit water floor and 50% drowsiness cap. The fourth hall stayed locked. These checks place the player at progression boundaries. The bridge save revision and original gateway trial files are unchanged.

The 45.5-second silent preview combines excerpts from the western Medium run with separate in-engine views of the basin, reed beds and sluice. Linux software capture used a temporary 960 × 540 copy at 20 fps, reduced shadows and antialiasing, and the same 60 Hz simulation.

### Repeat a focused check

After importing in Godot 4.8, run from the repository root.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/reed_locks_floor.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/reed_locks_routes.gd -- west hard
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/island_progress.gd
```

Choose `west` or `east` with `easy`, `medium` or `hard`. Use `full medium` for the sweep.

## Outstanding manual Mac mini M1 checks

Check first-time navigation at the east stair, the visibility of the second attacker after a dodge, recovery space near the key, discovery of the winch hut and the view back to the open sluice. Measure frame times from the high walk and at the reed bends. Human difficulty and reference hardware performance remain unverified.

## Proposed next round

**ZA-SP22 · Inkeldekinkeldekoria.** Test the shell bearer on a short stretch of breakwater before building 3-2. Give the player room to draw a turn and reach an exposed side with the basic pistol. Check that the shell visibly deflects frontal hits, then add a single supporting guard and repeat on all three difficulties.
