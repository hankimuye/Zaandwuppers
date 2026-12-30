# ZA-SP11 · Druul apien in the Chalk Gallery

**30 December 2026 · Standalone combat prototype for the Underground Labyrinth**

Open [druul_apien_trial.tscn](../project/druul_apien_trial.tscn) with **F6**. The gallery starts on Medium with 12 units of water. Its small floor is for testing one opponent. The campaign still has five full-size Sand Kingdom levels and a placeholder behind the second gateway.

## What to watch for

The apien climbs diagonally, hanging by its toes and one hand as it gathers sand. Grains spill from the raised hand. A cast shadow on the chalk and a softer spot on the floor help locate it. The key sits to one side so the climb is visible from the entrance.

Each throw has its own aim. Walk sideways after release, then watch the other handful. Stop after the first dodge and the second can still hit. The timber roof and its front post give cover on the right. Get closer before firing the pistol, which reaches 10 m.

| Action | Prototype tuning |
| --- | --- |
| Climb | 4.25 m/s on seeing a player within 14 m, 2.45 m/s on patrol |
| Throw | 0.90 s first windup, 0.82 s to the next release, rounded up to physics ticks |
| Sand | 12 m/s nominal speed. Each direct hit costs one shell charge or adds 12 points of drowsiness. |
| Soak | 4 on Easy, 5 on Medium, 6 on Hard. A pistol body hit adds one point and a headshot adds two. |
| Knockdown | One hit worth at least two points during either windup breaks the grip. A surviving apien recovers on the floor for 1.25 s before climbing again. |

A knockdown stops the next release. Sand already thrown keeps travelling unless the guard falls asleep. A full soak closes the eyes, removes the water targets and leaves the apien asleep on the floor. The long tail and reaching fingers do not score hits.

The key opens the gate behind the starting position. Both pearls, the storeroom under the roof and the fight are optional. A refill stands beside the left rail.

## Placement for 2-1

Place the guard at floor height, 0.70 m out from a vertical wall with local +Z facing the room. Keep a flat face across all four marks, a level landing area below and clearance for the arms and tail. The feet move up to 2.6 m either side and 5.35 m above the start. This prototype stays on one face. It has no corner transitions or ceiling travel.

Leave a clear spot within pistol range and a lateral escape lane. The first landing should give a player looking up time to see both throws before adding a ground patrol. A second climber needs a separate wall lane.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, 60 physics ticks per second. Compatibility rendering was checked separately with software OpenGL.

- [22 focused checks](../tests/druul_apien.gd) passed. Two direct hits cost 24 points. A single sidestep followed by a stop cost 12. Moving into cover during the warning prevented both releases. A later interruption preserved a shot already in flight.
- [One continuous Medium run](../tests/apien_run.gd) used keyboard and mouse events. The player walked left after the first release and right after the second. The next windup ended with a pistol headshot. A body shot and another headshot finished the encounter during recovery.
- The player reached the scorecard in 16.8 seconds over 46.6 m with nine units left, zero peak drowsiness, one sleeping guard, one secret and two pearls. This scripted route measures feasibility. Human reaction time and encounter pacing remain open.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/druul_apien.gd
godot --headless --path project --fixed-fps 20 --script ../tests/apien_run.gd
```

**Capture and exit.** The silent gameplay clip shows the continuous route at 20 fps. The recording copy uses 864 × 486, reduced shadows and no multisampling. The still uses a separate camera in the running trial. The trial initially replaced the courtyard sky and logged two leaked OpenGL textures on exit. Restoring the shared sky cleared both messages when quitting from the scorecard with **Q**. The Linux virtual display reports that it cannot switch V-Sync modes.

One headless route logged a Jolt job-limit warning while two software rendering jobs were running. It still finished. The isolated rerun and the final recorded run finished with identical results and no Jolt warning. No physics settings changed.

**Manual Mac mini M1 verification pending.** Check hand and shadow visibility with sound off, aiming during the climb, comfort of the two dodges, cover at the roof edge and frame times. Review difficulty in the full level with other opponents present.

**Proposed ZA-SP12 · Chalk Shaft.** Build the scaffold descent and the optional upper brace cache. Replace the first Underground Labyrinth placeholder and verify the pistol route, scorecard, retry and resume through the second hall.
