# ZA-SP10 · Sandglass

**30 December 2026 · Sand Kingdom 1-5 · Playable prototype**

Press **Enter** after Pennant Run in the [island campaign](../project/island_run.tscn). The bridge choice and the equipment carried out of 1-4 follow the player into Sandglass. For a fresh Medium run without a save, open [sandglass_trial.tscn](../project/sandglass_trial.tscn) and press **F6**.

## Down through the hourglass

Start 18 metres above the exit. The water-rocket launcher is to the right. The first Zaandwupper patrols the way to the dark blue stairs on the left. Descend to the west landing, where two routes lead to a gold dial across the court.

- **The bridge** runs beside the falling sand at the waist of the glass. Parapets limit the room to dodge. A Zaandkieper can lob along the span while the far Korrel alerts its partner on the opposite landing. A small vat near the middle holds six units.
- **The tunnels** run six metres lower along the north wall. The red arches shelter the player from the bridge guards. Two pairs of Drulepuuls rush at different times. Look for the opening in the roof halfway along and take the stairs at the far end.
- **The descent** starts beside the key. Follow the turquoise stair edges down to the palm court and again to ground level. The gate is beneath the starting gallery. A long stair against the west wall returns a player who dropped too early to the fork.

The inner spiral curls up from the palm court and ends with a pearl beside the neck. The second pearl is inside the hidden storeroom beneath the tunnel skylight. Search the undercroft from either side. The Spring, Brass and Quartz crates conceal waterpacks.

## Level and campaign

The [outer court](../project/levels/glass_court.gd) and [interior](../project/levels/sandglass.gd) provide 12,414.44 m² of connected walking surface. The measurement follows the player capsule from spawn at 0.25 m spacing with the exit shut and crates intact. It counts overlapping storeys separately and ignores moving actors.

The [32.5 m hourglass](../project/levels/hourglass.gd) has curved cyan glass, a brass frame and a continuous stream of sand. The flow serves as a landmark. Players have unlimited time to explore. The [roster](../project/campaign/sandglass_guards.tscn) contains 23 Korrels, nine Zaandkiepers, nine Drulepuuls and seven Zaandwuppers. The [encounter](../project/campaign/sandglass_encounter.tscn) adds 14 renewable barrels and seven finite vats to the entrance barrel.

The fifth exit opens the Underground Labyrinth even with no kills, secrets or treasure. **Enter** on the scorecard returns the player to the peaceful courtyard. The next world starts with a full pistol, no shield and no drowsiness. The difficulty chosen on Urk stays fixed. The first room of the Underground Labyrinth is still a test encounter.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Compatibility, Jolt, 60 physics ticks per second. The [continuous runs](../tests/sandglass_routes.gd) use keyboard and mouse input from the starting gallery to the scorecard. They begin with the starter pistol and twelve units of water. Attacks count visible launches and warnings. Water includes reserve packs. Route times assume the player knows the layout.

| Run | Time | Travel | Shots | Attacks | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy bridge | 93.4 s | 258.7 m | 51 | 15 | 28% | 4 |
| Easy tunnels | 119.5 s | 331.0 m | 59 | 16 | 28% | 3 |
| Medium bridge | 96.8 s | 258.2 m | 58 | 18 | 28% | 3 |
| Medium tunnels | 124.5 s | 330.6 m | 70 | 24 | 28% | 3 |
| Hard bridge | 98.9 s | 258.2 m | 63 | 22 | 70% | 3 |
| Hard tunnels | 129.0 s | 330.6 m | 80 | 32 | 80% | 3 |
| Medium full circuit | 321.3 s | 1053.4 m | 124 | 44 | 78% | 12 |

The direct bridge route cleared 21 guards and the tunnels cleared 27. The tunnels added about 72 metres. On Hard, the tunnel player reached the dial with six shots, spent five on the jumper guarding it and refilled beside the key. There is a spare pack on the west side of the dial. Allow for missed shots when assessing this fight by hand.

The full circuit crossed the bridge first, doubled back through the tunnels, climbed the inner spiral and searched the lower stores before walking through the gate. It scored all 48 guards, both pearls and one secret in a single run.

**Adjustments during testing**

- Individual collision wedges left a break in the measured path to the spiral pearl. One continuous mesh now carries the visible paving and the collision surface.
- A barrel initially blocked pistol shots at the second Drulepuul. It moved against the tunnel wall. The southeast refill also moved clear of a patrol. The full circuit and final floor checks include this change. The direct routes do not enter that lane.
- A first Medium run reached 98% drowsiness fighting the last jumper and lost the next exchange. A coral shell now sits near the bottom barrel. The tested route swings wide around the last three guards.

**Focused checks**

- [55 floor and objective checks](../tests/sandglass_floor.gd) cover six stair flights, connected area, multiple heights, clear guard starts, two partner alerts, supplies, both pearls, the secret and the exit. The gate checks stage the player at the objective and doorway to isolate key and score rules.
- [63 campaign checks](../tests/island_progress.gd) include entering and resuming 1-5 on Hard with the rotary gun, six water units, two shield hits and 50% drowsiness. Retry restored that loadout and the launcher pickup. Hall two stayed shut after Pennant Run. Finishing Sandglass opened only the next hall. Its equipment reset and unlock survived relaunch. Save formats and the independent gateway trial are unchanged.

From the repository root, use `bridge` or `tunnels` with a difficulty in the last command, or use `full medium` for the complete circuit.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/sandglass_floor.gd
godot --headless --path project --fixed-fps 60 --script ../tests/island_progress.gd
godot --headless --path project --fixed-fps 20 --script ../tests/sandglass_routes.gd -- bridge medium
```

The silent preview cuts between moments of a separate scripted Medium bridge run. Its extra turn to look at the glass changes the combat timing. The player finished with 21 guards asleep, leaving both pearls and the secret for the full circuit. Linux software OpenGL used 832 × 468, reduced shadows and no multisampling. The scenery stills use separate cameras.

**Manual Mac mini M1 verification remains open.** Check frame pacing across the entire court, transparency at the neck, route recognition from above, and the Hard refill margin with ordinary mouse aim.

**Proposed ZA-SP11.** Trial the wall-climbing Druul apien in an underground shaft. Test its shadow, warning before an overhead throw, hit zones and fall with the pistol before building Chalk Shaft.
