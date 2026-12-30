# ZA-SP16 · Whispering Forks

**30 December 2026 · Underground Labyrinth 2-3 · Playable prototype**

Finish Rattleworks and press **Enter** to keep your bridge difficulty and equipment. To start with a fresh water pistol on Medium, open [whispering_forks_trial.tscn](../project/whispering_forks_trial.tscn) in Godot 4.8 and press **F6**. The separate [Amber Cut](ZA-SP15.md) tunnel is still available for Oorwurm practice.

## Reading the fork

Watch the first Oorwurm fold into the sand between the arches. Let the furrow commit, step across its path and turn back towards the mound. A shot at the buried creature just wastes water. Aim between the antennae when it emerges. The starting barrel is on the left, the pressure blaster and rotary gun on the right and the double barrel on the left.

Two [shell carvings](../project/levels/fork_carvings.gd) repeat on the wall below the bridge, above the doorways and at the key gallery. Their silhouettes distinguish the routes even in shadow.

- **Amber spiral.** Turn left beyond the first arch. An Oorwurm approaches down the ribbed tunnel while a Korrel covers the far end. The scaffold rises in two stages. Check the wall on the left before crossing the landing.
- **Blue scallop.** Pass under the high walk, dodge the rolling Beddezeiker and follow the bend to the right. Look up before entering the second stairwell. The last flight brings you out behind the key.
- **Third fork.** From the spiral doorway, turn right behind the pillar. The first pearl marks the secret. Follow the lower cuts beneath the key room and search the recess on the far side for the second pearl. The back stairs reach the scaffold from the opposite direction.
- **Homeward.** Take the key between the shells. The [Pearl Crown](../project/levels/pearl_crown.gd) opens, lifts the pearl and turns to face the key. Run beneath it, turn onto the crossing and descend to the gate. Another Oorwurm on the high walk punishes a straight sprint. The key alone is enough to leave.

## Layout and encounter

The [map](../project/levels/whispering_forks.gd) has **9,560.31 m²** of connected walking surface. The player capsule survey uses 0.25 m spacing with the gate closed, all crates intact and moving guards excluded. It counts overlapping floors separately. Six stairways connect the sand bed, 6 m landings and 12 m gallery. Two 2 m ledges lead down to the last 2 m drop. The shell turns on the gate clock and pauses with the game. It has no gameplay collision. The timber scenery, shell reliefs and sand material have no dependency on the solo score.

The [roster](../project/campaign/whispering_forks_guards.tscn) has **51 guards**. There are 18 Korrels, eight Zaandkiepers, seven Drulepuuls, five Zaandwuppers, five Oorwurms, four Druul apien and four Beddezeikers. Each main doorway has a pair of Korrels that share an alarm. Two Drulepuuls guard the rear stair together. The first Oorwurm has a clear lane. Subsequent burrows cross the tunnel, lower chambers and return bridge.

The [solo encounter](../project/campaign/whispering_forks_encounter.tscn) has 20 renewable barrels including the starting station, six finite vats with 12 units each, 19 loose waterpacks and five more inside 11 breakable crates. A refill by the rear staircase gives treasure hunters a chance to recover after fighting the paired guards.

## Automated Linux verification

The [route driver](../tests/whispering_forks_routes.gd) sends keyboard, mouse and trigger input through the live session. It knows the layout and tracks moving targets. All runs start with the standard pistol and use normal pickups and refills. Times measure simulated play with known routes and precise aim. The attack count records starts of visible enemy attacks, including burrows and rolls. Peak drowsiness omits hits absorbed by shells.

| Difficulty | Route | Time | Travel | Pistol shots | Attacks | Peak drowsiness | Water left |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy | Spiral | 120.8 s | 375.6 m | 48 | 17 | 0% | 9 |
| Easy | Scallop | 131.0 s | 374.1 m | 51 | 24 | 28% | 9 |
| Medium | Spiral | 127.9 s | 374.6 m | 66 | 22 | 0% | 7 |
| Medium | Scallop | 134.9 s | 372.6 m | 69 | 29 | 40% | 7 |
| Medium | Full sweep | 315.9 s | 928.2 m | 144 | 50 | 58% | 7 |
| Hard | Spiral | 130.2 s | 372.5 m | 72 | 26 | 28% | 8 |
| Hard | Scallop | 140.0 s | 374.4 m | 75 | 33 | 40% | 9 |

Each direct run put 24 guards to sleep. The full sweep crossed the lower passages, climbed the service stair, cleared the western scaffold, doubled back to the fork and approached the key from the east. It finished with **51 of 51 guards, both pearls and the secret**. Water fell to three units before the east refill. Direct runs finished with at least seven.

The first Medium spiral run drew 20 attacks and reached the gate without drowsiness. Moving three shields off the centre line and extending two Korrels’ sight lines gave the tunnel guard time to throw while the second Oorwurm was active. The revised route drew 22 attacks. A well-aimed Medium run still kept drowsiness at zero. The scallop route asked more of the player even though the distances and guard counts were close. A human playthrough is needed before adjusting either route again.

Verification used Godot 4.8 stable, Compatibility and Jolt on Linux. The scallop and full sweep checks used a temporary single-worker test copy to limit contention during capture. Campaign settings are unchanged. The gameplay clip shows selected sections of a Medium scallop run recorded during tuning. The route driver pauses at the key to show the crown turning. The still uses a separate camera in the same Godot scene.

The [120 floor and encounter checks](../tests/whispering_forks_floor.gd) cover both alerts, the six stairways, stacked routes, wall grips, burrow positions, supply access, the hidden fork, both pearls and the key. The exit blocked a keyless attempt and admitted a player with the key and all three scores at zero. Pausing stopped the shell partway through its turn. Resuming finished the animation facing the key.

The [112 progression checks](../tests/island_progress.gd) include Hard entry from 2-2 with the launcher selected, six water units and 50% drowsiness. Retry restored the entry gear. A disk resume and a separate replay preserved the active campaign. Completing 2-3 led to the temporary 2-4 encounter with the rotary gun selected, the pressure blaster and launcher retained, ten water units and 30% drowsiness. The third realm stayed locked. The save format, bridge slots and standalone gateway saves are unchanged.

### Reproduction

From the repository root with Godot 4.8 stable on the path, run the following focused checks. For the other direct routes, use `spiral` or `fan` with `easy`, `medium` or `hard`. Use `full medium` for the treasure circuit.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/whispering_forks_floor.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/whispering_forks_routes.gd -- spiral medium
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/island_progress.gd
```

## Manual Mac mini M1 check pending

Check the first furrow against the sunlit sand, the difference between the two shell shapes from the entrance and the turn towards the pearl after collecting the key. Try both climbs without route knowledge. Check whether the pressure in the west tunnel leaves enough time to read the incoming furrow, whether the lower loop rewards the detour and whether the exit is clear from the crossing. Check frame pacing on the high bridge with the full roster awake.

**Proposed ZA-SP17.** Build a single lamp gallery for the Kraolesketer. Test the flying silhouette in front of bright and dark walls, a brief hover, a committed dive and a pistol opening on all three difficulties before building Lantern Vault.
