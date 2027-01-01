# ZA-SP29 · Quilt Gardens, switches and pursuit

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

The island campaign now has sixteen full-size realm maps. Finish Crown Reef, return to the fourth hall and enter Quilt Gardens with a fresh pistol. For a direct Medium start, open [quilt_gardens_trial.tscn](../project/quilt_gardens_trial.tscn) and press **F6**. The last four slots still use temporary encounters. No save format, difficulty selection or original gateway trial checkpoint changed.

## Reading the garden

At the starting line, look left for the moon above the high terrace and right for the star above the lotus beds. Pick either. The two paths cross at different heights. A sky bridge connects the controls and a low seam under the terrace conceals one of the four pearls. The loom stands between the two towers at the north end.

Face the red handle and press **E**. The handle moves, its medallion turns turquoise and the corresponding symbol on the loom lights up. The objective now names the other landmark. Both levers stay set. Walk through the loom, take the key under the crescent and find the east garden arch beyond the tower. See the [map and floor survey](ZA-SP29-garden.md).

Six Pinnevoegels each protect a veteran Korrel. A butterfly can dry a damp partner. Shooting the butterfly first makes a long exchange less expensive. The bridge exposes both approaches to incoming sand. The beds, the pillars and the lower crossing offer cover. Some recovery drinks sit just off the direct route. A player running straight between objectives can pass them by.

## Changes across the earlier maps

The first optional control introduces the red handle without blocking progress. Later switches replace some keys, operate machinery or combine with an existing key. No switch has a countdown. A closed exit can be inspected before finding its release, and optional pickups never gate progress. The [six new exit locations](ZA-SP29-exits.md) retain their landmarks and existing machinery. The other nine levels use the following controls.

| Level | What changed |
| --- | --- |
| 1-1 Sun Gate | Try the lever near the approach for a waterpack. Both coloured locks stay. |
| 1-3 Kiln Steps | A single handle on the kiln terrace replaces the key. |
| 1-5 Sandglass | Take the dial key and pull the lever below the starting gallery. |
| 2-1 Chalk Shaft | Press the pump button for a coral shell. |
| 2-3 Whispering Forks | Choose double damage on the west fork or a gold shell on the east. The exit stays open whichever branch you take. |
| 2-4 Lantern Vault | Press both lamp buttons in either order to open the beacon. No key required. |
| 2-5 Ommelebommele Stien | The overlook lever releases double damage. Choose when to use it against Skallebieter. |
| 3-2 Shell Breakwater | Find the submerged key and work the lever just beyond it. Both fit in one dive. |
| 3-4 Funnel Court | The pump and sluice levers work with the rotor key. Both control stations are on the return route. |

The same **E** input operates a nearby visible control or refills a dipped gun. The prompt appears only within reach while facing a usable control. The interaction also works underwater. A lever cannot be used through cover. Switches, gate state and the optional rewards reset for each attempt.

## Pursuit

[Confirmed sightings](ZA-SP29-hunt.md) now last for the attempt. A guard can call nearby allies before the first shot. Reports give a location to investigate and do not cascade around the map. A guard that sees the player itself keeps searching, even on Easy. Cover hides subsequent movement. Hard increases running speed, search area and the distance over which an ally can answer. A pursuer still needs a traversable surface on its own storey. This round does not add whole-map navigation across stairs.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, fixed physics steps. The [Quilt Gardens runs](../tests/quilt_gardens_run.gd) used keyboard and mouse events from spawn through the actual exit, with live enemies and only the basic pistol. These are rehearsed routes with known destinations. They omit the pearls and secret. The attack count records observed transitions to visible sand attacks, including attacks that miss.

| Difficulty | Guards | First lever | Distance | Time | Shots | Attacks | Peak drowsiness | Kills |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy | 46 | Moon | 289.5 m | 54.92 s | 6 | 45 | 10% | 2 |
| Medium | 52 | Moon | 289.0 m | 55.93 s | 8 | 84 | 64% | 2 |
| Hard | 58 | Star | 312.1 m | 58.35 s | 6 | 166 | 96% | 1 |

The first Medium route crossed several recovery items automatically and reached the exit at zero drowsiness. After spacing them out, that line failed near the loom. A detour to the drink below the eastern beds and a diagonal approach finished at 36%. On Hard, approaching from the side succeeded where the direct approach failed. Most opponents can still be evaded. Human tests should establish whether this rewards good movement or lets players bypass too many encounters. No compulsory kill count was added.

Other focused checks passed.

- The [floor survey](../tests/quilt_gardens_floor.gd) measured 8,947 m² before the loom opened and 10,941.5 m² after it opened. Its 95 checks include the crawl, all pearls, weapons, nine crates and 23 refill positions.
- [Loom controls](../tests/loom_controls.gd) passed 12 checks including cover, facing, pausing mid-pull, reverse order, key gating and reset. The [five dispensers](../tests/lever_rewards.gd) passed 53 checks.
- Continuous Easy pistol runs finished Kiln Steps west in 71.8 seconds, Sandglass bridge in 98.1, Lantern Vault stars in 128.5, Shell Breakwater low in 159.9 and Funnel Court high in 147.8. The [dive](../tests/swimming.gd) confirmed the key alone leaves the gate shut and a single breath covers the lever and return.
- Six individual floor tests and six [staged final approaches](../tests/exit_paths.gd) passed for the moved gates. Those approaches begin at the last junction after a staged key pickup. The five other required-control maps also passed their individual floor checks.
- [Roster clearance](../tests/difficulty_rosters.gd) passed on all 48 level and difficulty combinations. Six [pursuit and cooperation suites](ZA-SP29-hunt.md) passed 163 checks.
- [Island progression](../tests/island_progress.gd) passed 260 checks including a fresh fourth-world loadout, save to 4-2 and replay isolation. This test stages objective interactions. It is separate from continuous combat testing.

After Godot imports the project, repeat a route from the repository root with the following command. Substitute `easy` or `hard` to select another setting.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/quilt_gardens_run.gd -- medium
```

## Manual checks and next round

Linux Compatibility preview frames used software rendering. Mac mini M1 checks remain open for frame pacing during persistent searches, discovering exits without prior directions, underwater visibility and the time available to operate a switch under fire. Full combat replays of the six rerouted maps and a complete four-pearl combat sweep remain outstanding.

**Proposed ZA-SP30 · Midnight Nursery (4-2).** Build one vertical level around giant bunk beds. Let the player lower a bed-rail shortcut from the upper bunk and discover the exit on the opposite side of the room. Keep one optional toy chest route. Test how moving guards pressure the climb before adding another type of lock.
