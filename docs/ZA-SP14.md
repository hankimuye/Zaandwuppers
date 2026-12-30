# ZA-SP14 · Rattleworks

**30 December 2026 · Underground Labyrinth 2-2 · Playable prototype**

Press **Enter** on the Chalk Shaft results screen to continue with the bridge difficulty and carried equipment. For a separate Medium run with a fresh pistol, open [rattleworks_trial.tscn](../project/rattleworks_trial.tscn) in Godot 4.8 and press **F6**.

## The second charge

The first Beddezeiker has a clear lane down the middle of the intake. Take the coral shell, wait for the legs to fold, then step to either side. The roll follows the line it chose at the tuck. The closed shell deflects jets and splash damage. A hit costs a shield charge or 32 points of drowsiness and the creature recovers without exposing its belly.

When it misses, turn and shoot between the kicking legs. Each belly hit counts double. The brief opening ends even if the player keeps firing. The Beddezeiker rolls upright and unfolds in 0.60 s, turns towards a visible player within reach and winds up again. The 0.95 s warning remains intact. Earlier hits still count. A soaked Beddezeiker closes its eyes and settles shell-up in a puddle so it looks different from a live one on its back.

| Difficulty | Original belly phase | Current belly target | Pistol hits on the belly from dry |
| --- | ---: | ---: | ---: |
| Easy | 2.44 s | 1.40 s | 3 |
| Medium | 2.10 s | 1.05 s | 4 |
| Hard | 1.79 s | 0.80 s | 5 |

The pistol fires once every 0.20 s. Five hits would use the entire Hard window before allowing any time to aim. Land a headshot as it approaches, use a stronger weapon or prepare to dodge a second time. Normal walking targets and soak thresholds remain as in the [original trial](ZA-SP13.md).

In the [Drum House input test](../tests/beddezeiker_run.gd) the player hit the face once, spent a shot against the closed shell, dodged, deliberately missed the first opening and dodged again. All three runs soaked the guard during the second opening, took both pearls, found the secret and exited at zero peak drowsiness. The exposed target lasted 84, 63 and 48 physics ticks respectively. The runs took 20.2, 20.1 and 20.0 s and used four, five and six shots.

## Finding the key

- **West.** Follow the rails left to the rust staircase. Watch the rolling guard on the landing and look high on the left wall. Take the second staircase to the top shelf. A second climber and a leaping Zaandwupper cover the approach to the crown gear.
- **East.** Climb the green staircase and fight along the screening deck. Turn left across the projecting platform to the second climb. For a detour, keep going through the covered siding to a pearl and a gold shell.
- **Return.** Take the key under the crown gear. The two big sorting drums start turning in opposite directions. Take the middle staircase down, cross between them and drop down the stepped hoppers. Follow the diagonal tracks to the green arch in the dispatch bay.
- **Under the decks.** Walk the loading floor and the narrow back tracks beneath the crown gear. A lamp marks the gap in the split drum under the west landing. Walk in through its torn side to find the second pearl and register the secret. The key alone opens the gate.

## Layout and placements

The [map](../project/levels/rattleworks.gd) has **9,765.56 m²** of connected walking surface. The player capsule survey starts at the entrance with the gate closed and crates intact. It samples at 0.25 m intervals, counts floors at different heights separately and ignores moving guards. Five stairways connect the floor, the 6 m decks and the 12 m gallery. The central return has three 2 m drops. The [drums](../project/levels/rattle_drums.gd) turn at up to six revolutions per minute. Their fixed hulls and supports leave the bridge clear. They stop with the session on pause.

The [roster](../project/campaign/rattleworks_guards.tscn) has 21 Korrels, nine Drulepuuls, seven Zaandkiepers, six Zaandwuppers, five Druul apien and six Beddezeikers. Two Korrel pairs share alarms. A pair of Drulepuuls under the east climb alerts on a splash. The opening roller has its own lane. Later rollers share landings with ranged attackers.

