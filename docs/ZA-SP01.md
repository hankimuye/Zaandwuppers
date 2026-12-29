# ZA-SP01 · Sun Gate and level size

**30 December 2026 · First playable scale study**

The owner wants every level twice the average size of a Quake 1 single-player map. Use **8,000 m² of connected dry floor per scored level** as the provisional minimum. The proposed [campaign](ZA-SP.md) applies it to the island and each of the 20 castle maps. The hall is a connector. Record how long first-time players take, how they find their way back and where fights feel too sparse. Empty running distance adds little to an adventure.

## How the estimate works

I sampled the 30 numbered maps in the four original episodes including secret levels, each weighted equally. START, END, multiplayer and expansions are outside this sample. The [released sources](https://rome.ro/resources) are available in a [community rebuild at this revision](https://github.com/fzwoch/quake_map_source/tree/27abebaa3886bb0e3156cce3a604673d22b243f8/bsp). Recompilation can change geometry. The game uses no Quake assets, maps or code.

The [offline measurement script](../tools/measure_reference.mjs) takes a local directory of those BSPs. It samples vertical columns every four map units, with an eight-unit cross-check. Count each floor separately at a solid-to-open transition in the standing-player hull, with upward normal above 0.7. Test for air at both origin and feet in the point hull to skip liquid beds. Add projected ground area, including stacked floors. Moving platforms are omitted. Ledges or sealed spaces can count even if a player cannot get there. This estimates scale and says little about playtime.

The mean was 3,870,076 square units at four-unit spacing. The two grid means differed by 0.003%. For comparison, match [Quake's 56-unit player height](https://book.leveldesignbook.com/process/blockout/metrics/quake) to the 1.80 m Godot player. That gives 3,998 m² per map and 7,997 m² doubled, rounded up to 8,000. The height ratio is a design choice. Movement speeds, proportions and route density differ. The sampling agreement does not resolve these uncertainties.

| Map | Square units at 8 | Square units at 4 |
| --- | ---: | ---: |
| E1M1 | 2782848 | 2788288 |
| E1M2 | 3089344 | 3088672 |
| E1M3 | 3055232 | 3058512 |
| E1M4 | 3324544 | 3325536 |
| E1M5 | 3431424 | 3435808 |
| E1M6 | 2128576 | 2129456 |
| E1M7 | 1626688 | 1625792 |
| E1M8 | 4200768 | 4202000 |
| E2M1 | 3087104 | 3087696 |
| E2M2 | 2475648 | 2475920 |
| E2M3 | 2867712 | 2867488 |
| E2M4 | 3873984 | 3873136 |
| E2M5 | 3671424 | 3669184 |
| E2M6 | 2890624 | 2889840 |
| E2M7 | 3770176 | 3767872 |
| E3M1 | 3731392 | 3731952 |
| E3M2 | 2720576 | 2720768 |
| E3M3 | 2083008 | 2084992 |
| E3M4 | 3165952 | 3164272 |
| E3M5 | 5835776 | 5831920 |
| E3M6 | 4182144 | 4182368 |
| E3M7 | 2196800 | 2197248 |
| E4M1 | 2199744 | 2199744 |
| E4M2 | 4182144 | 4184912 |
| E4M3 | 5454720 | 5451968 |
| E4M4 | 8418240 | 8419088 |
| E4M5 | 7477440 | 7477280 |
| E4M6 | 4728128 | 4727024 |
| E4M7 | 6064640 | 6063104 |
| E4M8 | 7382016 | 7380432 |

## Sun Gate results

Run [sun_gate_trial.tscn](../project/sun_gate_trial.tscn) with F6. Look for the gold sun above the north arcade. Either staircase leads to the key. Return to the gate behind the start. Twelve Korrels, a west storeroom and two pearls count towards the optional percentages. Try the blaster, break a crate for supplies and dip the nozzle in the starting barrel with E to refill. The three other vats have limited reserves.

The [Godot check](../tests/sun_gate.gd) measured **9,498.75 m²** on a 25 cm grid. Starting at spawn, it follows floor rays with standing capsule clearance through connected neighbours. It counts the upper gallery separately, ignores movable guards and keeps crates intact and the gate locked. A slight grid offset avoids rays landing exactly on shared shape edges. Both staircases also passed real player movement without jumping. The test checks key, secret and pearl access, the locked gate, key pickup and exit with zero kills. It moves the actor directly between checks. A continuous live combat run remains to be done.

From the repository root run `godot --headless --path project --fixed-fps 60 --script ../tests/sun_gate.gd`. On Linux, Godot 4.8 stable 6b1d9928d passed this check, progression.gd and campaign_save.gd. Mac mini M1 controls, visibility, performance and pacing remain open.

**Proposed ZA-SP02.** Play the whole route from entrance to scorecard. Check both approaches under fire, the way back with the key, resource spacing and the optional reward loop. Tune the encounters and signs before investing in finished art. Leave the existing save trial separate.
