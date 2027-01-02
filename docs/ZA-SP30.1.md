# ZA-SP30.1 · Landings and combat balance

**2 January 2027 · Single player · Original PC games compared with the ZA-SP30 build**

On Hard in Midnight Nursery, the player fired eleven times during the opening fight, then ran for another 46 seconds without firing. At the exit, 38 awake guards still remembered the player. None was within ten metres with a clear line between its centre and the player's eyes. Longer memory alone cannot fix that gap.

This round changes landings and adds measurements. Enemy behaviour, water supply, weapon stats and difficulty settings stay at their ZA-SP30 values.

## The cost of a shortcut

Dry drops up to 2 m are safe. Beyond that, add 5 points of drowsiness per extra metre, rounded to the nearest point with a minimum of one. Contact height is measured to the nearest centimetre. The rate is provisional.

| Drop | 2 m | 3 m | 4 m | 6 m | 9 m | 12 m |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Added drowsiness | 0 | 5 | 10 | 20 | 35 | 50 |

Measure between supporting surfaces. A normal jump, bomb jump or rocket jump that returns to the same floor is safe. Each landing starts a new measurement. Swimming breaks a fall. Shells block sand and stay intact on landing. A brief dip of the weapon accompanies the change on the existing meter. The island bridges and practice court keep their original rules.

## What the three games do differently

These are single-player examples with ordinary ammunition and ideal hits. Maximum reserves, starting ammunition and shots before a pause are different quantities. A pellet count assumes the whole spread hits. Damage numbers only have meaning against targets in the same game.

### Quake

The player starts with 25 shells and can carry 100. Both shotguns share them. The other standard limits are 200 nails, 100 rockets and 100 cells. The basic shotgun spends one shell on six four-point pellets. The double spends two on fourteen. A 30-health Grunt takes two basic blasts or one double. A 200-health Ogre takes nine or four. Against the Ogre that is about 4 seconds versus 2.1 seconds from first shot to last. A powerful weapon buys time in the open.

Seeing a newly alerted monster can bring others into the fight. Visibility, distance and ambush settings matter. Grunts fire four instant pellet traces with spread and aim a little behind a moving target. Some enemies pressure the player immediately while others give a projectile to dodge. A sufficiently fast dry landing costs a fixed five points before protection.

