# ZA-SP03 · Three bridges from Urk

**30 December 2026 · Playable opening and realm progression**

Press **F5** to start the [island run](../project/island_run.tscn). The player faces the sandcastle in Het Verdronken Land. Looking back reveals the white lighthouse, Dutch flag and row of fishing houses. The village facades close the playable shoreline. This is a fictional summer setting for the standalone game.

## The crossing

Three roads lead to wooden bridges. A sign, colour and one to three gold diamonds identify each choice. Each span is 26 metres long. Easy is on the left, Medium in the middle and Hard on the right. Hard has a 2.8 metre break in both deck and rails. Run and jump just before the red plank at the gap. Missing the jump returns the player to the Urk end without choosing a mode.

The first landing on the castle bank locks the difficulty for that run. Turning back before reaching the bank is allowed. Crossing a second bridge later has no effect. Pause shows the selection. The former mouse and arrow selectors and the process-wide preference have been removed. The separate Sun Gate scene opens on Medium.

The [walking session](../project/campaign/approach.gd) observes the motor's position and contact with the ground. The [shared level](../project/levels/three_bridges.gd) owns the bridge dimensions, collision and scenery. The campaign owns the decision and supplies it to every encounter before the roster starts. Sun Gate uses the existing patrol profiles. In the temporary courtyard encounters, difficulty adjusts recovery between attacks while keeping the same warning duration.

## Inside the castle

The roads meet before a sliding double door. Its **E** symbol lights up in reach. The practice court has three reactive discs and a renewable barrel. Fire, approach the splashes, watch the animated gun dip and press **E** when the nozzle is in the water. Practice is optional. It cannot cost the player water on starting a realm. There are no enemies along the approach or in the courtyard.

Four walkable halls carry different colours and emblems. A padlock marks a closed door. An open arch with a gold keystone marks the next playable realm. A check marks a cleared realm. On a new run only the sun portal opens, leading to Sun Gate. There is no key or firing requirement in the courtyard.

| Completed | Newly accessible hall | First level |
| --- | --- | --- |
| None | Sand Kingdom | 1-1 |
| 1-5 | Underground Labyrinth | 2-1 |
| 2-5 | Sunken World | 3-1 |
| 3-5 | Kingdom of Dreams | 4-1 |

Press **Enter** on a successful scorecard to continue. After a fifth exit, this returns the player to the practice court facing the halls. **H** from pause, defeat or a scorecard also returns to the court without granting any unearned progress. The active door resumes the next required level. A cleared door offers a fresh replay of its first level.

## Checkpoints and scope

The [realm sequence](../project/campaign/realm_sequence.gd) handles ordered exits, entry gear, retry, replay and saving for both the original gateway trial and the island. Each bridge has a distinct adventure ID and content revision. Completing a required level saves that bridge's campaign. After relaunch, cross the same bridge to resume. Taking another bridge opens a separate campaign. If a checkpoint cannot load, entry stays blocked and **T** retries. The original gateway trial retains its own ID, revision and files.

Only 1-1 is a full-size map prototype. The remaining nineteen slots use earlier test rooms to exercise the route. There is no finished boss fight yet. Keep these prototype checkpoints separate from final campaign content. Translation support and historical projects are unchanged.

The island and practice court currently form one unscored introduction. The earlier 21-stage plan counted the island as a separate scored level with an 8,000 m² floor target. This compact crossing does not fulfil that target. Keep island scoring open for a design decision. I recommend retaining a short, safe introduction so that reaching the first fight never requires a long empty walk.

## Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, 60 physics ticks per second.

- [Input runs](../tests/island_walk.gd) crossed each bridge, opened the door, hit three targets, refilled from 9 to 12 and entered Sun Gate with the corresponding setting. The Hard check first ran off the broken bridge without jumping, recovered and then jumped successfully.
- [Progression](../tests/island_progress.gd) passed 21 checks using staged positions and temporary save IDs. These include a second crossing, all three closed doors, pause and retry, the second hall staying closed after 1-4, the 1-5 return, entry to 2-1, a separate Easy run and restoring Hard.
- The original gateway checks passed 37/37 and checkpoint validation passed 23/23. The focused patrol checks passed 10/10. All three separate Sun Gate starter-pistol routes reached 16/16, 1/1 and 2/2.
- The silent 39.7-second Hard recording shows a clean jump. Godot Compatibility rendered it on Linux at 960 × 540, 24 fps with reduced shadows and MSAA disabled in the capture copy. The project retains its normal display settings.

From the repository root, run one of the following checks.

```sh
godot --headless --path project --fixed-fps 24 --script ../tests/island_walk.gd -- hard miss
godot --headless --path project --fixed-fps 60 --script ../tests/island_progress.gd
```

**Manual Mac mini M1 review remains open.** Check if a new player recognises the three choices, realises when the choice becomes permanent, sees the gap early enough, discovers recharging without advice and recognises the newly opened hall. Check frame pacing when turning from the castle to the village.

**Proposed ZA-SP04.** Build a single Drulepuul prototype for Bucket Bazaar. Establish its silhouette, movement, warning, attack, weakness and a fair starter-pistol response in a small encounter before building 1-2.
