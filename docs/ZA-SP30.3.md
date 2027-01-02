# ZA-SP30.3 · Water and recovery

**2 January 2027 · Single player · Midnight Nursery (4-2)**

The pressure blaster now puts an ordinary Medium Korrel to sleep with one body hit from up to 20 m. On Hard the same enemy needs two body hits. If both streams land, the double barrel can deliver four points in a single pull inside 6 m.

Try the [standalone level](../project/midnight_nursery_trial.tscn) with F6 on Medium or enter from Quilt Gardens in the island campaign. The bridges still lock the difficulty. No guard counts, enemy strengths, pursuit settings, firing intervals or player speeds changed. Only this level uses the new weapon settings. The other maps, practice court and gateway trial keep the previous values.

## What fits in a tank

All guns draw from one tank. The small number beside the selected gun counts full shots at the current price, including the pack. For example, 11 remaining units cannot launch a rocket, but they still buy 11 pistol shots. Switching and failed shots preserve the water.

| Weapon | Body soak | Water per pull | Old 12 | New 24 | New 24 + pack |
| --- | ---: | ---: | ---: | ---: | ---: |
| Pistol | 1 | 1 | 12 | 24 | 30 |
| Pressure blaster | 3 | 3 | 6 | 8 | 10 |
| Double barrel | 2 + 2 | 3 | 4 | 8 | 10 |
| Bomb | 4 direct | 8 | 3 | 3 | 3 |
| Rotary | 1 | 1 | 12 | 24 | 30 |
| Rocket | 6 direct | 12 | 2 | 2 | 2 |

The old blaster cost two and delivered two. Jet headshots still double soak. A full six-unit pack by itself no longer buys an extra bomb or rocket. With a full tank and pack, firing three bombs or two rockets leaves six units for jets. The reserve still pays first. A renewable vat fills either tank in one submerged dip and a fresh use action. Swimming would fill either in two seconds and leave the reserve intact. The Nursery uses vats.

Checkpoints keep the original format. A saved 9/12 from the previous level means 18/24 in the Nursery. On leaving, round down to whole twelfths and apply the existing half-tank minimum. For example, 17/24 carries 8/12 into 4-3. The next level's scorecard offer uses its actual capacity. Retry restores the entry amount. Replay starts full and leaves the checkpoint alone.

## A choice before the exit

The [ZA-SP30.2](ZA-SP30.2.md) Hard sprint took six drinks. Near the end, Keel erased the cost of the drop and two more drinks cleared the remaining drowsiness. The first experiment kept the old 12-unit tank, the same inputs and the same 22 drinks. Each moved drink still removes 40 points. Hold stays by the hull. Keel and Hook now sit beside the east and west book stacks respectively.

| Drinks moved | Peak drowsiness | At the arch |
| --- | ---: | ---: |
| Neither | 76% | 0% |
| Keel only | 83% | 3% |
| Hook only | 76% | 3% |
| Both | 83% | 43% |

All four runs lasted 52.97 s and saw 131 attack starts. Moving only one left the other almost as effective on the direct line. Moving both made a detour worthwhile.

## Sustained fire

The [replay](../tests/nursery_firefight.gd) stages the veteran Sailor and its Pinnevoegel with two regular Korrels from the west. The player starts close, alternates left and right every half second, aims for the body and fights for up to eight seconds with one full tank. No packs, shields, drinks or refills. Enemies move, attack and help each other. The test stops early if everyone is asleep. Otherwise the player stays exposed even after running dry. Results describe one formation and aiming routine. Incidental head hits, misses and ally rescues matter.

First compare the blaster on both difficulties. Each result shows **opponents soaked out of four / hits taken**. The two rows with three soak at a cost of two were temporary experiments.

| Tank | Soak | Cost | Shots available | Medium | Hard |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 12 | 2 | 2 | 6 | 1 / 4 | 2 / 1 |
| 24 | 2 | 2 | 12 | 3 / 1 | 3 / 0 |
| 12 | 3 | 2 | 6 | 3 / 2 | 3 / 1 |
| 24 | 3 | 2 | 12 | 4 / 0 | 4 / 0 |
| 12 | 3 | 3 | 4 | 3 / 2 | 2 / 4 |
| **24** | **3** | **3** | **8** | **4 / 0** | **3 / 1** |

At two water per three-point shot, ten body hits cleared the Hard group in 3.22 s with four units left. At three water, the eight body hits exhausted the tank at 2.52 s and left the Pinnevoegel active. The new price rewards the blaster's reach without giving it a free advantage in soak per unit over the pistol.

| Weapon | Medium soaked, old → new | Hard soaked, old → new | Hard shots fired, new | Hard hits taken, new |
| --- | ---: | ---: | ---: | ---: |
| Pistol | 2 → 3 | 1 → 3 | 24 | 3 |
| Blaster | 1 → 4 | 2 → 3 | 8 | 1 |
| Double barrel | 2 → 4 | 3 → 4 | 7 | 0 |
| Bomb | 3 → 3 | 3 → 3 | 3 | 0 |
| Rotary | 3 → 4 | 2 → 3 | 24 | 0 |
| Rocket | 3 → 3 | 2 → 2 | 2 | 2 |

The twin cleared Hard in 5.03 s with two incidental head contacts among fourteen jets. The rotary left one soak point. During the pistol run the Pinnevoegel dried the veteran once. A separate demonstration starts near the blaster pickup against four Korrels and a crate. That group has no flying helper.

## Continuous pistol routes with both changes

| Route | Seconds | Shots | Attack starts | Peak | Exit |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy, key first | 68.17 | 6 | 43 | 75% | 35% |
| Medium, lever first | 48.42 | 8 | 51 | 71% | 43% |
| Medium, key first | 81.92 | 8 | 93 | 80% | 28% |
| Hard, direct | 52.97 | 11 | 131 | 83% | 43% |
| Hard, east books | 55.15 | 11 | 129 | 76% | 12% |
| Hard, west books | 55.77 | 11 | 143 | 83% | 15% |
| Easy, secret and all four pearls | 140.02 | 6 | 70 | 86% | 41% |

All seven routes finished after soaking just two enemies. The direct Hard run still escaped with 25 units including the pack, with no confirmed hunter in clear pistol reach at the arch. The west detour finished with 19 units and two hunters in reach. The bigger tank helps a player who fights. It does little to change a sprint. On the separate Hard bridge test, the runner who stopped in the open still fell asleep after 2.43 s. Fighting the opening pair first still allowed a three-second stop ending at 84%.

## Verification

Automated on Linux with Godot 4.8 stable 6b1d9928d, Compatibility renderer for capture and Jolt physics. The [water checks](../tests/nursery_balance.gd) passed 25 assertions. The floor passed 117 and island progression passed 283 including the 4-1 to 4-3 transition, retry, disk restore and replay. Existing weapon balance, practice, status bar, waterpack, swimming and checkpoint checks passed.

After importing, run from the repository root. The firefight takes medium or hard, a weapon number and one of base, tank, blaster or both. The blaster setting includes the new three-unit price. For the Hard route, omit the final argument for the direct line or use keel or hook for a detour.

~~~sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/nursery_balance.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/nursery_firefight.gd -- hard 2 both
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/midnight_nursery_run.gd -- hard keel
~~~

Manual Mac mini M1 play remains open. Check the selected shot count at normal viewing distance, the choice between the blaster and twin, and whether both recovery detours look inviting under fire.

**Next proposal.** Try this balance with pursuit in one early map, Sun Gate. Check whether a new player learns to refill and whether the two gallery approaches offer different decisions. Keep existing campaign-wide defaults until the early and late levels have both been assessed.
