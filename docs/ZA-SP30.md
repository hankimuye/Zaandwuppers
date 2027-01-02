# ZA-SP30 · Midnight Nursery

**2 January 2027 · Kingdom of Dreams · 4-2**

[ZA-SP30.1](ZA-SP30.1.md) adds a cost to long drops. The original measurements below predate that change. The new Medium key-first run returns by the west stairs.

Midnight Nursery is the seventeenth full-size realm map. Complete Quilt Gardens in the island campaign and continue with the same character, gear and difficulty. For a fresh Medium run, open [midnight_nursery_trial.tscn](../project/midnight_nursery_trial.tscn) in Godot 4.8 and press **F6**.

## The two bunks

The rocking horse stands between two staircases. Red leads to the west bunk and blue to the east. A lower walk joins the beds six metres above the floor. From either side, climb again to reach the upper mattresses at twelve metres. The top bunks overlook the ship and the two rear stairways.

Find the star lever on the west bunk and the key on the east bunk. Either can come first. Face the lever and press **E**. Both halves of the bed rail swing down, making a sixteen-metre bridge. They stay down for the rest of the attempt. The lower walk and both stairways remain usable if you miss the crossing. Once you have the key and the lever, look for the illuminated exit arch beyond the ship, at the west end of the far wall.

Six Zaandkiepers can lob sand from different heights. Eight Zaandwuppers can leap into the open lanes. Five Kraolesketers dive from above. Four Pinnevoegels guard veteran Korrels. The other Korrels cover the approach, the crossings and the route around the ship. The 53 guards on Easy become 59 on Medium and 65 on Hard. The first shot is optional. The player can study the room from the starting line.

### Treasure

- Look under the east bunk for a brass latch. Hold **C** and crawl through the lit opening, then back out. The chest contains a pearl, a gold shell and a waterpack.
- Check the east footboard on the middle level and the west canopy on the top level.
- The fourth pearl is behind the toy ship. There is also cover and a drink on that side of the hull.

## How it fits together

The [level](../project/levels/midnight_nursery.gd) owns the fixed floor, stairs, lower crossing, staging around the exit and collision for the props. The [carved toys](../project/levels/nursery_toys.gd), [gallery and mobile](../project/levels/nursery_sky.gd) and [floor and quilts](../project/levels/nursery_floor.gdshader) use Godot meshes, instancing and a Compatibility shader. The mobile moves as scenery and continues to sway in the pause menu.

The [encounter](../project/campaign/midnight_nursery_encounter.tscn) supplies the folding rail, lever, key and pickups. The [roster](../project/campaign/midnight_nursery_guards.tscn) supplies the patrols. The [objective](../project/campaign/nursery_objective.gd) uses the existing two-condition exit and advances the [hinges](../project/levels/bed_rail.gd) on active simulation ticks. The crossing takes 1.15 seconds to settle. Both approaches stay blocked until the two halves meet. Walking across an open exit remains the only completion event. Retry restores the two upright rails and resets the level pickups. All three floors stay connected without the solo shortcut.

The HUD fits the longer standalone title beside the objective symbol. The campaign uses its usual 4-2 label. No changes were made to checkpoint formats, the older gateway trial or the historical projects.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt. Each run below uses keyboard and mouse events from the spawn point through the exit. All five finished with the starter pistol. The route choice and timing were scripted. Attack counts are observed sand attack starts, including misses.

| Run | Guards | Distance | Time | Shots | Attacks | Peak drowsiness |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy, key first | 53 | 351.7 m | 68.17 s | 6 | 43 | 40% |
| Medium, lever first | 59 | 259.6 m | 48.42 s | 8 | 52 | 28% |
| Medium, key first | 59 | 351.2 m | 69.15 s | 8 | 73 | 82% |
| Hard, lever first, behind ship | 65 | 255.5 m | 52.90 s | 11 | 113 | 76% |
| Easy, all treasure | 53 | 669.1 m | 140.10 s | 6 | 78 | 86% |

On Medium the shortcut saved 91.6 metres and 20.73 seconds compared with the tested key-first route. On Hard the direct approach to the ship failed under pursuit. The successful run detoured for a shield and a drink, then went around the back of the hull. The [treasure run](../tests/nursery_treasure.gd) entered and left the chest by crawling, used both bridges, scored one secret and all four pearls and reached the exit. Each run put only the opening pair to sleep. These results establish that the pistol is sufficient and that many encounters can still be bypassed. They do not measure first-time discovery, a full enemy clear or human difficulty.

| Focused suite | Result |
| --- | --- |
| [Floor and pickups](../tests/midnight_nursery_floor.gd) | 117 checks. At 0.25 m sampling, 13,740.00 m² connected with rails raised and 13,823.88 m² with the bridge down. All six flights, three heights, the crawl, four pearls, five gun pickups, ten breakable crates and 27 refill sites passed. The crawl is excluded from both standing areas. |
| [Bed rail](../tests/bed_rail.gd) | 31 checks. Includes early blocking, pausing in motion, handrail and deck collision, repeated use, the lower crossing and chest lid. |
| [Difficulty rosters](../tests/difficulty_rosters.gd) | All 51 combinations passed across 17 maps. |
| [Island progression](../tests/island_progress.gd) | 283 checks. Includes entry with Quilt Gardens gear, key first, lever first, defeat and retry, disk resume, saving 4-2, replay isolation and resuming 4-3 with both weapons. These checks stage the interactions. |

After importing the project, repeat the [live route](../tests/midnight_nursery_run.gd) from the repository root. Omit `east` for the lever-first route. Substitute `hard` for `medium` to follow the longer side of the ship on the lever-first route.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/midnight_nursery_run.gd -- medium east
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/nursery_treasure.gd
```

## Manual checks and next round

Linux screenshots and the silent Medium preview use Compatibility software rendering. On a Mac mini M1, check frame pacing under the mobile, the legibility of the two objectives from the floor, how easy it is to miss the chest and whether the shortcut offers too easy an escape. Enemy pursuit still has the same-storey limitations documented in [ZA-SP29](ZA-SP29-hunt.md).

**Proposed ZA-SP31 · Lost Slippers (4-3).** Match slipper arches across two floors, with a different shape as well as a colour for each pair. A player can lure rolling Beddezeikers across a shell bearer's line of attack. Let the unmatched slipper lead to optional treasure. Test both orders and the handoff to 4-4. The remaining three slots still use temporary encounters.
