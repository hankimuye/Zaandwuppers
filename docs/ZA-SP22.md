# ZA-SP22 · Inkeldekinkeldekoria

**31 December 2026 · Sunken World enemy trial · Shell Jetty**

Open [inkel_trial.tscn](../project/inkel_trial.tscn) in Godot 4.8 and press **F6**. The standalone trial starts on Medium with a basic pistol. Reed Locks remains the eleventh full-scale realm map. Campaign 3-2 still uses its temporary encounter. Bridge difficulty, checkpoints, translations and the original gateway trial are unchanged.

## The fight

The first bearer scuttles across the court behind a ribbed scallop. A frontal jet kicks the shell back and throws a ring of droplets. Watch for the eyes folding down and an amber flash running up the ribs. The bearer has committed to a straight rush. A walking sidestep leaves room to turn and fire into the soft sand between its eyestalks.

A direct bash costs one shield charge or **26 percentage points of drowsiness**. After a successful hit the bearer keeps the shell up. After a miss it plants the shell in front of itself, exposing its face. It starts to turn as it lifts the shell. Keep walking around it or save water for the next opening.

Beyond the arch, the second bearer takes the side opposite its Korrel partner when it can see the partner. A blocked jet can call the Korrel. A hit on the Korrel can bring the bearer out of patrol. Cover breaks sight and neither response broadcasts another alarm. These reactions work with the sound off.

The [jetty](../project/levels/shell_jetty.gd) has two open courts with passages on both sides of the arch. Refill at the barrels beside the arch. A coral shell is on the left of the first court. The key hangs below the giant scallop. Look near the far western rail for one pearl and in the eastern arcade for the other. The gate behind the start needs only the key.

## Tuning

| Difficulty | Soak points | Clean pistol headshots | Warning | Rush speed | Shell fully down after miss |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 9 | 5 | 0.85 s | 8 m/s | 1.32 s |
| Medium | 12 | 6 | 0.65 s | 10 m/s | 1.08 s |
| Hard | 15 | 8 | 0.48 s | 12.5 m/s | 0.72 s |

The opening has a 0.21 s lowering movement and a 0.30 s lift in addition to the time shown. Attack and animation use the encounter clock. A wall, another body or the end of the floor can stop the rush. The [view](../project/campaign/inkel_view.gd) animates the legs, eyestalks, claws, hit reactions and sleep. The [sculpt](../project/campaign/inkel_sculpt.gd) supplies both the thirteen ribs and points for a convex water target. The rim approximates the scalloped outline. The projecting eyes and legs are decorative. The sand head takes double jet damage and the body takes normal damage.

Each barrel of a double shot follows its own path. At the edge of the shield one stream can glance off while the other hits the head. Explosive water on the shield cannot soak the bearer directly. For a nearby burst, protection depends on the path from the burst to the body. A well-placed shot behind the bearer works. No changes were made to weapon damage or water costs.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt physics and the Compatibility renderer. The [live runs](../tests/inkel_run.gd) send keyboard and mouse events, use a fresh basic pistol, dodge at walking speed, refill twice and complete with 3/3 guards asleep, 1/1 secret and 2/2 pearls. The driver knows the map and tracks heads. Attack counts are starts of visible attacks. Drowsiness excludes hits absorbed by shields.

| Difficulty | Simulated time | Travel | Shots | Attacks | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy | 33.8 s | 95.9 m | 14 | 4 | 0% | 10 |
| Medium | 33.8 s | 95.5 m | 17 | 5 | 12% | 9 |
| Hard | 35.6 s | 111.0 m | 21 | 7 | 24% | 9 |

**Hard comparison.** Initially the player could stop after a single sidestep and land eight consecutive headshots. The recovery turn now begins during the lift. The Hard opening was shortened from 0.83 to 0.72 seconds and turning speed increased from 2.95 to 3.35 radians per second. Repeating the stationary burst left the bearer awake at 12/15 soak. It blocked the remaining shots and landed a second rush for 26% drowsiness. Continuing to circle in the open court allowed all eight headshots. At the narrow arch the player used two dodges in opposite directions and split the shots across the two openings.

**Sprint test.** On Medium, a player who knew the route completed the trial in 12.8 seconds without firing, taking damage or collecting optional items. Six attacks started. The open practice courts leave a clear sprint along either side of the centre line. Check for the same shortcut when laying out the campaign level.

- [47 behaviour checks](../tests/inkel.gd) cover all three warning times, lateral steps, fixed heading, openings, contact, pause, shield use, cover, sleep, two-way alarms and partner movement. In one staged approach the attackers were 23.6° apart as seen by the player.
- [29 water checks](../tests/inkel_water.gd) include two split double-barrel hits from opposite angles, boosted jets, bombs and rockets. A burst on a Korrel standing in front initially bypassed the shield. The local shield query now looks past other water targets. The same test soaks the Korrel and leaves the bearer dry.
- Existing focused checks passed for [double barrels](../tests/twin.gd) (13), [splash](../tests/splash.gd) (24), [rockets](../tests/rockets.gd) (12) and [Beddezeiker](../tests/beddezeiker.gd) (36).

The silent Medium recording follows the whole run. The shorter Hard comparison shows stopping, circling and the fight at the arch. The recordings used Linux software rendering at 960 × 540 and 20 fps, reduced shadows and antialiasing and the same 60 Hz simulation. The separate in-engine portrait uses a close camera.

### Repeat a focused check

After importing in Godot 4.8, run from the repository root.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/inkel.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/inkel_water.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/inkel_run.gd -- hard
```

Use `easy`, `medium` or `hard` for full runs. Use `hard stop` for the counterattack or `medium key` for the sprint.

## Outstanding manual Mac mini M1 checks

Check whether the first player understands the deflection and the amber flash without instruction. Judge the turn with ordinary mouse aim, the approach of the second guard and readability against the bright paving. Check frame pacing, rim shimmer and hit effects at the reference resolution. Human balance and Mac performance remain open.

## Proposed next round

**ZA-SP23 · Shell Breakwater, 3-2.** Build the full-size level with a high path along the sea wall and a low path around its buttresses. Put the first mixed patrol at a bend with space to circle or retreat. Test the fast path as well as both pistol routes. Keep the key sufficient to finish. Check entry from Reed Locks and a saved handoff to 3-3.
