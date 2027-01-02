# ZA-SP30.2 · Intelligent pursuit and interception

**2 January 2027 · Single player · Midnight Nursery (4-2)**

On Hard, the runner reached the upper bridge with three Korrels coming up from the ground floor. Pendulum was moving into position at the other end. Stopping in the open put the runner to sleep in 2.43 seconds. In the previous build the runner survived the same three-second stop at 94% drowsiness.

This pilot changes how patrolling Korrels use the level. It holds the ZA-SP30.1 roster, weapons, tank, supplies, movement speeds, attack timings and landing rules fixed. Other maps and enemy species keep their existing behaviour. No new save fields or multiplayer rules.

## What the guards know

* A confirmed hunter remembers the player for the attempt. A sighting on a stair lets it predict the next landing. If the player doubles back unseen, the hunter can be wrong. It finishes a throw before setting off and checks sight again before attacking.
* The [watch](../project/campaign/nursery_watch.gd) shares a [map of passages](../project/campaign/guard_passages.gd) between its Korrels. It knows all six flights, both paths around the ship and the lower walk. The upper shortcut joins the graph only when the rail has finished lowering and supports a body.
* One [pursuer](../project/campaign/korrel_pursuit.gd) reserves a flight in either direction. Others can keep throwing. A stalled guard tries to step aside, then retreats if the landing stays blocked. A soaked guard frees the route. Each guard walks under Jolt collision and resumes ordinary combat on the new floor.
* On Medium and Hard, a witness can ask one guard near the destination to cover the side of the landing. The call needs a clear path to and along the passage. The helper needs a walkable approach. On a level crossing, the witness must see movement towards the other side. Reports give a location. They cannot follow hidden turns or trigger a chain of reports.
* A paid shot from weapons 2–6 or a bomb or rocket impact can draw one free Korrel on the same storey per sound. Every turn around an obstacle consumes part of the hearing distance. Closed geometry blocks the path. An empty trigger is quiet. The starter retains local impact and near-miss alerts. Hearing works with the game muted.

| Rule | Easy | Medium | Hard |
| --- | ---: | ---: | ---: |
| Hunt pace | 2.05 m/s | 3.75 m/s | 5.75 m/s |
| Unconfirmed report lasts | 1.4 s | 4 s | 8 s |
| Time to reach and cover a post | — | 3 s | 4 s |
| Maximum call via passage | — | 34 m | 39 m |
| Loud shot / launcher impact | 11.7 / 15.6 m | 18 / 24 m | 22.5 / 30 m |

## Controlled bridge runs

The [input replay](../tests/nursery_pursuit_run.gd) starts with the normal pistol. Sprint past SailorWing and Sailor, or soak both first. Take the west stairs, pull the lever and stop at the west end of the upper bridge for three seconds or until sleep. Compare each route with itself on [ZA-SP30.1](ZA-SP30.1.md) at commit 776f46c. The fight takes longer and changes which pickups the player can use. It cannot isolate the effect of removing those two enemies alone.

Pairs show **previous → current**. Attacks count visible sand attack starts across the encounter. Hits count unblocked sand impacts. Close counts awake, confirmed hunters with a clear ray to the player within the pistol's 10 m reach at the end of exposure. Climbers count ground-floor Korrels that reached at least the 6 m landing. Drowsiness is the final reading.

| Route | Attacks | Hits | Shell blocks | Close | Climbers | Drowsiness |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy sprint | 9 → 9 | 0 → 0 | 0 → 0 | 2 → 2 | 0 → 0 | 0 → 0% |
| Easy fight | 8 → 8 | 0 → 0 | 1 → 1 | 2 → 2 | 0 → 1 | 0 → 0% |
| Medium sprint | 25 → 25 | 2 → 2 | 2 → 2 | 4 → 5 | 0 → 2 | 24 → 24% |
| Medium fight | 19 → 20 | 2 → 3 | 5 → 5 | 4 → 5 | 0 → 2 | 12 → 24% |
| Hard sprint | 32 → 35 | 5 → 6 | 5 → 5 | 5 → 8 | 0 → 3 | 94 → 100% |
| Hard fight | 28 → 32 | 7 → 10 | 5 → 5 | 5 → 7 | 0 → 3 | 48 → 84% |

