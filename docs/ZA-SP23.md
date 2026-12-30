# ZA-SP23 · Shell Breakwater

**31 December 2026 · Sunken World 3-2 · Playable prototype**

Finish Reed Locks and press **Enter** to bring your gear into Shell Breakwater. For a fresh Medium run, open [shell_breakwater_trial.tscn](../project/shell_breakwater_trial.tscn) in Godot 4.8 and press **F6**. The first shield bearer patrols in front of the red arch. A blocked jet can call its partner. Step across the charge once when the shell flashes, then aim between the eyes.

## Across the harbour

The giant scallop marks the other end of the breakwater. The two leaves of the raised bridge keep the short crossing closed. The gate behind the start is the way home.

- **Sea wall.** Take the red stairs twice. The second shell bearer guards the top. Pass the towers on alternate sides, then descend towards the scallop. On the way down, leave space for the rolling Beddezeiker to pass.
- **Lower passage.** Follow the turquoise paving beneath the first crossing. Check the wall for a climber. Beyond the two staggered piers, the shield bearer can charge across the entrance while the Korrel throws from behind it. The corners also let you break sight and come around the shield.
- **Changing routes.** From the western landing, a side walk leads down into the middle of the lower passage. Opposite the eastern towers a second connection descends in two flights. Both work in either direction.
- **Treasure.** Look behind the Mogge patrol near the northwestern beacon for one pearl. For the second, walk under the northern parapet and into the hollow shell. That is also the secret. The large moving pearl at the key is a landmark and does not count towards treasure.
- **Return.** Take the key below the giant scallop. Its pearl rises while the bridge lowers. Watch the far bank for a lob before stopping to refill. Cross to the red arch and turn back towards the exit. Taking the key is the only requirement.

The 52.5-second silent preview shows highlights from the sea wall run on Medium. A second camera shows both leaves lowering as the key is collected. The game itself stays in first person. The Linux software capture used a temporary 960 × 540 copy at 20 fps with reduced shadows and antialiasing. Physics stayed at 60 Hz.

## Map and patrols

The [level](../project/levels/shell_breakwater.gd) has **11,986.94 m²** of connected walking surface with the bridge raised and crates intact. The survey checks player clearance at 0.25 m spacing and counts accessible stacked surfaces separately. Seven flights connect the 0, 6 and 12 m floors. Open water is scenery. The [scallop](../project/levels/breakwater_clam.gd) uses the same rib and base profiles at lower resolution for collision. Its pearl rises 6.12 m in 1.65 seconds. The [bridge](../project/levels/breakwater_bridge.gd) crosses 20 m in two leaves. Winches and counterweights move with the leaves. Both banks remain closed for the 2.4-second lowering movement.

The [roster](../project/campaign/shell_breakwater_guards.tscn) has **65 guards** across eight species. There are 23 veteran Korrels, 11 Zaandkiepers, nine Drulepuuls, eight Zaandwuppers, six Beddezeikers, four Inkeldekinkeldekorias, two Mogges and two Druul apien. Each of the four shell bearers and two Mogges has its own Korrel partner. Alarm responses use local sight and impacts. At both ends of the lower passage, either member of a Korrel pair can take one of two flanking positions when the other is hit. Cover and the player's position affect the choice.

The [encounter](../project/campaign/shell_breakwater_encounter.tscn) supplies all five weapon upgrades. The pressure blaster is beside the start. The double barrel and bomb launcher sit near the two approaches. Look off the upper walk for the rotary and near the hollow shell for the water-rocket launcher. There are 33 renewable barrels including the starting station, four finite vats of 12 units each, 22 loose waterpacks and six more in the 14 supply crates. Dip the muzzle in a barrel and press **E** when the refill cue appears.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, Compatibility project. The [route driver](../tests/shell_breakwater_routes.gd) sends keyboard and mouse events to a fresh session. It knows the route and follows heads. It never picks up a different weapon. Times are simulated. Attacks count starts of visible attacks. Peak drowsiness excludes hits stopped by shields. Water includes reserves.

