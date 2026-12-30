# ZA-SP04 · Meet the Drulepuul

**30 December 2026 · ZA-SP04.3 · Standalone combat prototype, street revision 2**

Open [drulepuul_trial.tscn](../project/drulepuul_trial.tscn) in Godot 4.8 and press **F6**. Bucket Lane is a 24 × 28 m test street for the fourth playable enemy type. **F5** still starts on Urk. The 1-2 campaign slot keeps its earlier placeholder. This trial runs on Medium and never reads or writes a campaign checkpoint.

## How the encounter plays

The Drulepuul scuttles sideways under a battered bucket. When it plants its feet, raises both pincers and draws back, its direction is fixed. Sidestep. It rushes past and staggers, exposing its back. In the Medium trial, use three pistol hits to the body or a bucket shot and a body hit. A single bucket hit leaves the charge active. [ZA-SP04.3](ZA-SP04.3.md) sets the threshold to two on Easy, three on Medium and four on Hard. Aim for the sand or the bucket. Shots through the claws miss.

The green-patinated scout introduces the move alone. The rust-red and slate-blue pair swing out in opposite directions. The red one commits first. Try firing at one bucket while they are still on patrol. Its partner can spot the splash and come after you, even on Easy when that first shot can put the other one to sleep. Alternatively, take the double barrel on the right and aim between the two buckets before they spread out.

Pick up the key under the stack of buckets, then go back through the starting gate. The west pearl is behind breakable crates with a gap around the side. The other pearl sits at the opposite stall. All three opponents and both detours are optional. The barrel by the entrance is renewable.

## ZA-SP04.1 · Art direction

Start with a working market inside a sunlit sand fort. A crane and a banded reservoir break the skyline above the key. Worn limestone, timber chests, sailcloth awnings and copper pails replace the party decorations. The salvaged bucket gives the creature its humour. The eyes, raised claws, unsteady recovery and folded resting pose carry the action without arrows, punctuation or cartoon stars.

The bridges, entrance hall, Sun Gate and the common exit now use the broken deck, doorway shapes, stair colours and moving windmill as landmarks. The drowsiness moon wanes as the meter fills. The refill demonstration still tips the held weapon into the barrel. A moving drop gives way to **E** on real contact. The starter and double barrel keep visible blue water with darker fittings. The other enemy models and environments still have their earlier art.

## ZA-SP04.2 · Concept A in play

All three guards now use the low, broad shape of design A. A dented copper bucket sits over recessed amber eyes. Mussel shells overlap on the legs and on the back of the large claw. The coastal market, its lighting and its layout are unchanged.

Watch the two sets of three feet alternate as the scout sidesteps. It spreads its legs to brace, opens the large pincer above the brim and draws back. Its eyes brighten for the same 0.95-second warning. Water darkens the grains. When soaked, the guard folds its legs and claws from its current pose, even halfway through a rush.

The bucket flares wider than the previous head target. A direct shot to the brim or eyes earns the head bonus. A shot below the belly passes through the gap between the legs. The fixed zones approximate the core of the moving creature, so the tips of the tilted brim can extend beyond the target. The pincers and legs do not block a shot. The reach, damage, alert rules and recovery times are unchanged.

## Provisional tuning

| Rule | Value |
| --- | --- |
| Normal sight | 6.8 m for the scout, 6 m for the pair |
| Partner alert | Direct soak, explicit partner within 6 m and clear sight between them. Extends sight to 10.5 m for 4 s. Solid cover still hides the player. |
| Scuttle | 2.4 m/s, with 0.55 s and 1.40 s of approach for the pair |
| Charge | Starts within 5.65 m, warns for 0.95 s, then travels at 8.5 m/s up to 1.05 m beyond the original target |
| Contact | Stops at the first solid collision. A player hit costs one shell charge or adds 15 percentage points of drowsiness, once. |
| Recovery | Easy 2.27 s, Medium 1.60 s, Hard 0.97 s. The warning is equally long on all three. |

The [guard](../project/campaign/drulepuul.gd) and [rush](../project/campaign/drulepuul_rush.gd) use the session's normal advance and hit order. The attack locks its direction once and has no separate aiming display. A swept body collision decides the hit. Putting the attacker to sleep cancels the attack even during travel. The [roster](../project/campaign/drulepuuls.tscn) connects only the two partners. A received signal cannot relay itself. The [street](../project/levels/bucket_lane.gd) has no enemy or progression logic.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, 60 physics ticks per second. [Staged checks](../tests/drulepuul.gd) passed 25/25, covering shared geometry with independent materials, the brim and belly hit zones, clear space below and beside the body, the transition from rush to sleep, the pincer lift, absence of charge graphics and text, pause, real contact, shield absorption, recovery across difficulties, cover before and during the rush, sleep, retry, a distant Easy one-shot alert, a Hard four-point finish, separation by a wall and expiry after retreat.

[Continuous runs](../tests/drulepuul_run.gd) used keyboard and mouse events from spawn to exit. Each run sidestepped the scout, landed three pistol body shots, collected both pearls and the key, and returned through the gate. Each scored 3/3 opponents, 1/1 secret and 2/2 treasure with zero drowsiness and no refill.

| Medium route | Pair | Water left | Exit time |
| --- | --- | ---: | ---: |
| pistol | Hit the bucket and then the body during each warning | 5/12 | 25.4 s |
| alert | Hit the red bucket twice from outside normal sight, then interrupt its partner | 5/12 | 24.9 s |
| twin | Hit both buckets with one double-barrel shot | 6/12 | 24.4 s |

An accurate split shot now saves three trigger pulls and one water unit against the pair. One stream to each body leaves both awake. The two guards give a brief opening for that shot. Keep a clear approach in the full market so a player can see the pair before it separates. Scripted timings do not measure first-time player difficulty.

Run from the repository root.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/drulepuul.gd
godot --headless --path project --fixed-fps 24 --script ../tests/drulepuul_run.gd -- pistol
godot --headless --path project --fixed-fps 24 --script ../tests/drulepuul_run.gd -- alert
godot --headless --path project --fixed-fps 24 --script ../tests/drulepuul_run.gd -- twin
```

Earlier ZA-SP04.1 checks covered the rest of the game. The Hard crossing check recovered from a missed jump, fired at all three targets, refilled from 9 to 12 and reached Sun Gate on Hard. The west route in Sun Gate finished in 55.6 seconds. The 21 island progression checks and 11 status bar checks passed. The corner trial launched. The rendered views were inspected at both refill stages and across the five moon phases.

The ZA-SP04.2 close-up uses a staged low camera in Bucket Lane. The separate silent first-person recording uses keyboard and mouse events with the normal game camera, HUD, lighting and project graphics settings. It shows a dodge, a body hit, a bucket hit and two double-barrel interceptions on the way to the key. The full return routes were checked separately above. Godot Compatibility rendered the movie offline at 1280 × 720 and 24 fps on Linux software OpenGL. This capture rate gives no estimate of Mac performance.

**Manual Mac mini M1 verification pending.** Check whether the routes are easy to read, whether the first sidestep is understandable without instructions, whether the two warnings remain distinct, how forgiving the split shot feels and how smoothly the market runs.

## Next round · ZA-SP05

Block out Bucket Bazaar as a separate full-size 1-2 prototype. Measure connected standing area against the 8,000 m² target, walk the two routes to the tower and test a high return shortcut. Keep Drulepuul encounters on flat, enclosed stretches until ledges and slopes are explicitly supported. Decide how the production map replaces the placeholder and how to preserve earlier saves before wiring it into the campaign.
