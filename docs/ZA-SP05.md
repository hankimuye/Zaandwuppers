# ZA-SP05 · Bucket Bazaar

**30 December 2026 · Sand Kingdom 1-2 · Playable prototype**

Finish Sun Gate in the island campaign and press **Enter** on the scorecard. For a fresh Medium start with the pistol, open [bucket_bazaar_trial.tscn](../project/bucket_bazaar_trial.tscn) and press **F6**. The standalone scene leaves campaign saves alone.

## Two routes to the copper bucket

The giant bucket hangs over the key. Take the double barrel from the right-hand stall if you want to fight at close range. The entrance barrel can top up a partially full tank carried from Sun Gate.

- **West, potters’ row.** Rust-coloured awnings lead to a pair of Drulepuuls. Wet either one and its partner reacts. Their charges start at different times. The straight stair climbs past two Korrels to the gallery.
- **East, salt quay.** The blue-green stalls hide a bend. Watch for a crossfire between the counters, then a charge in the narrow street. The second stair climbs sideways to a landing. Look behind the cargo for a pearl and a spare pack.
- **Under the gallery.** There is a side entrance to a storeroom under the western landing. Squeeze past the stock for a pearl and a coral shell. It is possible to enter with every crate intact.
- **Home.** Take the golden key, turn towards the market and follow the timber walk above the cistern. Drop from its open end and head for the twin green standards at the starting gate. The key alone opens the exit.

The [market](../project/levels/bucket_bazaar.gd) has **11,764.69 m²** of connected standing area, measured at 0.25 m spacing with intact crates and a closed gate. The test uses the player capsule, checks clearance and counts the two storeys separately. The two flights have continuous collision slopes beneath the treads. The sightlines from above and the open street below offer different ways back. The gallery shortcut is always present.

## Reading a hit

A surviving guard rocks back and settles over 0.24 s. Watch the Drulepuul’s bucket tip or the Korrel’s crest swing. A stronger splash produces a larger tilt. Successive hits alternate sides and blend from the current pose. Pausing holds the reaction. The animated head moves independently of the throwing hand, collision shapes, patrol, charge and warning clocks. A damp Korrel can still throw. Soaking the guard completely still puts it to sleep.

The [shared guard view](../project/campaign/sand_guard_view.gd) supplies the movement to all four current enemy types. The focused pose checks cover the two species in the Bazaar. The existing light-guard thresholds remain two, three and four body hits across the three difficulties. A direct weak-point hit counts twice.

## Throw timing

Only the Bazaar shortens the pause after a Korrel lands. The [watch](../project/campaign/korrel_watch.gd) applies 66% of normal recovery on Medium and Hard. The first warning, jump, release, projectile speed and limit of one pinch in flight stay the same. Drulepuuls keep their own charge recovery and paired alarm. The bridge locks the mode for the adventure.

The [timing check](../tests/bazaar_tempo.gd) held the target seven metres away in a clear line of sight and observed three real launches and two impacts per setting. First release was 2.867 s from a fresh, stationary encounter for both watches. Patrols already partway through their rest can react sooner.

| Mode | Sun Gate interval | Bazaar interval | Increase in sustained throws per minute |
| --- | ---: | ---: | ---: |
| Easy | 4.033 s | 4.033 s | 0% |
| Medium | 3.367 s | 2.833 s | 18.8% |
| Hard | 2.733 s | 2.417 s | 13.1% |

**Balance finding.** A temporary copy of the Bazaar with the original recovery produced the same attack counts and peak drowsiness on both west runs as the faster version. An accurate player can win many duels before a second throw. The faster recovery matters when a guard stays active. Assess that difference with human aim before changing Sun Gate or shortening the visible warning.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Compatibility, Jolt, 60 physics ticks per second. The [continuous runs](../tests/bucket_bazaar_run.gd) used only keyboard and mouse events from a fresh entrance to the scorecard. Each started with the basic pistol and twelve water units. Attacks count sand launches and Drulepuul charge warnings, including charges interrupted by a final hit.

| Run | Time | Travel | Shots | Attacks | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy west | 72.1 s | 297.1 m | 19 | 9 | 0% | 9 |
| Medium west | 73.0 s | 297.1 m | 21 | 11 | 20% | 8 |
| Medium east | 78.7 s | 323.2 m | 20 | 8 | 0% | 8 |
| Hard west | 76.1 s | 297.1 m | 29 | 12 | 75% | 6 |
| Hard east | 82.4 s | 323.2 m | 30 | 14 | 60% | 6 |
| Medium full circuit | 189.2 s | 796.1 m | 53 | 19 | 0% | 7 |

Each direct route put ten guards to sleep. The full circuit cleared **16 Korrels and six Drulepuuls**, registered the secret and collected both pearls. Six shots opened a cargo crate. Taking the shell in the vault helped protect the player on the second climb. The full circuit used the renewable cistern barrel twice.

The second west barrel is the tightest refill on Hard. The runner reached it with one water unit. Each side has a six-unit vat followed by a twelve-unit vat. Renewable barrels are available at the entrance, central cistern and tower. Moving the tower barrel back against the wall cleared the eastern approach to the key. Deliberate pauses for the opening throw and the raised walk are part of the timings. They measure repeatable routes, not first-time exploration.

- [19 geometry and objective checks](../tests/bucket_bazaar.gd) cover clearance, motor movement over both stair seams, the raised return and drop, pickups, locked gate and a staged key-only finish.
- [27 island progression checks](../tests/island_progress.gd) include direct entry and a fresh launch into 1-2 on Hard. The blaster, nine water, reserve pack, coral shield and 23% drowsiness survived both transitions. The original gateway trial retains its separate saves.
- [Nine hit checks](../tests/hit_reaction.gd) cover patrol, pause, attack release, charge, repeat hits and sleep. All three timing comparisons passed.

Run from the repository root. The final command accepts `west`, `east` or `full`, followed by the initial fixture difficulty. The full circuit was verified on Medium.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/bucket_bazaar.gd
godot --headless --path project --fixed-fps 60 --script ../tests/island_progress.gd
godot --headless --path project --fixed-fps 60 --script ../tests/hit_reaction.gd
godot --headless --path project --fixed-fps 60 --script ../tests/bazaar_tempo.gd
godot --headless --path project --fixed-fps 20 --script ../tests/bucket_bazaar_run.gd -- full medium
```

**Manual Mac mini M1 verification remains open.** Check frame pacing from the gallery, legibility of the flinch during a throw, the west refill margin with ordinary aim and whether players recognise the return route from the tower. The silent Linux clips use software OpenGL, reduced shadows and no multisampling in the capture copy. The gameplay clip cuts between parts of the Medium west run. The close-ups use a separate camera and one-third playback speed.

**Proposed ZA-SP06.** Give the Zaandkieper its coastal shell design and a readable sandball wind-up. Test a pistol interception and a dodge around one kiln before building the full Kiln Steps map.