Sources include the [Quake 1.06 game code](https://www.quakeone.com/q1files/documents/quake-progs-106.pdf) for starting gear, ammo limits, weapons, the two monsters and landing speed, and id Software’s [target acquisition and pursuit](https://github.com/id-Software/Quake-Tools/blob/master/qcc/v101qc/ai.qc).

### Quake II

The starting Blaster always works. Base reserves include 100 shells, 200 bullets and 50 rockets. The Blaster hits for 10. The three basic soldier variants have 20, 30 and 40 health, so they take two to four hits. At close range the shotgun can deliver 12 × 4 points in one shot. The soldiers themselves use different weapons, including a moving bolt, shotgun pellets and rapid gunfire.

An enemy can investigate a sound in a connected area. On losing sight, a pursuer can use the last sighting, follow recent trail markers and try a detour around an obstruction. The AI receives a location to investigate even if the player has turned the audio down. Hard landings scale with impact speed and water depth softens them.

See the [PC manual, weapons](https://files.replacementdocs.com/Quake_II_-_Manual_-_PC.pdf#page=14), [reserve limits](https://github.com/id-Software/Quake-2/blob/master/game/p_client.c), [weapon code](https://github.com/id-Software/Quake-2/blob/master/game/p_weapon.c), [pellet counts](https://github.com/id-Software/Quake-2/blob/master/game/g_local.h), [soldiers](https://github.com/id-Software/Quake-2/blob/master/game/m_soldier.c), [search behaviour](https://github.com/id-Software/Quake-2/blob/master/game/g_ai.c) and [falling damage](https://github.com/id-Software/Quake-2/blob/master/game/p_view.c).

### Duke Nukem 3D

The pistol and Ripper each hold up to 200 rounds in separate reserves. The shotgun and RPG each hold 50. The pistol pauses to reload at twelve-round intervals. Spending rockets leaves pistol ammunition available.

A 30-health Assault Trooper can take to the air and may drop pistol ammo. A 100-health Pig Cop announces itself, closes in and can dive to fire a shotgun. Their movement and attack ranges change the player's priorities. Some enemies leave ammunition or armour where they fell. The original game tracks time spent falling quickly and penalises long dry falls. The source supports sight checks and pursuit of remembered locations. We should avoid assuming a universal squad alarm.

See the [manual, pp. 9–10](https://manuals.plus/m/e2a54f131fb36447bed1417a2723d610cc0cbdf31a4cb6a87569ac13f669a190.pdf#page=9), the [enemy guide, sections 04-01-01 and 04-01-03](https://www.cheatbook.de/wfiles/dukenukem3db.htm) and the v1.5 release for [enemy strengths](https://github.com/videogamepreservation/dukenukem3d/blob/master/testdata/USER.CON#L146-L191), [Pig Cop actions](https://github.com/videogamepreservation/dukenukem3d/blob/master/testdata/GAME.CON#L5772-L5808), [pursuit](https://github.com/videogamepreservation/dukenukem3d/blob/master/source/GAMEDEF.C#L2040-L2082) and [falls and firing](https://github.com/videogamepreservation/dukenukem3d/blob/master/source/PLAYER.C#L2861-L2899).

## Our water economy

All six [weapons](../project/player/water_pistol.gd) draw on **one 12-unit tank** and an optional six-unit waterpack. Each row assumes the whole supply goes to that weapon. The last column assumes one ordinary Medium Korrel at a time, no bonuses, both jets connecting and full direct damage. Splash may soak more than one enemy. Headshots with jets double their strength.

| Weapon | Cost | Body soak | Interval | Shots per tank | Shots with pack | Korrels per tank |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Water pistol | 1 | 1 | 0.20 s | 12 | 18 | 4 |
| Pressure blaster | 2 | 2 | 0.33 s | 6 | 9 | 3 |
| Double barrel | 3 | 2 + 2 | 0.65 s | 4 | 6 | 4 |
| Water bomb | 4 | 4 | 0.85 s | 3 | 4 | 3 |
| Rotary | 1 | 1 | 0.13 s | 12 | 18 | 4 |
| Water rocket | 6 | 6 | 1.10 s | 2 | 3 | 2 |

A [normal Korrel](../project/campaign/patrolling_korrel.gd) takes two, three or four pistol body hits on Easy, Medium or Hard. A veteran takes three, five or six. On Medium the pistol stops an ordinary Korrel in 0.40 seconds after the first hit. The blaster needs 0.33 seconds and one more water unit. It buys reach (20 instead of 10 metres), but saves only 0.07 seconds. The double barrel can stop the same enemy immediately at six metres. The rotary fires its twelfth shot 1.47 seconds after the first. Two rockets leave every weapon empty. Swimming replenishes the tank at six units per second.

A body-hit calculation for the loaded single-player rosters shows why an evasion run is a poor measure of water needs. Sum each guard's required soak once. Ignore weak points, misses, area effects, bonuses and drying by a Pinnevoegel. Include hidden supplies in the pickup counts.

| Map | Easy | Medium | Hard | Renewable refills | Waterpacks | Drinks |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Sun Gate | 36 | 62 | 94 | 2 of 5 | 2 | 4 |
| Midnight Nursery | 204 | 274 | 352 | 27 of 27 | 15 | 22 |

On Hard, clearing Midnight Nursery this way would take almost thirty tanks of pistol fire. The recorded sprint spent eleven units. On that run the rear drop landed about nine metres lower, halfway down a staircase. Drowsiness went from 36 to 71. A drink 1.25 seconds later took it to 31. Picking up water or recovery on the fastest line gives the player little reason to stop and fight.

## What to test before Lost Slippers

1. **One pursuit trial in Midnight Nursery.** Keep the roster fixed. The [watch](../project/campaign/korrel_watch.gd) already shares sightings over 7, 10 or 13 metres with clear contact and at most 3 metres of vertical separation. [Confirmed hunts](../project/campaign/guard_hunt.gd) persist, but a [ground lane](../project/campaign/guard_lane.gd) insists on level support within 2 cm of its original height. Give one Korrel a walkable path to the last observed staircase. Have a second cover the far landing when it knows a connecting route. Permit investigation of a loud shot around a corner through open passages. Keep closed doors effective, prevent blind fire and leave a way to evade.
2. **Compare the same route twice.** Try a sprint and a deliberate fight with the same starting gear. Record time to regain sight after a climb, enemies in reach, incoming hits, water spent, refill stops and drinks. Repeat on the three difficulties. Count shots directed at the player separately from actual hits.
3. **Change one variable per trial.** First move a recovery drink into a side recess. Then compare the current tank with a 24-unit trial, doubling the cost of bombs and rockets to keep them at three and two shots. Keep the time to fill a tank constant. Separately try a three-point blaster hit against the same three-point Korrel. Check that the twin still wins against tougher opponents up close and that splash pays off against groups. Keep the pistol route open. No capacity, strength, supply or save changes are part of this commit.

## Linux checks

Godot 4.8 stable 6b1d9928d, Jolt, headless. These runs use rehearsed inputs. A guard counted as hunting has confirmed contact and is still awake. The nearby count at each [route checkpoint](../tests/midnight_nursery_run.gd) samples those hunters within 10 m of the eyes with an unobstructed ray through the level. It does not measure enemy weapon range or imply there are no incoming attacks.

| Pistol route | Time | Shots | Enemy attacks observed | Peak drowsiness | At exit |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nursery, Easy, key first | 68.17 s | 6 | 43 | 75% | 35% |
| Nursery, Medium, lever first | 48.42 s | 8 | 52 | 59% | 31% |
| Nursery, Medium, key first, stairs | 81.93 s | 8 | 96 | 80% | 16% |
| Nursery, Hard, lever first | 52.90 s | 11 | 113 | 76% | 0% |
| Nursery, Easy, secret and all four pearls | 140.10 s | 6 | 78 | 86% | 0% |
| Kiln Steps, Medium, west | 73.00 s | 31 | 22 | 85% | — |

The five Nursery runs soaked two guards each. Kiln Steps soaked twelve. The former Medium key-first sprint reached the drop at 82% and fell asleep on landing. The revised run takes the two west flights and passes the outside of the block. The Medium lever-first and Hard routes still take the drop.

[Landings](../tests/landings.gd) passed 40 checks. [Launcher jumps](../tests/rocket_jump.gd) passed 18, [swimming](../tests/swimming.gd) 20, [weapon capacity](../tests/balance.gd) 12 and [hero balance](../tests/hero_balance.gd) 16. The Lantern Vault exit descent passed a staged test of successive two-metre steps. Its separate [Medium star combat route](../tests/lantern_vault_routes.gd) missed the west gallery waypoint at (−46, 30) before the return crossing. The same test stopped at the identical position on the unmodified ZA-SP30 parent. A complete new combat run there remains open.

For a focused check after importing the project, run from the repository root.

~~~sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/landings.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/midnight_nursery_run.gd -- medium east
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/midnight_nursery_run.gd -- hard
~~~

Manual Mac mini M1 checks remain open for the feel of the landing, visibility of the hand motion and human combat difficulty. The automated routes establish feasibility only.
