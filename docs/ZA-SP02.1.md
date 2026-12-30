# ZA-SP02.1 · The gate watch

**30 December 2026 · Sun Gate trial revision 3**

The [three-bridge opening](ZA-SP03.md) supersedes the pause selector described below. Difficulty is now fixed for the run. [ZA-SP04.3](ZA-SP04.3.md) supersedes the original Korrel appearance, soak thresholds, supply route and measurements below.

## What the player sees

Wait at the entrance. Two Korrels walk across the path, turn at their posts and head back. Take a few steps and fire at the nearer one. Watch its partner stop, face the shot and prepare a throw. A moving player can sidestep it. Retreat behind cover and the guards eventually go back to their rounds.

With room in the tank, blue splashes draw attention to usable barrels and vats. Up close, an animated picture shows the held weapon tipping into the barrel. A pulsing **E** replaces the moving drop once the actual muzzle is submerged. Pressing it sends drops toward the water meter and shows the amount gained. A cross marks a dry vat. The trial uses no written refill instructions. The goal for the island opener is to teach this first in shelter behind the dyke.

**Esc** pauses the trial. Click a mode or use **← / →**, then resume with **Esc**. Medium is the default. The choice lasts through retries in this process. Deciding how a production campaign stores difficulty can wait for the campaign menu and save design. The gateway trial keeps its own encounters and files.

## Guard decisions

The [solo roster](../project/campaign/sun_gate_guards.tscn) assigns each of the sixteen Korrels a short path on level ground. The [guard](../project/campaign/patrolling_korrel.gd) sweeps its capsule when moving and reverses at a post or obstruction. The step cycle follows distance travelled. These guards stay at their posts during combat. They can spot a nearby player in any direction with a clear view.

The [watch](../project/campaign/korrel_watch.gd) considers each resolved water jet before applying soak. A hit or an unobstructed pass within 1.4 m of a guard's centre puts that guard on alert. An awake member of the same group within 18 m can respond if it sees the first guard. A partner cannot relay the alarm. An immediate soaking hit still gives a partner a chance to react. No jet means no alarm.

A guard outside throwing range briefly faces the firing position. A guard in range needs a clear view to start the familiar crouch and jump. The release still checks for cover. The longer detection range expires. A nearby visible player can still hold a guard's attention at ordinary range.

| Setting | Walking speed | Ordinary range multiplier | Alert range | Alert duration | Rest after hop |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 1.05 m/s | 0.8 | 17 m | 3 s | 2.25 s |
| Medium | 1.40 m/s | 1.0 | 19 m | 5 s | 1.58 s |
| Hard | 1.85 m/s | 1.2 | 22 m | 7 s | 0.95 s |

Each placement has an ordinary range of 8–12 m before scaling. All modes keep the same warning, damage, soak requirement, supply placements and scoring. An airborne pinch of sand can delay the next attack. Only Sun Gate uses the new roster and [visual refill cue](../project/player/refill_cue.gd). The shared geometry, water costs, collision checks and translation support are unchanged.

## Focused Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, 60 physics ticks per second. The [input runs](../tests/sun_gate_run.gd) use normal controls and aim at moving guards. In early attempts, a pillar blocked the rear shot and the bridge patrol moved beyond pistol range. The route now steps between pillars and closes the distance on the bridge. These results use the same full route on all three settings.

| Full circuit with basic pistol | Time | Shots | Sand throws | Peak drowsiness | Water left | Korrels / secrets / pearls |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Easy | 137.5 s | 37 | 9 | 20% | 4 | 16 / 1 / 2 |
| Medium | 138.2 s | 38 | 13 | 20% | 4 | 16 / 1 / 2 |
| Hard | 138.6 s | 38 | 17 | 20% | 4 | 16 / 1 / 2 |

Each full run covered 551.5 m and reached 100% in all three categories. It deliberately took a hit before testing the gallery drink. Hard also landed a hit on the return. The difference in throws is measurable. These scripted times say little about how difficult the game feels to a new player.

On Medium the west pistol route finished in 55.6 s and the east blaster route in 54.9 s. Each soaked seven guards. The zero-shot route finished in 38.5 s with eleven throws and no hits. The [floor and gate](../tests/sun_gate.gd) checks passed 13/13, with 9,606.31 m² connected. The courtyard objective checks passed 12/12.

The continuous `watch` demonstration verified walking, a paid shot from outside ordinary range, a partner's live throw, an unrelated guard staying calm, the three refill stages, alarm expiry and pausing. The silent video used Linux Compatibility software rendering at 960 × 540 and 24 fps with reduced shadows and MSAA disabled in the capture copy. The separate [guard checks](../tests/sun_gate_watch.gd) passed 10/10. They include a staged near miss across a wall, an out-of-range reaction, mouse and keyboard selection, and retry.

Run individual cases from the repository root.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/sun_gate_watch.gd
godot --headless --path project --fixed-fps 24 --script ../tests/sun_gate_run.gd -- watch
for mode in easy medium hard
do
    godot --headless --path project --fixed-fps 24 --script ../tests/sun_gate_run.gd -- full "$mode" || exit 1
done
```

**Manual Mac mini M1 review remains open.** Let a first-time player try the barrel without a verbal hint. Watch whether they notice the partner's reaction, understand the dipping motion, recognise a spent vat and can tell the modes apart. Check pointer capture and frame pacing.

## A possible creature that reforms

Leave the ordinary Korrels asleep. A later special creature could leave a visibly stirring mound that reforms once when the player moves away. Give the player time to soak the mound and prevent the return. Keep the entrance and refill shelter safe. Test the extra water cost with the pistol.

This is a proposal only. The current objective recounts sleeping guards every tick. Before enabling a return, record the first defeat against the original encounter ID, keep the initial total fixed and award no extra score or supplies. A return must never reduce a player's score or turn a perfect clear into a moving target.

**Next suggested round · ZA-SP03.** Build the view from the Bult, one lone Korrel, the sheltered refill and the visible route to the lower causeway. Keep this first island stretch separate from the gateway trial.
