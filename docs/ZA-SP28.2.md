# ZA-SP28.2 · M1 playtest follow-up

**1 January 2027 · Single-player combat and routes**

The owner reported smooth play on a Mac M1 with the previous build. Hard felt too forgiving, Korrels looked too large and weapon 3 sent its jets in different directions. This round changes the fifteen full-size levels, with new route designs in two of them. The five temporary fourth-world encounters, bridge lock, checkpoint format and translation work stay separate.

## A pursuit you can break

A patrolling Korrel can now leave its beat, close the gap, circle within throwing distance and jump across the player's line of fire. Its model, movement capsule and water hit zones are 20% smaller in each dimension. Watch for the crouch. The leap and throw still commit to a direction.

| Setting | Easy | Medium | Hard |
| --- | ---: | ---: | ---: |
| Korrel chase speed | 2.05 m/s | 3.75 m/s | 5.75 m/s |
| Preferred throwing distance | 6.4 m | 4.8 m | 3.6 m |
| Time to search after losing sight | 1.4 s | 4 s | 8 s |
| Extra sight range after contact | 2 m | 6 m | 12 m |
| Korrel lead on sideways motion | 0% | 25% | 91% |
| Pistol body hits, plain patrol / copper veteran | 2 / 3 | 3 / 5 | 4 / 6 |
| Sun Gate guards | 16 | 18 | 21 |
| Guards across the 15 maps | 778 | 820 | 877 |

A guard remembers where it last saw the player. Local calls still bring help. A hidden player can double back without moving the remembered point. Ground enemies try a step around an obstruction and check for supporting floor. They pursue locally on their own storey. This does not yet solve paths across staircases or through a maze. Flyers, climbers, chargers and ranged specialists keep their individual attack and movement constraints.

Easy retains the original placements. Medium adds 42 patrolling Korrels, and Hard keeps them and adds another 57. Some join existing squads. Only guards in this attempt count for the score. Existing species-specific soak thresholds and recovery rules still apply. The bridge sets difficulty for the whole run.

## Weapon 3

The old double barrel sampled outward angles before checking the centre. Both nozzles now aim at the surface under the crosshair, up to 6 m. A pillar beside the gun can still intercept one jet. A burst costs three water units, delivers two body points per clear jet and takes 0.65 s to recover. In the yard, aim directly at a guard, then turn to fire on its neighbour.

## Three ways to reach an exit

All fifteen maps have a starting inlay and a persistent exit sign. Two maps exercise new layouts.

- **[Sun Gate 1-1](../project/sun_gate_trial.tscn)** has 9,594 m² of connected floor. Turn around at the start to see the locked blue exit B under the mill. Take either staircase to round gold key A at the sun. Follow the high walk towards the mill. Drop into the starting court and look back under the bridge. Door A has opened onto the chamber with the blue diamond key B. Take B and return to the mill. Letters, colours and shapes distinguish the locks. The entrance, chamber and mill received new recessed windows, mosaic strips, brass trim and lanterns in one static MultiMesh with no extra lights, shadows or collision.
- **[Whispering Forks 2-3](../project/whispering_forks_trial.tscn)** has 9,231 m² of connected floor. The gate opens immediately. Pick either shell-marked ascent, cross the 12 m high pearl bridge and descend to the exit. The former low bypass is closed.
- The other thirteen levels retain a single key. Keep choosing locks for the route each level needs.

## Automated Linux checks

Godot 4.8 stable 6b1d9928d, Compatibility, Jolt. The [Sun Gate driver](../tests/sun_gate_run.gd) used player inputs from the entrance through both locks to the exit. Each full route collected both pearls, found the secret and soaked all active guards with the basic pistol. The routes differ to deal with the extra patrols. Timings are simulated play time.

| Full clear | Time | Distance | Pistol shots | Enemy throws | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy | 141.7 s | 599 m | 33 | 9 | 24% | 6 |
| Medium | 154.6 s | 641 m | 46 | 14 | 48% | 3 |
| Hard | 178.2 s | 722 m | 53 | 20 | 84% | 8 |

On shorter west routes, seven guards fell on each setting. Easy, Medium and Hard produced 4, 10 and 21 throws and peaked at 24%, 48% and 96% drowsiness respectively. The first Hard attempt fell asleep before the stairs. Clearing the second guard before breaking the supply crate helped. A Hard sprint still reached the exit without firing in 43.8 seconds, drawing 37 throws and peaking at 96%. Keep this escape possible while checking how reliably a human can repeat it. No compulsory kill count was added.

Other focused checks passed.

- [Pursuit](../tests/pursuit.gd) passed 22 checks. A Hard Korrel hit a steady sideways walk in [attack variation](../tests/attack_variation.gd) and missed a reversal after release.
- [Roster checks](../tests/difficulty_rosters.gd) verified increasing populations and correct scores on all 45 map and difficulty combinations. The optional patrols were sampled every 25 cm or less for clear space, level ground and supplies.
- [Weapon tests](../tests/jet_targets.gd) placed both impacts within 2 mm of aim at 0.85 m and 5.9 m. Close cover, the shell bearer, headshots, the mixed encounter and Bucket Lane also passed.
- [Sun Gate](../tests/sun_gate.gd) passed 20 floor and lock checks. [Whispering Forks](../tests/whispering_forks_floor.gd) passed 119 checks. Its Easy spiral route reached the exit under fire in 122.9 s with 48 pistol shots and 30% peak drowsiness. [Island progression](../tests/island_progress.gd) passed 227 checks including Hard resume at 4-1.
- The editor import passed. The preview uses Linux Compatibility rendering and includes staged cuts between locks. Older full-clear scripts on the other maps still need review against the new patrols. These checks do not establish human difficulty or Mac frame pacing.

## Mac playtest and next round

Pull main, run the island with **F5** and use the Hard bridge for a fresh run or resume an existing Hard campaign. Try drawing the first pair to the starting line, breaking sight and reversing after release. Check whether the opening sightline still reads at speed, whether both doors are easy to recognise and whether weapon 3 hits where expected. For a fresh Medium comparison without saves, run Sun Gate with **F6**. The M1 retest of this build is pending.

Next planned round is **ZA-SP29 · Quilt Gardens**. Give the first Kingdom of Dreams map its own route, place the Pinnevoegel pairing and check all three difficulty rosters from the start.
