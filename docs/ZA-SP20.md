# ZA-SP20 · Mogge at Reed Quay

**30 December 2026 · Standalone encounter for the Sunken World**

Open [mogge_trial.tscn](../project/mogge_trial.tscn) in Godot 4.8 and press **F6**. You start on Medium with twelve units of water in the pistol. Reed Quay tests a new opponent in a small space. The ten full-size realm levels, the temporary encounter at 3-1, bridge difficulty and campaign saves are unchanged.

## Read the wings

Watch the first Mogge come across the lane at chest height. When it stops, lifts both wings and flashes gold, it has picked its line. Step sideways immediately. The flight stays straight even if you change direction. Keep an eye on it after the miss. It kicks back, faces you and can come in again before you finish firing.

Aim between the eyes for double soak. The moving wings, thorax and banded abdomen take normal hits. A glancing hit rocks the body without cancelling the warning. A finishing hit cancels the nip and the wet Mogge folds its legs and wings as it drops to sleep. One contact costs a shield charge or **16 percentage points of drowsiness**.

| Mode | Warning at 60 Hz | Dart speed | Recovery setting | Pistol body hits | Pistol headshots |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 44 ticks · 0.73 s | 11 m/s | 1.05 s | 5 | 3 |
| Medium | 33 ticks · 0.55 s | 14 m/s | 0.80 s | 7 | 4 |
| Hard | 25 ticks · 0.42 s | 17 m/s | 0.60 s | 9 | 5 |

The warning settings are 0.72, 0.54 and 0.40 seconds. The table gives observed whole ticks. A perfect five-shot pistol burst takes at least 0.80 seconds. Starting the burst at the flash on Hard leaves time for the nip.

The renewable barrel is behind the start on the left. A shell and drink flank the first stretch. Six extra units of water sit in the smaller vat on the right. Look for one pearl past the west capstan and the other inside the east boathouse. The key hangs below the big wheel. Return to the entrance gate with it. All fights and finds are optional.

## The lock patrol

Hit either member of the pair and the other can respond within ten metres, with clear sight and a height difference of at most 1.25 m. A final hit can still raise the alarm. The receiving guard never relays the call. Each attacker has to see the player to aim. The alarm uses the existing watch settings and works in silence.

The Mogge picks the side away from the visible Korrel. If it gets within 4.1 m during the Korrel's windup, it can keep moving sideways until 0.82 seconds into the approach. This leaves the Korrel time to aim **after** the Mogge has committed. Both warnings run in full. Neither attack steers after locking on.

In a staged Medium fight, the Korrel moved 1.67 m and the two attackers were **41.1° apart** as seen by the player. The first timing tried in development kept the Mogge circling for too long. One short sidestep beat both attacks. The shorter approach produced these results with the same pistol and movement speed.

| Response after the wings lift | Result over the first two seconds |
| --- | --- |
| Walk left for 0.30 s, then stop | The nip missed. The throw added 12% drowsiness. |
| Walk left for 0.30 s, then reverse after the throw | Both missed. Standing still afterwards let the next nip land within another half second. |
| Keep walking left for 0.77 s | Both missed. |

The most accurate players can still put a Mogge to sleep very quickly. In a separate Medium check, four headshots in 0.60 s stopped its first nip. The Korrel completed its throw and hit the stationary player. This gives a reason to keep moving even after a clean burst.

## Placement and reuse

Place the [Mogge](../project/campaign/mogge.gd) about 1.14 m above a flat beat, with local X along the patrol. Keep a clear lateral lane and a way back to its starting strip. It can slide along an obstruction but does not plan a route around corners. The [nip](../project/campaign/mogge_nip.gd) uses a swept body and a short probe for the brass siphon. Cover stops both. The [view](../project/campaign/mogge_view.gd) animates the [sculpt](../project/campaign/mogge_sculpt.gd) and supplies transforms to the [water targets](../project/campaign/mogge_zones.gd). The [flying guard](../project/campaign/flying_guard.gd) handles landing for the Mogge and Kraolesketer.

The [quay](../project/levels/reed_quay.gd) supplies the gate, shoulders, cover, boathouse, reeds and water. The [encounter](../project/campaign/mogge_encounter.tscn) supplies the objective and pickups. The [roster](../project/campaign/mogge_guards.tscn) assigns only the second Mogge a partner. No changes were needed to weapons, global damage handling or checkpoint storage.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt physics and Compatibility rendering. The [Mogge checks](../tests/mogge.gd) passed 34/34 and the [mixed patrol checks](../tests/mogge_pair.gd) passed 16/16. The [Kraolesketer checks](../tests/kraolesketer.gd) passed 43/43 after sharing the landing code.

All three [keyboard and mouse runs](../tests/mogge_run.gd) covered 81.6 m, dodged the first nip, collected the shell, refilled at the six-unit vat and fired on the second Mogge. The player deliberately held still for the mixed attack, then closed to pistol range on the Korrel. Each run finished with three sleeping guards, two pearls and one secret.

| Mode | Time to exit | Shots | Enemy attacks | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 27.5 s | 8 | 3 | 12% | 7 |
| Medium | 27.8 s | 11 | 3 | 12% | 5 |
| Hard | 28.3 s | 14 | 5 | 40% | 3 |

The Hard run took a follow-up nip in the first fight. The shell absorbed the next Mogge at the lock and two sand throws got through. A separate Medium run reached the exit in 10.7 s with just the key, no shots, eight enemy attacks and 32% peak drowsiness. This short straight route makes it easy to bypass the patrol. Reed Locks needs bends and changes in height to keep movement interesting without requiring kills.

The silent videos show the three staged Medium dodges and the continuous Hard run. Capture used a temporary single-worker copy at 960 × 540 and 20 frames per second with reduced shadow and antialiasing settings. The 60 Hz simulation and gameplay rules were unchanged. Software rendering gives no evidence about performance on the reference Mac.

Run from the repository root with Godot 4.8 on the path.

```sh
for check in mogge mogge_pair kraolesketer
do
  godot --headless --path project --single-threaded-scene --fixed-fps 20 --script "../tests/$check.gd"
done
for mode in easy medium hard
do
  godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/mogge_run.gd -- "$mode"
done
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/mogge_run.gd -- medium key
```

## Manual Mac mini M1 verification pending

Check the eye flash against sunlit paving, whether the Korrel's hand stays readable behind the wings, close passes with a mouse, and frame pacing around the reeds. Human difficulty and overall enjoyment remain open.

## Proposed ZA-SP21 · Reed Locks

Build the full 3-1 prototype with a measured minimum of 8,000 m² of connected accessible floor. Contrast a high lock crossing with a lower route among the reeds. Give the first Mogge room for a clean dodge, then use a mixed patrol on a bend with cover and a way to retreat. Hide a pearl on the maintenance walk. Verify both routes with the pistol and the handoff from the third hall to 3-2.
