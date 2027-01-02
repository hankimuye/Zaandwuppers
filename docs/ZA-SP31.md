# ZA-SP31 · Lost Slippers

**2 January 2027 · Kingdom of Dreams · 4-3**

[Lost Slippers](../project/lost_slippers_trial.tscn) follows [Midnight Nursery](ZA-SP30.md). The campaign now has eighteen full-size realm prototypes. Open the scene in Godot 4.8 and press **F6** to start with a pistol on Medium. For the chosen hero, bridge setting and carried gear, enter from 4-2 in the island campaign.

## Find the missing halves

A needle draws a golden ribbon between two upstairs workbenches. The red runner leads to a sun arch at the foot of the west stair. Cross its round inlay and listen for a glass chime. The matching sun on the upper east bench pulses. A blue pair connects the lower moon between the rear stairs to the moon above the west bench. The bottom bar shows each shape with an upper and a lower mark.

The order is up to the player. Cross the middle bridge early to finish a pair quickly or stay on the west bench to reach the upper moon first. A detour never erases a match. With all four marks lit, find the single violet slipper with a star on the back gallery. Walk through its door to finish. Only the four pads and the exit crossing are required.

The west cabinet has an open drawer. Crawl through the low gap for a gold shell, a waterpack and a pearl. The east stairs lead down four metres into a dye cellar with a second pearl and a way across the workshop. Look for the other three on the two upper benches and under the rear gallery. The map has ten breakable crates, 26 refill points and pickups for guns 2–6. A rifle brought from an earlier level remains usable.

## Combat and navigation

Difficulty selects 50, 56 or 62 enemies. The extras are patrolling Korrels. Five Beddezeikers and five Inkeldekinkeldekorias share the floor with three Kraolesketers and two Zaandwuppers. Near the lower moon, draw a roll toward the shell bearer, then step back. A collision can expose both enemies at once. On Medium and Hard, a squadmate can intercept a runner under the bridge, on top of it or across the back gallery.

Some early routes ran straight through most of the useful supplies. Several shields and drinks now require stepping off the central line. A runner who knows the layout can still avoid most fights. The intended pressure comes from pursuit and from stopping to search, collect or aim.

## Integration

- [Workshop](../project/levels/lost_slippers.gd) owns the floor, stairs, cabinet, underground route and opening. The [encounter](../project/campaign/lost_slippers_encounter.tscn) supplies the pads, arch scenery, gate condition and rewards.
- [Objective](../project/campaign/slipper_objective.gd) records a lower and upper bit for each pair. A pad checks feet within two metres of its centre on the correct floor. It emits one event on first contact. The [panel](../project/campaign/slipper_panel.gd) and [watch](../project/campaign/slipper_watch.gd) use that event. A free Korrel on the same storey can investigate the sound location even if effects are muted.
- Slot 18 uses the existing checkpoint format. Retry and reload start a new attempt with the original equipment. Replay starts with the pistol and cannot overwrite the next checkpoint. The original gateway trial, translation, multiplayer protocol and project settings are unchanged.

## Verification

Automated on Linux with Godot 4.8 stable `6b1d9928d`, Jolt and a separate user directory. The captures use the Compatibility renderer with software OpenGL.

| Scope | Result |
| --- | --- |
| [Floor](../tests/lost_slippers_floor.gd) | 121 checks passed. The quarter-metre survey reached 12,618.38 m² before breaking crates. The crawl test collected the secret and its pearl and returned to standing. All five pearls, four pads, weapon pickups and refill points were reachable. |
| [Checkpoints](../tests/slipper_progress.gd) | 26 checks passed. Staged 4-2 to 4-4 with Naatjen on Hard, 17 units and weapon 7. Tested wrong floor, near miss, repeats, two orders, retry, reload and replay. |
| [Encounter](../tests/slipper_interceptions.gd) | Clear first three seconds on Hard, roller stopped by a shell on Medium, three crossings on all three difficulties. No helper on Easy. |
| [Rosters](../tests/difficulty_rosters.gd), [stairs](../tests/campaign_pursuit.gd) and [passage](../tests/campaign_passages.gd) | Focused on slot 18. All patrols clear of supplies. The 14 pursuit checks covered all six stairways in both directions. Checked the cellar route both ways. |
| [Sound](../tests/menu_sound.gd) | 23 checks passed including the new chime waveform, effects settings and weapon audio. |

### Live routes

[Route driver](../tests/lost_slippers_run.gd) uses movement, mouse aiming and fire from the actual spawn. Each successful run must cross the open door under attack. Attack counts are observed sand launches. These scripted routes measure feasibility and exposure. They do not predict the time or exploration choices of a new player.

| Route with starter pistol | Distance | Time | Shots | Sand launches | Peak sleepiness | Exit |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Medium, bridge first | 302.3 m | 60.4 s | 3 | 72 | 74% | 70% |
| Medium, inner stairs first | 388.8 m | 83.3 s | 5 | 87 | 86% | 82% |

Both Medium routes used a waterpack and neither needed to stop at a barrel. One cleared a single guard and the other cleared two. A first Hard run on the direct bridge route fell asleep by the east stairs before the lower moon.

Separate Hard attempts with extra recovery detours reached the fourth pad but fell asleep before the exit. Stopping to soak the veteran on the west landing also left the runner exposed. **A continuous Hard pistol finish is still unverified.** Check the west stair and return from the high moon with testers before changing guard strength. The level also needs feedback on the incentive to stand and fight.

After importing the project, run from the repository root with a temporary user directory.

```sh
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --path project --fixed-fps 30 --single-threaded-scene --script "$PWD/tests/slipper_progress.gd"
godot --headless --path project --fixed-fps 30 --single-threaded-scene --script "$PWD/tests/lost_slippers_run.gd" -- bridge medium pistol
godot --headless --path project --fixed-fps 30 --single-threaded-scene --script "$PWD/tests/lost_slippers_run.gd" -- stairs medium pistol
```

**Manual Mac mini M1 verification remains open.** Check frame pacing while looking across both floors, pad visibility from the opposite stair, chime volume, readability of the four marks and how much pressure the player feels while searching for the exit.

**Next round · ZA-SP32 · Last Chime.** Build the clock tower with interior and exterior approaches. The last two slots still use temporary encounters. Klaas Vaak remains reserved for 4-5.
