# ZA-SP19.1 · Reinforcements

**30 December 2026 · Single-player combat**

At [Sun Gate](../project/sun_gate_trial.tscn), walk a few steps out from the entrance and hit the nearest copper crest. Watch the guard behind it on the left. It breaks from its patrol, closes the gap and throws. Finishing the first guard quickly still leaves its partner in the fight.

## Local alarms

All ten full-size campaign levels use the [watch](../project/campaign/korrel_watch.gd). A jet passing within 1.4 m of a Korrel still draws attention and can alert its squad. A water hit on any exposed enemy now brings help, including hits from bombs and rockets. A hit on the rolling Beddezeiker can draw a response while its armour still rejects the water.

- Patrolling Korrels respond within 10 m, extended to 18 m for their own squad. They need a clear path for the call and no more than 1.25 m of height difference. Only the original impact sends help. A responder cannot pass the call on.
- A Korrel can run up to 4.5 m towards the impact at 4.8 m/s, leaving 3 m between the planned end of the run and the caller. A nearby guard already within that spacing can attack from its usual lane. A committed jump keeps its direction. The guard checks floor support and obstacles, retraces the run and resumes its patrol. Repeated hits refresh awareness without starting another run during the same alert.
- Drulepuuls respond to other species within 6 m using their existing approach and charge. Calls between Drulepuuls still follow their assigned pairs. Climbers, heavy throwers and other specialists can draw help while keeping their own movement rules.

The hit signal precedes sleep, so even a finishing shot can bring help. Guards still need sight of the player to attack. Pausing freezes the run and alarm. Playback volume has no effect. The game and clips are silent.

## Copper crests

Four Korrels at Sun Gate wear copper-red shells, the entrance pair and one on each side at the market and east stalls. Two more guard the split in [Ommelebommele Stien](../project/stien_trial.tscn), one per route. The crest has no hit box. Aim just below it.

| Difficulty | Ordinary Korrel body hits | Veteran body hits | Veteran headshots |
| --- | ---: | ---: | ---: |
| Easy | 2 | 3 | 2 |
| Medium | 3 | 5 | 3 |
| Hard | 4 | 6 | 3 |

These are unboosted water pistol hits. A headshot still contributes two points. On Hard the opening pair alone can take a full 12-unit tank of body shots. The barrel on the left at the entrance is renewable. The limited placement leaves room for ordinary guards and for the different weak spots and attack windows of other species.

## Automated Linux verification

Godot 4.8 stable 6b1d9928d, Compatibility and Jolt. Two [input runs](../tests/sun_gate_pair.gd) started outside both ordinary sight ranges on Medium. The driver sent keyboard and mouse events. It tracks targets more accurately than a typical player.

- In the first take the driver spaced its body shots to show the response. The rear guard moved more than 2.8 m off its beat and both pinches were in flight together. Ten hits cleared the pair, with four enemy throws and a 12% peak.
- In the second take the driver fired at the pistol's maximum rate. Three headshots in 0.40 s stopped the first guard before release. The driver held its position. The second guard still came forward and landed a 12-point hit.

The [Sun Gate route](../tests/sun_gate_run.gd) cleared all 16 guards, the secret and both pearls on each difficulty. Its shot count includes the entrance crate. The Hard comparison used the same driver on the previous build, b5f639a.

| Pistol route | Shots | Enemy attacks | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: |
| Sun Gate full · Easy | 38 | 10 | 24% | 7 |
| Sun Gate full · Medium | 52 | 17 | 36% | 2 |
| Sun Gate full · Hard before | 52 | 20 | 72% | 1 |
| Sun Gate full · Hard now | 55 | 22 | 72% | 1 |
| Stien east · Hard now | 110 | 52 | 88% | 12 |

The effect is local. Hard Sun Gate gained two throws with the same peak drowsiness. On Medium the west pistol route ran dry just before the six-unit vat and peaked at 48%. The eastern blaster route took no damage. The [Hard eastern run in 2-5](../tests/stien_routes.gd) cleared 33 guards and reached the same 88% peak as [before](ZA-SP19.md). Keep the water and attack windows under review before placing more veterans.

The [13 reinforcement checks](../tests/reinforcements.gd) include an unpaired Korrel leaving and regaining its beat, a protected roller, paused movement, mixed calls, cover, height separation, sleeping guards and no relay. The [24 patrol checks](../tests/sun_gate_watch.gd), 13 movement, 9 hit reaction, 25 Drulepuul and 13 attack variation checks passed. The visual refill and pause demonstration also passed. These are focused results. The other campaign levels have not had full playthroughs with this change.

### Repeat from the repository root

After importing the project, use these commands. The recording used a temporary single-worker copy and reduced shadow settings for software rendering. No capture code or rendering overrides are part of the game.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/reinforcements.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/sun_gate_pair.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/sun_gate_pair.gd -- precision
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/sun_gate_run.gd -- full hard
```

## Outstanding manual Mac mini M1 verification

Check how quickly the rear guard is noticed without audio, whether the crests remain distinct in shadow, and how much water a player misses with a mouse. Try the pressure blaster as well as the pistol. Check frame pacing during a mixed call. Save data, bridge difficulty, translation and shared geometry are unchanged.
