# ZA-SP08 · The Zaandwupper on Pennant Walk

**30 December 2026 · Standalone encounter for Sand Kingdom 1-4**

Open [pennant_trial.tscn](../project/pennant_trial.tscn) and press **F6** in Godot 4.8. This starts a fresh Medium trial with the basic pistol. The island campaign still has three full-size prototypes and a placeholder in slot 1-4. Neither campaign checkpoint changes.

## Playing the encounter

Watch from the starting wall. The guard with the red scarf patrols beneath the pennants. Walk forward and it breaks sideways, faces you and folds its legs. The eyes brighten. Wait until its feet leave the stone, then step out of the path. The sand gathering on the paving shows where it will land. Turn and fire as the guard sinks onto its heels. It holds its heading until it recovers.

The left parapet has a renewable water barrel and a turquoise shell. The right side has a drink. Take the golden key beneath the sun and go through the gate. A pearl lies under each side arch. Slip around the inner end of the west chest to discover the hidden recess. The kill and finds are optional.

## First tuning

| Behaviour | Trial value |
| --- | --- |
| Patrol and engagement | Patrol at 1.55 m/s. Within 10.5 m and in sight, circle or close at 3.65 m/s for 0.55 s. Back away if already close. |
| Warning | Fold for 0.85 s. Losing sight cancels the preparation. |
| Committed flight | Aim 1.08 m short of the player's feet at launch. Fly for 0.64–0.86 s with gravity of 19 m/s². A body entering the path can stop forward motion. |
| Touchdown | A single hit within 1.65 m adds 28 percentage points of drowsiness. Solid cover, a well-timed jump or one shield pearl protects the player. |
| Recovery | Easy 2.17 s, Medium 1.50 s, Hard 0.87 s. The warning and hit strength stay the same. |
| Water | Six points to put the guard to sleep. Each basic pistol hit adds one, each headshot two. A surviving hit causes recoil. Sleep during the jump cancels the burst. |

The [guard](../project/campaign/zaandwupper.gd) needs a flat strip on one storey. It checks floor support along the proposed path and clearance up to the apex. The movement capsule reserves the footprint during the jump. The [water zones](../project/campaign/zaandwupper_zones.gd) follow the head and feet separately. A jet can pass underneath the airborne creature. The [impact](../project/campaign/landing_impact.gd) reports damage to the existing session once, on contact with the ground. The fading sand cannot score a second hit.

This first version does not jump between terraces or over gaps. Keep the landing area clear and leave lateral escape space when placing these guards in Pennant Run. Start with a solo encounter before combining it with ranged fire.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Compatibility, Jolt and 60 physics ticks per second.

- [21 focused checks](../tests/zaandwupper.gd) passed. They cover patrol, fold, moving hit zones, pause, exposed and shielded landings, recovery, recoil, sleep, obstacles, cover and walking dodges. From the same approach, holding the right movement key 0.25 s after takeoff avoided the hit. Starting 0.55 s after takeoff cost 28 points. The available time depends on the leap length and approach angle.
- [Continuous Medium run](../tests/pennant_run.gd) passed using keyboard and mouse events from spawn to scorecard. The player dodged right and then left after the two takeoffs. Both landings finished within 2 cm of the committed point. Two body hits followed by two headshots left eight units of water. The player reached the exit with 0% peak drowsiness, one kill, one secret and both pearls in 25.2 s over 69.9 m.

Run from the repository root.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/zaandwupper.gd
godot --headless --path project --fixed-fps 20 --script ../tests/pennant_run.gd
```

The silent Linux gameplay clip uses the scripted run, with a cut over the pearl detour. Software OpenGL used smaller shadows and no multisampling for video. A separate camera captured the still. The final headroom and tucked-foot collision adjustments followed capture. The same route passed with those adjustments.

**Renderer check.** Quitting at the scorecard with a separate sky for the sea horizon produced two texture leak messages under Mesa software OpenGL. The trial now uses the shared courtyard sky. A repeat exit through Q produced no texture leak messages. The captured horizon uses the earlier blue tint. The Linux virtual display still reports that it cannot switch V-Sync modes.

**Manual Mac mini M1 verification remains open.** Check frame pacing, whether the crouch reads at the standard field of view, how reliably a player can keep the jumper in view while sidestepping and whether the recovery feels fair with a mouse.

**Proposed ZA-SP09.** Build Pennant Run as a full 1-4 prototype with a sheltered rampart and an exposed high walk. Connect the return via the low pennants. Check both routes with the pistol and preserve the bridge save.
