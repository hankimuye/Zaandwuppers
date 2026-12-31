# ZA-SP27 · Crown Reef

**31 December 2026 · Sunken World 3-5 · Playable prototype**

Press **Enter** after Funnel Court to keep your gear. For a fresh Medium run, open [crown_reef_trial.tscn](../project/crown_reef_trial.tscn) in Godot 4.8 and press **F6**. The first refill is four metres to the left. The pressure blaster is on the right.

## Across the reef

The first Zaandskipper guards the near bank. The five piers of the causeway are underwater. From here the arch is visible above the far side of the lagoon.

- **Red terraces.** The west stairs climb in two stages. Interrupt the bright spiral at the foot of the storm caster on the first landing. Watch the wall on the left as you turn towards the second flight. The parapet beyond it hides a pearl. The rotary is on the first terrace.
- **Turquoise passage.** Three shell bearers defend the approach from the east. Draw a charge into a wider bay, sidestep the shell and fire at the exposed face. The first two can each call a veteran Korrel. The wall climber can reach the lower stairs. Check the sides for shields before the last climb.
- **Crossing.** A paved walk joins the ridges six metres up. From the east you can also turn under it and fight through the lower channel. The stair at its far end brings you up behind the guards on the crossing.
- **Crown arch.** The Ouwe logger and its Korrel partner defend the key. From the east, the Korrel is exposed before the heavy can get between you. From the west, jump the wave and fire at the lowered face. Look behind the arch for a stair that doubles back beneath the key. Another shell bearer guards the secret, the second pearl and Double Damage.
- **Return.** Taking the key lights the arch and lifts its two ornamental pearls. The shell patterns on the causeway rise in sequence over 2.33 seconds. Follow the gold strips down the centre stairs and cross the lagoon. The gate is behind the starting point. Only the key is required. The side paths stay open.

## Scale and opposition

The survey measured **11,277.69 m²** of connected walking surface on a 0.25 m grid, including stacked floors with standing clearance. It starts at the player with the causeway down and crates intact. The [layout](../project/levels/crown_reef.gd), [guard placements](../project/campaign/crown_reef_guards.tscn) and [single-player encounter](../project/campaign/crown_reef_encounter.tscn) remain separate.

| Guard | Count |
| --- | ---: |
| Veteran Korrel | 17 |
| Drulepuul | 14 |
| Zaandkieper | 9 |
| Zaandwupper | 8 |
| Zaandskipper | 8 |
| Inkeldekinkeldekoria | 5 |
| Beddezeiker | 4 |
| Mogge | 2 |
| Druul apien | 2 |
| Ouwe logger | 1 |
| **Total** | **70** |

Three shell bearers, both Mogge and the Ouwe logger have veteran partners. Two more pairs of Korrels share alarms near the start. All five weapon upgrades are available. Nineteen breakable crates hold supplies. Three of the 44 refill points hold twelve units each. The rest are renewable.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, Compatibility project. The [route driver](../tests/crown_reef_routes.gd) uses keyboard and mouse events to play a fresh session with the starter pistol. The driver knows the map, aims for weak points and times sidesteps against charge animations. Times are simulated. Attacks count visible starts, including interrupted casts. Water includes reserves.

| Route | Mode | Time | Distance | Pistol shots | Attacks | Peak drowsiness | Water left |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Terraces | Easy | 131.5 s | 348.7 m | 90 | 25 | 24% | 15 |
| Terraces | Medium | 139.7 s | 348.6 m | 105 | 32 | 74% | 14 |
| Terraces | Hard | 145.1 s | 352.4 m | 111 | 37 | 44% | 13 |
| Shells | Easy | 125.1 s | 346.7 m | 78 | 20 | 0% | 15 |
| Shells | Medium | 133.0 s | 352.0 m | 92 | 28 | 76% | 14 |
| Shells | Hard | 149.2 s | 379.6 m | 104 | 42 | 60% | 13 |
| Vault | Medium | 264.2 s | 756.7 m | 149 | 53 | 71% | 12 |
| Full sweep | Medium | 485.4 s | 1,414.5 m | 272 | 69 | 88% | 18 |

On Medium the terrace route put 22 guards to sleep, stopped six storms and used eleven refills. The shell route cleared 19, stopped four storms and refilled ten times. The vault route cleared 36 and collected both pearls and the secret.

The full sweep cleared **70/70 guards, 1/1 secret and 2/2 pearls** in one continuous run. The player explored the east passage and lower channel, took the key, followed the causeway back to the start, then climbed the west ridge and doubled back beneath the crown. The runner stopped 8 storms and refilled 34 times.

An early shell run reached the summit with no drowsiness even on Hard. Moving shields and reserves to the sides, pairing the first shell bearer with a veteran and extending the wall climber's view made the approach less forgiving. The final Hard run had one unit left after the first pair. It took a shield from the side of the summit and used the reserve at the crest during the wave fight. An attempt to stop and refill there ended in sleep. Peak drowsiness still varies with timing and aim. The scripts do not establish human difficulty.

The [190 layout checks](../tests/crown_reef_floor.gd) include eight flights, stacked floors, supplies, access to all 70 guards with the pistol, both directions of all six mixed alarms, pause, reload, the rising piers and a key-only finish. They check the narrow base of every storm caster and a line around the shield of each shell bearer.

The [227 progression checks](../tests/island_progress.gd) include the fourth hall staying locked on an unfinished visit, retry with the original gear, disk resume, replay isolation and a fresh pistol on entering 4-1. A separate transition check resumed a Hard checkpoint from the previous version, continued through Funnel Court and Crown Reef with Enter, then returned to the peaceful courtyard. The newly open fourth hall and original difficulty survived a relaunch. The checkpoint format and original gateway trial saves are unchanged. Layout and progression checks place the player at the boundaries under test.

Run from the repository root in an isolated test profile.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/crown_reef_floor.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/crown_reef_routes.gd -- shells hard
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/island_progress.gd
```

Choose `terraces` or `shells` with `easy`, `medium` or `hard`. Use `vault medium` to visit the parapet and the hidden chamber or `sweep medium` to clear both sides.

## Outstanding manual Mac mini M1 checks

Check whether a newcomer notices the side shields and can dodge the first charge, find the vault and recognise the way home after taking the key. Compare the summit with carried equipment. Measure frame times across the gardens, during the sand wave and as the causeway rises. The silent Linux video combines scripted gameplay from both approaches, two camera views and a separate campaign handoff. It uses software rendering.

## Next round

**ZA-SP28 · Pinnevoegel.** Test the first Kingdom of Dreams creature in a small standalone encounter. Its wingbeats can dry a damp ally. Give the player a visible chance to interrupt it with the pistol. Verify that a sleeping enemy stays asleep and the score cannot count it twice. Keep 4-1 on the temporary encounter until Quilt Gardens is ready.