All six routes collected one pack and made zero refill stops on each build. Sprints used zero water and drinks. Fights spent 6, 8 and 11 water units and used 0, 1 and 2 drinks respectively. The new Hard sprint ended in sleep before the three seconds were up, so its counts cover a shorter interval.

On Medium and Hard, Pendulum reached the far side post on both routes. During the Hard sprint it arrived within 0.6 m of the post at 17.85 s, just 0.07 s after the runner reached the near end. Tack, Rivet and Port reached the first landing on Hard and at least one reached 12 m.

The replay also measures the first time a previously sighted ground-floor hunter sees the player again after at least 15 hidden physics ticks. Times start at the first landing. Easy sprint stayed at 0.92 s and Easy fight went from 1.55 to 0.70 s. Medium fight previously recorded 1.58 s and now had no qualifying event. Hard fight now recorded Rivet at 9.05 s. Neither build recorded one on Medium or Hard sprint. Continuous sight across an open stairwell does not count as regaining sight.

## Complete runs

These separate keyboard and mouse runs keep moving. Each finished with the starter and two enemies soaked. The Hard replay now passes about 1.4 m farther behind the ship on its way to the shell. The treasure replay adjusts the approach to the east bunk. Both changes are in test inputs. Collision, pickups, objectives and waypoint tolerances are unchanged.

| Pistol route | Time | Shots | Attacks | Peak drowsiness | At exit |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy, key first | 68.17 s | 6 | 43 | 75% | 35% |
| Medium, lever first | 48.42 s | 8 | 51 | 71% | 43% |
| Medium, key first, stairs | 81.92 s | 8 | 93 | 80% | 28% |
| Hard, lever first | 52.97 s | 11 | 131 | 76% | 0% |
| Easy, chest crawl and all four pearls | 140.02 s | 6 | 70 | 86% | 0% |

**The exit is still easy to outrun.** The Hard route saw 131 attacks, up from 113 on the earlier line. Yet at the arch 37 awake guards were hunting and none was in clear pistol reach. The player still finished at 0% drowsiness. The bridge result shows a real cost to lingering, while recovery on the fastest line remains generous. Keep evasion possible. Test moving one drink into a side recess before drawing conclusions about weapon strength.

## Verification and next step

Linux, Godot 4.8 stable 6b1d9928d, Jolt. The [staged hunt](../tests/nursery_hunt.gd) passed 59 checks, including all twelve directions of stair travel, retreat from a blocked stair, limited calls, solid bridge timing, pause and investigation around the ship. Existing pursuit (37), flanking posts (24), Sun Gate watch (24) and bed rail (31) passed. The separate silent demonstration isolates two Korrels on Hard for a before-and-after view of the same retreat. The measurements above use the full difficulty-specific rosters.

After importing, run from the repository root. Replace the last arguments with easy, medium or hard and sprint or fight to repeat the comparison.

~~~sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/nursery_hunt.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/nursery_pursuit_run.gd -- hard sprint
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/nursery_pursuit_run.gd -- hard fight
~~~

Manual play on the Mac mini M1 remains open. Check whether a change of direction fools the helper, whether the far guard is readable from the lever and whether the two stair approaches remain fair when strafing.

**Proposed ZA-SP30.3** — Keep this AI fixed. Compare recovery placement, then run separate trials of the 12- and 24-unit tanks at equal refill time and unchanged explosive shot counts. Test blaster strength separately. Use the same routes and include a sustained fight before adopting any new values. Lost Slippers remains the next full level.
