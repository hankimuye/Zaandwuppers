# ZA-SP19 · Ommelebommele Stien

**30 December 2026 · Underground Labyrinth 2-5 · Playable prototype**

Finish Lantern Vault and press **Enter** to start the finale with your current equipment. Alternatively, open [stien_trial.tscn](../project/stien_trial.tscn) in Godot 4.8 and press **F6** to start fresh on Medium. Only the island campaign unlocks the next hall.

## From the tunnel to the stone

The first Beddezeiker has a clear run down the rails. Step sideways as it rolls, turn and catch it belly up. The pressure blaster and rocket launcher are to the left of the rails, the rotary gun to the right. Watch the wall above the bend. At the mouth of the tunnel a Kraolesketer dives between the player and the stone.

- **Copper stairs.** Turn left past the paired Korrels. A burrowing Oorwurm covers the first climb and a Druul apien throws from the wall. Change direction on the landing and look up before reaching the high walk. Past the second moth, follow the outer edge round to the descending flight.
- **Turquoise cut.** Turn right and stay low. The path bends between the rock faces, passes a climbing guard and leads through a covered gallery. Leave space to dodge the Beddezeiker patrolling the foot of the long staircase. Watch for a second firing angle as you reach the key platform.
- **Treasure.** Walk past the foot of the western stairs on the side nearest the stone. Look under the high walk for the first pearl. Wind through the lower passages and look for a smaller version of the scallop on the front of the plinth. The [carved cradle](../project/levels/stien_cradle.gd) inside marks the secret and holds the second pearl. The lower passage also leads back to the eastern court.
- **Exit.** Both routes reach the key between the hanging lamps. Collecting it lights the wave inlays and raises eight blue breakers around the [stone](../project/levels/stien_stone.gd). Face the surf and take the central ramp down into the plinth. A Korrel and a leaping Zaandwupper defend the gate. Neither the treasure nor a particular number of soaked guards is required.

## Structure

The [map](../project/levels/stien.gd) has **9,187.44 m²** of connected floor. The survey measures standing player clearance on a 0.25 m grid with the gate shut and crates intact, excludes moving guards and counts stacked paths separately. Five flights connect the sand bed, the 6 m overlook and the 12 m walk. Walls separate the exit ramp from the lower passages. Players can retreat up the ramp for supplies.

The granite, basin and surf use three opaque meshes and one 256 × 256 grain texture. The stone has a fixed collision volume. The moving water is decorative and cannot refill a gun. The gate clock drives the 1.74 s rise and the continuing spray. Collecting the key starts the tide and pausing stops it. The [encounter](../project/campaign/stien_encounter.tscn) and [roster](../project/campaign/stien_guards.tscn) remain separate from geometry. The objective accepts the secret's display name from the encounter, with the previous name as its default.

There are **73 guards** across eight species. The level has 22 Korrels, 13 Zaandkiepers, ten Drulepuuls, seven Zaandwuppers, seven Druul apien, five Beddezeikers, five Oorwurms and four Kraolesketers. The guards at each fork share an alarm. Two Drulepuuls in the lower passage also alert one another.

There are 27 renewable barrels including the starting station, seven vats with 12 units apiece, 26 loose waterpacks and eight more inside 14 breakable crates. The side passage offers double damage on the way into the cradle recess.

## Automated Linux verification

Godot 4.8 stable, Compatibility renderer and Jolt. The [route driver](../tests/stien_routes.gd) sends movement, aim, trigger and refill input through a live session. It knows the route and tracks heads. Each run starts with a fresh basic pistol. The table reports simulated time, starts of visible enemy attacks and water including reserve. Drowsiness excludes hits absorbed by shells.

| Difficulty | Route | Time | Travel | Pistol shots | Attacks | Peak drowsiness | Water left |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy | West | 138.5 s | 339.8 m | 70 | 24 | 28% | 12 |
| Easy | East | 148.9 s | 344.4 m | 78 | 29 | 28% | 9 |
| Medium | West | 146.4 s | 336.2 m | 93 | 30 | 12% | 9 |
| Medium | East | 150.9 s | 335.0 m | 100 | 31 | 58% | 9 |
| Medium | Full sweep | 376.5 s | 982.8 m | 208 | 80 | 76% | 12 |
| Hard | West | 156.2 s | 337.3 m | 102 | 39 | 64% | 9 |
| Hard | East | 168.5 s | 355.3 m | 107 | 54 | 88% | 12 |

The western runs soaked 32 guards, the eastern runs 33. On Medium the two routes were within two metres of each other. Most of the eastern spike in drowsiness came just after climbing out of the cut. On Hard, the first attempt pushed on at 76% drowsiness and fell asleep before the key. Breaking off to collect the existing drink by the far wall made the difference. The successful attempt still peaked at 88%. The guard timings stayed the same.

The full Medium run climbed the west walk, doubled back through the lower passages, found both pearls and the secret, then took the eastern route to the key. It finished with **73 of 73 guards asleep**. In the first sweep the player fought a wall climber while a Korrel threw at close range, then met the next moth and keeper together. Taking the Korrel first and engaging the keeper from farther back made the crossing survivable. Earlier tuning moved a barrel out of a Beddezeiker's lane and placed two extra recovery items in the lower cut.

The [137 layout checks](../tests/stien_floor.gd) include both shared alarms, five stairways, three overlapping floors, all seven climbing lanes, ground clearance at the moth orbits, the passage to the cradle, supplies, the gate and the pause behaviour of the surf. The closed gate blocked the player. With the key it admitted a player with all three optional scores at zero. The secret and both pearls registered separately.

The [143 campaign checks](../tests/island_progress.gd) include entering 2-5 on Hard with the previous level's weapons, the rocket launcher selected, eight water units and 36% drowsiness. Retry and disk resume preserved the entry state. Returning to the courtyard before the exit left the third door shut. Completing 2-5 opened the Sunken World and left the fourth hall locked. Replay preserved the checkpoint. The third hall led to a temporary 3-1 encounter on Hard with a full pistol, no reserve or shield and zero drowsiness, including after relaunch. The save format, bridge slots and original gateway saves are unchanged.

A temporary single-worker copy reduced contention while recording. The silent gameplay clip shows sections of a Medium western run during tuning, including a look up at the rising surf. The final scallop reliefs and lower passage supply adjustments are visible in the project. The stills use separate cameras in the final Godot scene. The overview shows the tide running.

### Repeat a focused check

Run from the repository root after importing the project in Godot 4.8.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/stien_floor.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/stien_routes.gd -- west medium
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/island_progress.gd
```

Use `west` or `east` with `easy`, `medium` or `hard`. Use `full medium` for the treasure sweep.

## Outstanding manual Mac mini M1 checks

Check the reveal from the tunnel, the stair turn under fire, the sight line to the drink on the eastern approach and the shell clue. Try the return ramp with an empty tank. Assess first-time pacing, aiming without route knowledge, frame times around the spray and the courtyard transition on the reference Mac.

## Next round

ZA-SP20 · Mogge. Introduce the small flying opponent in a standalone reed-lined arena. Test a low dart, a readable warning before the nip and a brief opening for the pistol. Check all three difficulties before placing it in Reed Locks, 3-1.
