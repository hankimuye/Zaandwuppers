# ZA-05I · Scoped water rifle

**2 January 2027 · Campaign and LAN deathmatch**

Pick up the navy rifle with the brass telescope. Press **7** to select it again. Hold the **right mouse button** to look through the 4× scope, then click **left** once to fire. On a controller, cycle weapons with LB or RB, click the right stick to toggle the scope and squeeze RT once per shot. Both layouts can be changed in **Settings → Controls**.

## How it plays

The pressure jet hits immediately along the crosshair, up to 120 m. A miss leaves a bright trail of droplets that gives away the firing position. The first target or solid cover stops the jet. Check the muzzle too, especially when firing over a low wall.

Every shot starts a **2.2 second** pump stroke, including misses. Keep looking through the scope to watch the blue arc fill, or lower it to see the pump and pressure gauge. The last click signals that the chamber is ready. Holding fire or clicking early never queues another shot. You can switch weapons and use a sidearm after 0.32 seconds of recoil. Switching back or refilling the tank cannot speed up the pump.

| Provisional balance | Water per shot | Full tank | With a full reserve |
| --- | ---: | ---: | ---: |
| Campaign, 24 units | 6 | 4 shots | 5 shots |
| Deathmatch, 24 units | 6 | 4 shots | No reserve |
| Standalone courtyard, 12 units | 3 | 4 shots | 6 shots |

A normal hit gives **five soak points**. Campaign weak spots and temporary Double Damage use the existing rules. In deathmatch one clean hit takes out an unshielded player after spawn protection expires. With a two-point shield the same hit leaves three soak points and the defender has time to move. A rifle has no splash damage.

## Where to try it

In **Kotter**, climb the starboard stairs by the wheelhouse and look towards the raised bow. The mast and crates interrupt the shot. Use the engine room to get behind the shooter.

| Deathmatch arena | Pickup |
| --- | --- |
| Kotter | Top of the starboard wheelhouse stairs |
| Westhaven | Outer pontoon near the west end |
| Havenkom | Upper parapet east of the lookout |
| Ommelebommelestien | Western jetty |
| De Bult | South market terrace |
| Ginkies | Main street west of centre |
| Breakwater | West end of the bridge |
| Tideworks | Foot of the east stairs |

The rifle returns after twelve seconds under both recharge rules. Like any duplicate weapon, walking over it again refills the shared tank while keeping the current gun selected.

Each world has an optional pickup. The last column gives the distance to a visible guard in a staged Medium run from that position. No gate, key, enemy strength or required route changed.

| Campaign map | Pickup | Tested shot |
| --- | --- | ---: |
| 1-4 Pennant Run | Indigo terrace below the pennants | 58.5 m |
| 2-1 Chalk Shaft | Gold inspection catwalk | 79.8 m |
| 3-2 Shell Breakwater | Western seawall after the second climb | 103.9 m |
| 4-1 Quilt Gardens | West terrace near the middle bridge | 74.2 m |

## Implementation

[Water weapon rules](../project/player/water_pistol.gd) own shot cost, collision and the independent chamber timer. The pump runs for 132 physics ticks at 60 Hz. The [3D rifle](../project/player/rifle.gd) and [sound](../project/player/water_audio.gd) use the same timing. The [scope](../project/player/rifle_sight.gd) is centred on the camera ray. [Controls](../project/player/controls.gd) divide the tangent of the half field of view and look sensitivity by four. Valid older key bindings take precedence over new defaults. Changing guns, dipping, pausing and defeat close the scope.

**Update the host, dedicated server and guests together.** [ZA-05I/1](../project/deathmatch/session.gd) updates all eight arena revisions. The host resolves the shot and the reload. Zoom stays local. [Snapshots](../project/deathmatch/snapshot.gd) use inventory bit 7 and send the remaining chamber ticks in the unused high byte of the appearance word. Packet size is unchanged. [Campaign checkpoints](../project/campaign/campaign_save.gd) accept owned slot 7 in the existing format.

## Verification

Automated on Linux with Godot 4.8 stable 6b1d9928d, Jolt and the Compatibility renderer for the recorded duel. Run the scripts from the imported repository root, for example `godot --headless --path project --fixed-fps 30 --script ../tests/rifle_scope.gd`.

| Focused suite | Passed | Coverage |
| --- | ---: | --- |
| [Scope](../tests/rifle_scope.gd) | 22 | Hit at 119.5 m, miss at 120.5 m, muzzle cover, missed-shot delay, old bindings, optics, mouse and controller, pause, defeat and switching |
| [Locations](../tests/rifle_placements.gd) | 22 | Two courtyard fixtures, four connected campaign pickups and four live firing lanes |
| [Deathmatch](../tests/dm_rifle.gd) | 13 | Slot ownership, first hit only, shield, guest state, reserve timer, refill, exact ready tick, scoring and respawn |

The arena checks covered pickup access, and the menu, audio, control, HUD, save, balance and protocol checks passed. In a separate two-process ENet loopback on Tideworks, the guest fired at host ticks 488 and 624. A shield absorbed two points on the first hit. Early clicks and a weapon swap produced no extra shot. The tank went from 24 to 18 to 12 and the guest scored once.

**Manual checks still open.** On the Mac mini M1, check mouse sensitivity, controller aim and the pump sound. With separate LAN machines, compare how often the shooter can hold the deck in Kotter and the quays in Westhaven against players who strafe and use cover. Tune the one-hit threshold or the delay only after those matches.