The [solo encounter](../project/campaign/rattleworks_encounter.tscn) puts the pressure blaster to the right and the water-bomb launcher to the left of the start. The double barrel is near the west approach. There are 19 renewable barrels including the starting station, six finite vats and five waterpacks hidden in crates. The barrel at the fork sits off the tracks to leave the eastward run clear.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, 60 physics ticks per second. The [continuous routes](../tests/rattleworks_routes.gd) use only keyboard and mouse events after selecting the starting difficulty. All start at the entrance with twelve water units. No other weapons, special jumps or equipment grants are used. Attacks count launches including rolls. Water includes the reserve pack.

| Route | Time | Travel | Shots | Attacks | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy west | 100.0 s | 291.3 m | 42 | 13 | 0% | 8 |
| Easy east | 103.0 s | 303.8 m | 41 | 14 | 0% | 14 |
| Medium west | 109.5 s | 291.8 m | 59 | 17 | 40% | 11 |
| Medium east | 112.2 s | 306.3 m | 58 | 22 | 36% | 12 |
| Medium full | 303.2 s | 898.4 m | 142 | 48 | 56% | 12 |
| Hard west | 113.7 s | 291.9 m | 61 | 24 | 28% | 12 |
| Hard east | 114.8 s | 306.9 m | 62 | 26 | 12% | 13 |

The west path cleared 20 guards and the east path cleared 22. The full circuit climbed the west side, doubled back, took the east detour, claimed the key and crossed the bridge. It swept the lower tracks before exiting with 54 of 54 guards asleep, both pearls and the secret. The direct runs took under two minutes with precise aim and known routes. Attack timing changes with the player's path, so a lower peak on Hard can reflect a better dodge or an earlier drink.

### Focused checks

- [36 Beddezeiker checks](../tests/beddezeiker.gd) cover the live hit zones, deflection, all three openings, contact, cover, edge safety, pause and sleep. In the stationary follow-up test the guard charged again within 2.27 s of closing the belly, resisted damage throughout that roll and hit the player.
- [113 floor and encounter checks](../tests/rattleworks_floor.gd) include the five flights, stacked decks, both alert pairs, roller and climber positions, refill access, weapons, hidden packs, the split drum, counter-rotation and the gate. A separate check finished with the key and all three scores at zero. The [98 Chalk Shaft checks](../tests/chalk_shaft_floor.gd) also passed after sharing the mine survey.
- [95 progression checks](../tests/island_progress.gd) include Hard entry, retry, disk resume and replay protection. Finishing 2-2 led to the temporary 2-3 encounter with the launcher selected, the pressure blaster retained, six water units and drowsiness capped at 50%. The third hall stayed closed. Bridge save IDs, the save format and the independent gateway trial are unchanged.

From the repository root, use `east` or `west` with `easy`, `medium` or `hard`. Use `full medium` for the complete circuit.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/beddezeiker.gd
godot --headless --path project --fixed-fps 20 --script ../tests/beddezeiker_run.gd -- medium
godot --headless --path project --fixed-fps 60 --script ../tests/rattleworks_floor.gd
godot --headless --path project --fixed-fps 60 --script ../tests/island_progress.gd
godot --headless --path project --fixed-fps 20 --script ../tests/rattleworks_routes.gd -- west medium
```

The silent video cuts between separate Medium takes at normal speed. It lets the first belly opening pass and includes a longer look at the drums. The preview uses Linux software OpenGL, Compatibility, 832 × 468, reduced shadows and no multisampling. The overview uses a separate in-engine camera.

## Manual Mac mini M1 checks pending

Check whether a new player can read the first tuck and turn in time, especially on Hard. Look for confusion between the recovery and sleeping poses. Check how easily players find the gate from the bottom of the hoppers and how many refills they use after missed shots. Measure frame times from the crown gallery and on the bridge with both drums turning.

**Proposed ZA-SP15.** Test the Oorwurm in a short tunnel. Give it a moving furrow that a player can read with sound off, a committed emergence and a window for a pistol counterattack. Prove it in isolation before adding it to Whispering Forks.
