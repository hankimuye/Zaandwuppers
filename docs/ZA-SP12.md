# ZA-SP12 · Chalk Shaft

**30 December 2026 · Underground Labyrinth 2-1 · Playable prototype**

Complete Sandglass in the [island campaign](../project/island_run.tscn) and enter the second hall. This first level of a new world keeps the difficulty chosen on Urk and starts with a full pistol, no reserve, no shield and no drowsiness. Open [chalk_shaft_trial.tscn](../project/chalk_shaft_trial.tscn) and press **F6** for a standalone Medium run without saves.

## The descent

Start 18 metres above the ore gate. Take the shell and watch the first [Druul apien](ZA-SP11.md) climb between the lamps. There is room to sidestep both throws. A headshot as it raises its hand brings it down. The pressure blaster is to the right. Take the stairs on that side to the fork by the winding wheel.

- **Open scaffold.** Follow the green stairs past the wheel to the west. A Zaandwupper guards the landing. The next climber attacks from the side wall, within sight of a patrolling Korrel. The last stretch leaves you exposed to the guards on the key gallery.
- **Covered tram cut.** Take the rust-coloured walkway to the east. Two Drulepuuls rush down the tracks at different times. Look past them to the high wall just beyond the roof. A climber guards the turn onto the gallery.
- **Return.** Take the key under the three gold lamps. The hoist starts moving. Two flights lead down from this gallery. Follow the rails east around the engine to the orange gate. The stairs by the west siding let you regain the scaffold if you dropped too soon.

For both pearls, cross the narrow upper brace to the cache before descending, then search the stores beneath the starting deck. The upper cache also has a double-barrel water gun and a gold shell. The lower pearl registers the secret. You can walk past the boxes into the storeroom. Four other crates hide reserve waterpacks.

## Layout and combat

The [map](../project/levels/chalk_shaft.gd) has **8,906.62 m²** of connected walking surface on four main elevations. The survey follows the player capsule from spawn at 0.25 m spacing with the exit shut and the crates intact. It counts stacked floors separately and ignores moving actors.

The [winding wheel](../project/levels/winding_wheel.gd) spans 18.2 m across its teeth. The loaded skip and counterweight travel 4.9 m in opposite directions and pause with the fight. The hoist is a landmark. Riding it is outside the playable route. The [encounter](../project/campaign/chalk_shaft_encounter.tscn) provides 16 renewable barrels including the entrance refill, plus five vats with 12 units each.

The [47 guards](../project/campaign/chalk_shaft_guards.tscn) comprise 20 patrolling Korrels, seven Drulepuuls, seven Zaandkiepers, six Zaandwuppers and seven Druul apien. Two Korrel pairs share alerts, one by the fork and one on the return tracks. Two Drulepuul pairs alert each other when splashed. The first climber has its own wall on the starting deck.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Compatibility, Jolt, 60 physics ticks per second. The [continuous routes](../tests/chalk_shaft_routes.gd) use movement, aim, fire and dip inputs from spawn to the scorecard. All start with twelve water units and skip both gun pickups. Attacks count visible launches and warnings. Water includes reserves.

| Run | Time | Travel | Shots | Attacks | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy scaffold | 123.2 s | 337.6 m | 47 | 21 | 12% | 8 |
| Easy cut | 120.7 s | 334.0 m | 49 | 16 | 0% | 8 |
| Medium scaffold | 129.7 s | 337.7 m | 67 | 32 | 28% | 7 |
| Medium cut | 129.9 s | 334.2 m | 70 | 31 | 52% | 7 |
| Hard scaffold | 131.6 s | 339.8 m | 70 | 43 | 88% | 7 |
| Hard cut | 129.8 s | 334.1 m | 72 | 38 | 62% | 8 |
| Medium full circuit | 295.4 s | 938.0 m | 124 | 52 | 70% | 7 |

The direct routes put 26 guards to sleep on the scaffold or 27 in the cut. Neither required a pearl, a secret, a special jump or an upgraded weapon. The first Hard scaffold run reached the key at 88% drowsiness and fell asleep after fighting the climber. A short detour for the existing drink just beyond the key before that fight allowed the player to finish. Enemy strength stayed unchanged.

The full circuit visited the upper cache, crossed the scaffold, doubled back to the tram cut and searched the lower stores before following the rails out. It put all 47 guards to sleep, found the secret and collected both pearls in one run.

### Focused checks

- [98 floor and encounter checks](../tests/chalk_shaft_floor.gd) cover all six flights, overlapping walkways, backing and landing clearance for every climber, two patrol alerts, supplies, crate shots, refill access, hoist movement, pause, both pearls, the secret and the exit. Separate staged checks confirm the gate blocks the player without the key and permits a finish with all three scores at zero.
- [78 island progression checks](../tests/island_progress.gd) include Hard entry, retry and disk resume at 2-1. Replaying a clear left the first save intact. The second hall and a fresh launch both resumed 2-2 with the pressure blaster, eight water units and drowsiness capped at 50%. The remaining 14 realm slots still use test encounters. Bridge checkpoint IDs, save format and the original gateway trial are unchanged.
- [22 climber checks](../tests/druul_apien.gd) passed after the Chalk Gallery and Chalk Shaft began sharing stonework, supports and lamps.

From the repository root, use `scaffold` or `cut` with `easy`, `medium` or `hard`. Use `full medium` for the sweep.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/chalk_shaft_floor.gd
godot --headless --path project --fixed-fps 60 --script ../tests/island_progress.gd
godot --headless --path project --fixed-fps 60 --script ../tests/druul_apien.gd
godot --headless --path project --fixed-fps 20 --script ../tests/chalk_shaft_routes.gd -- scaffold medium
```

The silent preview cuts between moments of a separate Medium scaffold run, including a longer look at the wheel. The extra turn changes attack timing. Linux software OpenGL used 832 × 468 with reduced shadows and no multisampling. The stills use separate cameras in the same scene.

## Manual Mac mini M1 checks pending

The direct runs took about two minutes with a known route and precise aim. Check how long a first visit takes, whether the triple lamps draw the eye from both approaches and whether the rails make the gate easy to find. Check the room to strafe in the tram cut, visibility of the drink on Hard and the water margin after missed shots. Measure frame times from the upper brace with the wheel and active guards in view.

**Proposed ZA-SP13.** Test the Beddezeiker in isolation. Make its curl, rolling charge and exposed belly readable with sound off before building Rattleworks for 2-2.
