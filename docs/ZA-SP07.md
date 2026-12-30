# ZA-SP07 · Kiln Steps

**30 December 2026 · Sand Kingdom 1-3 · Playable prototype**

Press **Enter** on the Bucket Bazaar scorecard in the island campaign. For a fresh Medium start with no campaign save, open [kiln_steps_trial.tscn](../project/kiln_steps_trial.tscn) and press **F6**. The [smaller throwing trial](ZA-SP06.md) remains available.

## Find the sunburst

The great bottle kiln rises 22.8 metres above the upper terrace. Its gilded sun is visible between the first two furnaces. The golden key lies in front of the firebox, nine metres above street level.

- **Firing court.** The first Zaandkieper has a clear throwing lane. There is space to strafe, a kiln to duck behind and a turquoise shell on the way in. Try reversing as the ball leaves the hand. The water-bomb launcher is on the right and the renewable barrel is on the left.
- **West · Red workshops.** Three flights each gain three metres. Turn left at the first landing and climb past the chimney. The kiln on the next terrace breaks the sightline between a patrolling Korrel and a second thrower. Circle it to deal with one threat at a time. Turn right for the last climb.
- **East · Blue arcade.** The two Drulepuuls under the striped arches alert one another. Beyond them, two Korrels cover the approaches to a renewable barrel. The long stair exposes the player to a lob from above. Keep room to change direction. Cross the narrow span to the key.
- **Lower circuit.** Drop from the west edge of the key terrace to find the cold kiln under the gallery. Its missing grate leaves space to slip past the crate for a coral shell and a pearl. Look behind the tile stock beneath the eastern landing for a second pearl. Both finds are accessible with the crates intact. The charcoal crate in the southwest yard hides a waterpack.
- **Home.** From the key, look for the two blue chimneys at the gate. The turquoise borders mark two descending platforms between the kiln rows. Run off each edge to land three metres lower. The key alone opens the gate. No special jump, weapon upgrade or score is required.

The [geometry](../project/levels/kiln_steps.gd) has **9,746.69 m²** of connected standing area at 0.25 m spacing. The measurement uses the actual capsule with crates intact and the gate shut. It counts reachable storeys separately and excludes the two one-way return platforms. Their landings are verified in motion. The [solo roster](../project/campaign/steps_guards.tscn) contains 18 patrolling Korrels, seven Zaandkiepers and five Drulepuuls. The Bazaar recovery timings and [attack values](ZA-SP06.md) carry over.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Compatibility, Jolt, 60 physics ticks per second. The [continuous runs](../tests/kiln_steps_run.gd) use keyboard and mouse events from spawn to scorecard, with the basic pistol and twelve units of water. Attacks count visible launches and charge warnings. Times include aiming pauses and refills. These repeatable routes assume prior knowledge of the level.

| Run | Time | Travel | Shots | Attacks | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy west | 70.6 s | 245.7 m | 31 | 7 | 0% | 7 |
| Easy east | 66.1 s | 233.1 m | 30 | 8 | 42% | 7 |
| Medium west | 70.8 s | 245.7 m | 31 | 13 | 42% | 7 |
| Medium east | 67.2 s | 233.1 m | 33 | 11 | 30% | 7 |
| Hard west | 73.0 s | 245.7 m | 36 | 17 | 36% | 6 |
| Hard east | 69.6 s | 233.1 m | 39 | 13 | 64% | 5 |
| Medium full | 221.1 s | 839.2 m | 79 | 27 | 30% | 6 |

The west route cleared 12 guards and the east route cleared 13. The full circuit cleared all 30, found the secret and both pearls, broke the charcoal crate and collected its reserve. The lower circuit rewarded the detour with a two-hit shield. Attack counts rose with difficulty on both direct routes. Peak drowsiness also depends on the instant a guard releases, the player's movement and when a drink is collected. A single peak cannot establish the difficulty curve.

**Changes after playthroughs.** A sprint carried the player past the return shell while still airborne. It now sits 4.75 m beyond the lip. The east Hard run reached the cooling barrel with one unit and the full circuit reached the central pump with one. Three optional packs moved closer to the first west landing, the eastern crossfire and the passage under the last west flight. The route timings use none of those packs. Five renewable barrels, including the one near spawn, remain available after finite vats run dry.

- [30 floor and objective checks](../tests/kiln_steps.gd) cover guard clearance, the area threshold, four flights, overlapping paths, supplies, both pearls, the secret, a locked gate and a staged finish without a kill.
- [39 island progression checks](../tests/island_progress.gd) include entering 1-3 on Hard, loading from disk, retrying after defeat and carrying the launcher into the 1-4 placeholder. A depleted Bazaar exit with four water and 62% drowsiness produced six water and 50% on entry. The second realm stayed locked until the fifth exit. The bridge revision and the separate gateway trial are unchanged.
- Sun Gate west and Bucket Bazaar east passed on Medium with the [shared input helpers](../tests/campaign_run.gd).

Run from the repository root. For the last command, use `west` or `east` with `easy`, `medium` or `hard`, or use `full medium`.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/kiln_steps.gd
godot --headless --path project --fixed-fps 60 --script ../tests/island_progress.gd
godot --headless --path project --fixed-fps 20 --script ../tests/kiln_steps_run.gd -- full medium
```

The silent preview cuts between the two Medium approaches and the west run's return. It uses Linux software OpenGL, reduced shadows and no multisampling. It was captured before the three optional waterpacks moved. The overview uses a separate camera.

**Manual Mac mini M1 verification remains open.** Check frame pacing from the high terrace, whether the east throw is visible above the stair, water margins with ordinary mouse aim and whether the descent is clear on a first visit.

**Proposed ZA-SP08.** Prototype the Zaandwupper in one battlement encounter before building Pennant Run. Test the crouch, committed leap, landing recovery and a late sidestep with the starter pistol.
