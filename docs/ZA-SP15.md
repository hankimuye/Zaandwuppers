# ZA-SP15 · Oorwurm in Amber Cut

**30 December 2026 · Standalone encounter for Underground Labyrinth 2-3**

Open [oorwurm_trial.tscn](../project/oorwurm_trial.tscn) in Godot 4.8 and press **F6**. You start on Medium with twelve water units, a pistol and no shield. This practice scene leaves the island saves alone. The seven full-size realm maps still end at Rattleworks. The campaign checkpoint for 2-3 still opens a temporary encounter.

## Crossing the furrow

Watch the earwig move across the tunnel and fold into the sand. The dark line tells you where it is going. Step across that line, turn towards the mound and aim between the antennae as the head appears. The grit is harmless. Only the pincer snap can cost a shell charge or 26 points of drowsiness. The tail swings over the back and closes in front of the face. There is no damage behind the creature.

The head takes double soak. Body hits count normally. Shooting the furrow spends water without wetting the Oorwurm. A survivor scuttles backwards, circles and digs again from a different angle. Earlier hits still count. A fully soaked Oorwurm closes its eyes, uncurls its tail and settles in a puddle.

Take the key under the ammonite. The recess on the left holds a pearl. Look behind the ribs on the right for the other pearl and the secret. A turquoise shell and drink sit on opposite sides of the tunnel. The renewable barrel is behind and to the left of the start. The key alone opens the gate behind you.

## Timing and placement

| Difficulty | Underground speed | Final mound, measured | Soak threshold | Pistol headshots |
| --- | ---: | ---: | ---: | ---: |
| Easy | 7.5 m/s | 29 ticks | 6 | 3 |
| Medium | 10 m/s | 20 ticks | 8 | 4 |
| Hard | 12.5 m/s | 13 ticks | 10 | 5 |

The Oorwurm needs a clear view on the same storey. After at least 0.65 s of stalking, it commits to the player's position and dives. It aims to stop 1.65 m short of that mark. A wall, a crate or a drop can shorten the run. The rising mound warns of the final attack. The creature takes 0.30 s to emerge, 0.18 s to swing its tail forward and 0.12 s to close the pincers. The next 0.30 s draws them back.

The bite checks a 1.84 m forward segment with 0.78 m lateral tolerance for the spread of the claws and the player's body. The tips reach about 1.85 m in the [animated pose](../project/campaign/oorwurm_view.gd). Cover between the guard and the player blocks contact. The feelers, tail and individual legs are decorative. Water follows the moving head and body.

For Whispering Forks, put the first Oorwurm on flat, visible sand and leave a walking lane on both sides. Keep the arrival spot clear of busy floor patterns. This guard has no pathfinding around walls or across elevations. Test the first encounter alone before adding ranged attacks from a crossing tunnel.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt and 60 physics ticks per second. Each [continuous run](../tests/oorwurm_run.gd) uses keyboard and mouse events from spawn. The player walked left after the furrow travelled 4.5 m, waited for the snap, then fired at the face. All three runs finished with one sleeping guard, both pearls, the secret and zero peak drowsiness. The player took the shell after the fight.

| Difficulty | First snap | Time to exit | Travel | Shots | Water left |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 3.42 s | 20.3 s | 59.5 m | 3 | 9 |
| Medium | 2.95 s | 20.0 s | 59.4 m | 4 | 8 |
| Hard | 2.65 s | 19.9 s | 59.4 m | 5 | 7 |

- [41 focused checks](../tests/oorwurm.gd) cover moving targets, the approach, pause, direct shots, rocket splash over the mound, the locked line, cover, ledges, contact, retreat, shield use, recoil, sleep and scoring. A stationary player took one hit and lost a shield charge to the next ambush. In a separate Hard test, a walking step to the right during the last 0.30 s avoided the snap.
- [36 Beddezeiker checks](../tests/beddezeiker.gd) passed after extracting the [shared test setup](../tests/guard_trial.gd). All [24 projectile splash checks](../tests/splash.gd) passed with the shared water-target change.
- A separate Jolt survey found the main lane and both side entrances clear at 24,491 capsule samples. This practice room has no scored campaign area target.

Run from the repository root. Replace `medium` with `easy` or `hard` for the other two routes.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/oorwurm.gd
godot --headless --path project --fixed-fps 20 --script ../tests/oorwurm_run.gd -- medium
godot --headless --path project --fixed-fps 60 --script ../tests/beddezeiker.gd
godot --headless --path project --fixed-fps 60 --script ../tests/splash.gd
```

The silent preview shows the complete Medium run at normal speed, then a close view of the attack at half speed. The first-person capture uses Linux software OpenGL, Compatibility, 960 × 540, reduced shadows and multisampling off. The separate camera follows an attack against a stationary player.

## Manual Mac mini M1 checks pending

Watch a first encounter with sound off. Can a new player distinguish the travelling furrow from the final mound, step away and find the emerging head? Check whether a close snap feels fair, whether the creature is readable in the strips of sunlight and whether the effects hold a steady frame rate. The scripted player knows when to turn and aims accurately.

**Proposed ZA-SP16.** Build Whispering Forks as the full-scale 2-3 map. Give the two branches distinct shell carvings, hide an unmarked third fork and verify both pistol approaches, the return route and the Rattleworks checkpoint.
