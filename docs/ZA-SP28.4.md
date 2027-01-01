# ZA-SP28.4 · Swimming, crawling and hidden pearls

**1 January 2027 · Single-player exploration**

The fifteen full-size maps now have four treasure pearls each, up from two. The 30 extra pearls are optional. The shield pearls on the HUD have a separate purpose and score. The temporary splash screen is approved and stays in place. The final Urker title is still open.

## Where to try it

Open one of these scenes and press **F6** for a fresh Medium attempt. **F5** keeps the usual campaign progression and bridge difficulty.

| Level | What to look for | Secrets | Connected walking survey |
| --- | --- | ---: | ---: |
| [1-1 · Sun Gate](../project/sun_gate_trial.tscn) | Two blue-trimmed low openings in the west entry house lead to the pearl cellar. Another pearl sits on the east gallery. | 2 | 9,594.38 m² |
| [2-1 · Chalk Shaft](../project/chalk_shaft_trial.tscn) | Behind the wellheads beneath the key gallery, crawl into the pump drain. Turn around inside and come back the same way. | 2 | 8,906.62 m² |
| [3-1 · Reed Locks](../project/reed_locks_trial.tscn) | Take either wooden slipway into the east lock. A pearl lies between the ramps. Dive through the arch under the beacon for the second. Return through the arch before rising. The main route stays dry. | 2 | 10,466.88 m² |
| [3-2 · Shell Breakwater](../project/shell_breakwater_trial.tscn) | The bridge key lies through the submerged arch under the giant scallop. Two pearls flank it. Return to the light and climb either staircase. You can make separate dives. | 1 | 11,931.94 m² |

The floor survey samples connected standing positions every 25 cm. The special routes have separate movement checks. The outer sea remains scenery.

## Controls and first tuning pass

- Hold **C** on land to crawl at 2.1 m/s. The collision capsule shrinks from 1.80 to 0.88 m and the camera lowers. Releasing C beneath the 1.18 m lintel keeps you low until there is headroom. You can still fire. Jumping requires standing room.
- Swim with **WASD** and mouse look. **Shift** increases swimming speed from 4.8 to 5.8 m/s. Hold **C** to descend and **Space** to rise. You float at the surface and can hold depth farther down.
- Swimming replenishes the shared 12-unit tank at six units per second, including at the surface. The waterpack stays separate. Firing still spends water and uses the ordinary weapon delay. Barrels retain the dip-and-E interaction.
- Air lasts 12 seconds with eyes submerged. Watch the bubbles above the tank. The last quarter flashes amber and red. Running out of air adds 25 percentage points of drowsiness per second. At 100% the usual sleep and retry rules apply. Breathing restores a full air supply in three seconds. It leaves existing drowsiness alone. There is no diving equipment.

Breath and posture belong to the current attempt. Existing saves carry the water remaining at exit through the usual gear rules. No save format, difficulty, translation or historical project changes.

## Linux evidence

Godot 4.8 stable 6b1d9928d, Compatibility renderer, Jolt, 60 Hz physics. The scripted combat runs used keyboard and mouse events from spawn through the exit, with just the starter pistol.

| Run | Time | Shots | Opponents | Secrets | Treasure | Peak drowsiness |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [Sun Gate](../tests/sun_gate_run.gd) · full Medium | 168.8 s | 46 | 18/18 | 2/2 | 4/4 | 48% |
| [Shell Breakwater](../tests/shell_breakwater_routes.gd) · full Easy | 392.4 s | 169 | 65/65 | 1/1 | 4/4 | 15% |

A full Medium sweep of Shell Breakwater fell asleep near the Gong vat on the upper route before reaching the new pool. A separate Medium check started near the last six opponents and reached the exit with the key and both submerged pearls. The full Medium route remains open. No enemy tuning was changed to obtain these results.

- [Swimming](../tests/swimming.gd) passed 19 checks. These stage the player at the water with enemy updates disabled. They exercise both routes, bank entry, refill, pause, breath recovery, exhaustion and retry. A bank entry initially carried the player below the floating depth. Entry drag now prevents an unintended dive.
- [Pearl trail](../tests/pearl_trail.gd) passed 106 checks across the other thirteen maps on Hard. These check walking access and collection at the new positions, plus live entry and exit through both crawl spaces, including early release under cover. The four altered floor audits passed. Other combat scripts still follow their original detours and check the pearls on those routes.
- [Island progression](../tests/island_progress.gd) passed 230 checks. Starting with three units and spending one second at the submerged key saved nine for Bell Foundry. Entry, reload and retry preserved that amount. The focused waterpack and sandball checks passed.
- A clean editor import passed. A silent 960 × 540 Compatibility capture on Linux software rendering shows the key, both underwater pearls, the surface return and the two cellar openings. The capture starts near each route with combat cleared. It is a movement demonstration and provides no M1 performance measurement.

## Manual Mac mini M1 checks pending

Look for a clear way out when facing away from the pool entrance. Check how naturally C and Space work during combat, whether the bubble warning gives enough time, and whether the refill makes it too easy to camp on the steps. Verify camera clearance, aim and frame pacing around the water line.

**Next planned round · ZA-SP29, Quilt Gardens.** Build the first full-size Kingdom of Dreams map. Test both approaches, the loose-seam secret and the handoff to 4-2.