| Route | Mode | Time | Distance | Pistol shots | Attacks | Peak drowsiness | Water left |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Sea wall | Easy | 155.4 s | 434.1 m | 98 | 24 | 24% | 12 |
| Sea wall | Medium | 160.6 s | 434.8 m | 113 | 30 | 42% | 11 |
| Sea wall | Hard | 174.6 s | 449.4 m | 126 | 40 | 70% | 12 |
| Lower passage | Easy | 142.6 s | 391.1 m | 79 | 29 | 54% | 13 |
| Lower passage | Medium | 150.3 s | 393.1 m | 97 | 36 | 90% | 12 |
| Lower passage | Hard | 169.9 s | 440.9 m | 107 | 54 | 84% | 11 |
| Full sweep | Medium | 405.2 s | 1,289.3 m | 210 | 60 | 52% | 11 |

The sea wall runs cleared 33 guards and the lower runs cleared 28. The sweep doubled back to the intermediate landings, searched the gallery and finished with **65/65 guards, 1/1 secret and 2/2 pearls**. The sea wall needed 12 refills on Medium, the lower route nine. Both left water for another fight. On Hard the opening pair took all 12 starting shots before the first refill. Check the starting station before advancing with low carried water.

### What changed during play

The original straight lower passage let the Medium runner reach the exit in 57.5 seconds without firing. Moving free shields off the running line and giving throwers longer sightlines still allowed a run with 42 attacks and zero drowsiness. The final staggered piers force two changes of direction in view of the next patrol. Running through without firing then led to sleep before the key on both Medium and Hard. This tests one line through the level. It does not rule out a better sprint.

The repeatable `rush` check stops after the piers at the turn into the centre. Both runners reached **50% drowsiness** there, with 16 attacks in 23.6 seconds on Medium and 18 in 23.0 seconds on Hard. On the lower Hard route, one combat run ended at the return barrel. Collecting the drink on the landing and refilling beside the scallop before entering the thrower's lane made the difference. The direct Medium run stayed in the lane longer and came closer to sleep.

The first Easy wall run peaked at 98%. The automated player stepped back into a charge when the longer Easy warning was still visible at the end of its first sidestep. Waiting for the flash to end before starting another dodge brought the peak down to 24%. Enemy timing and damage stayed unchanged.

### Layout and campaign

The [166 layout checks](../tests/shell_breakwater_floor.gd) cover all flights, overlapping paths, climbing surfaces, pickups, crate access, refills, both alarm directions for six mixed patrols, all eight flanking positions, locked shores, pause, connected bridge collision, both pearls, the secret and a key-only finish. The flanking checks stage hits from opposite approaches and verify where the helper actually moves.

The [174 progression checks](../tests/island_progress.gd) include Hard entry from Reed Locks, disk resume, retry and replay isolation. The blaster and double barrel carried over to the temporary 3-3 encounter with the existing six-unit water floor and 50% drowsiness cap. The fourth hall stayed locked. These checks place the player at progression boundaries. The island checkpoint revision and original gateway trial saves are unchanged.

### Repeat a focused check

After importing in Godot 4.8, run from the repository root.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/shell_breakwater_floor.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 10 --script ../tests/shell_breakwater_routes.gd -- low hard
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/island_progress.gd
```

Choose `high` or `low` with `easy`, `medium` or `hard`. Use `full medium` for the sweep and `rush medium` or `rush hard` for the no-fire comparison.

## Outstanding manual Mac mini M1 checks

Check whether a first-time player sees the two connections, reads the shell warning while watching its partner, finds the hollow shell and sees the bridge come down from the key. Compare the lower approach with the wall when bringing gear from Reed Locks. Measure frame times from the parapet and across the bridge. Human difficulty and reference hardware performance remain unverified.

## Proposed next round

**ZA-SP24 · Ouwe logger.** Build a short standalone Bell Foundry fight. Test a slow approach, a committed slam and an opening during recovery. Add one supporting Korrel and check the warning and escape space with the pistol on all three difficulties before building 3-3.
