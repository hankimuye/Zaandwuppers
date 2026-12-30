# ZA-SP17 · Kraolesketer in the Lamp Gallery

**30 December 2026 · Standalone encounter for Underground Labyrinth 2-4**

Open [kraolesketer_trial.tscn](../project/kraolesketer_trial.tscn) in Godot 4.8 stable and press **F6**. You start on Medium with the basic water pistol, twelve water units and no shield. This gallery leaves campaign checkpoints alone. Whispering Forks remains the eighth full-size realm map. The campaign still uses a temporary encounter at 2-4.

## Reading the wings

Follow the moth as it banks beneath the hanging lantern. When the four golden eyespots light up and the wings spread, the moth holds its position and tracks you. Aim at the smaller eyes between the feathered antennae. The face takes double soak. The wings, thorax and abdomen take normal hits. The head and wing roots recoil when wet.

When the wings sweep back, step across the flight line. The moth accelerates, levels out at chest height and passes the place where you were standing. Only contact with the diving body costs a shield charge or **28 percentage points of drowsiness**. Turn towards the missed dive for a low shot while the moth brakes. A survivor climbs and approaches from the other flank. Earlier hits still count. A thoroughly wet moth folds its wings and settles on the surface below it.

A renewable barrel is behind you on the left. A turquoise shell and a drink sit on opposite sides of the lane. The key is below the two lamps on the far wall. Search both side recesses for pearls. The cold lamp marks the secret. Return to the gate behind the start. Only the key is required.

## Timing and balance

| Difficulty | Hover measured at 60 Hz | First dive to the original mark | Low recovery | Soak threshold | Pistol headshots |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 72 ticks · 1.20 s | 52 ticks · 0.87 s | 1.30 s | 6 | 3 |
| Medium | 58 ticks · 0.97 s | 39 ticks · 0.65 s | 1.05 s | 8 | 4 |
| Hard | 44 ticks · 0.73 s | 30 ticks · 0.50 s | 0.86 s | 10 | 5 |

The first dive covers roughly nine horizontal metres. The times above include travel to the original aim point after the player steps aside. A stationary player meets the body earlier. The shortest dive to a mark takes 0.44 s. On Hard, five perfectly spaced pistol shots take at least 0.80 s from first to last. Shooting during the approach, during the dive or after dodging helps finish the fight. No weapon upgrade is required.

## Placement and reuse

Place the [guard](../project/campaign/kraolesketer.gd) at the centre of an open flight path below a lamp. The trial uses a 2.95 m orbit centred 4.15 m above the floor. Give the wings room on both sides and keep the first approach clear of pillars. The guard checks visibility before committing. The [dive](../project/campaign/kraolesketer_dive.gd) locks one destination and sweeps the movement capsule with Jolt. Collision with architecture or another guard ends the strike. The moth can back out from under a canopy after making contact. The return assumes a clear route to the lamp. It has no general navigation through connected rooms.

The [model](../project/campaign/kraolesketer_sculpt.gd) shares meshes across guards. The [view](../project/campaign/kraolesketer_view.gd) drives both the visible pose and the [water targets](../project/campaign/kraolesketer_zones.gd). The four wing hulls include the curved middle of each membrane. The antennae and legs are decorative. The [gallery](../project/levels/lamp_gallery.gd) and [lamp fittings](../project/levels/pendant_lamp.gd) are independent of the [solo encounter](../project/campaign/kraolesketer_encounter.tscn).

## Automated Linux verification

Godot 4.8 stable, Compatibility and Jolt. All **43 [focused checks](../tests/kraolesketer.gd)** passed. They include the orbit, hover, moving head and four wings, recoil, pause, impact, shield, follow-up, cover, raised landing and low ceiling. A thin wall inserted after release stopped the Hard dive. A finishing hit during flight cancelled contact and counted once.

The [input runs](../tests/kraolesketer_run.gd) use the normal keyboard and mouse path. On each difficulty the player walks sideways at launch, shoots the head on recovery, shoots again during the next hover, dodges the second dive the other way and finishes with the pistol. All runs reached the exit with one sleeping moth, two pearls, one secret and zero peak drowsiness. The shell was collected after the fight.

| Mode | Time | Travel | Shots | Remaining water | First to second launch |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 26.8 s | 68.8 m | 3 | 9 | 5.88 s |
| Medium | 25.8 s | 68.8 m | 4 | 8 | 5.15 s |
| Hard | 25.0 s | 68.8 m | 5 | 7 | 4.57 s |

These are simulated times with precise aim and a known route. The Linux recording shows the Medium run and a separate half-speed view of the approach and strike against a stationary player. The trial is silent.

From the repository root, run the following checks.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/kraolesketer.gd
for mode in easy medium hard
do
  godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/kraolesketer_run.gd -- "$mode"
done
```

## Manual Mac mini M1 check pending

Check whether the eyespots stand out against both the sunlit stone and the shaded arcade. Try stepping sideways as the wings fold, turning to find the low target and keeping the face in view during the next hover. Check close passes, wet wing edges, frame pacing and the feel of the Hard timing with a mouse.

**Proposed ZA-SP18.** Build Lantern Vault at full scale. Introduce the first moth alone, then overlap its approach with a ranged guard on a different height. Give the two routes distinct lantern silhouettes and hide the secret behind an unlit lamp. Verify both pistol routes and the campaign handoff from 2-3 to 2-5.
