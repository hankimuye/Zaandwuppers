# ZA-SP06 · Kiln Yard and enemy attack balance

**30 December 2026 · Standalone combat study for Kiln Steps**

Open [kiln_trial.tscn](../project/kiln_trial.tscn) and press **F6**. Watch the scallop crest, bright eyes and throwing arm. Begin walking sideways just before release. Try the same move again and change direction once the ball is airborne. The brick kiln provides cover to the left. A direct water jet can stop the ball in midair. Go past the thrower to meet a Korrel, take the key at the iron arch and return through the starting gate.

The trial uses Medium. It leaves the bridge choice, progression, existing saves and original courtyard trials alone. Kiln Yard is a small test of one encounter. The full 1-3 map still needs building. The lighter, faster Korrel is already in Sun Gate and Bucket Bazaar.

## Different attacks ask for different movement

In Quake, the [Enforcer’s paired shots](https://www.quakeone.com/reforged/enfocer.html) extend the time the player needs to move. The [Ogre’s grenade](https://github.com/id-Software/Quake-Tools/blob/master/qcc/v101qc/ogre.qc) bounces and can damage nearby targets. The lesson for this campaign is to vary where the player is safe, how soon the attack arrives and how costly a mistake is. Keep ordinary strafing useful. Give the player time to recognise a heavier attack and choose a response.

| Opponent | Motion and timing | Drowsiness added | Player response |
| --- | --- | ---: | --- |
| Patrolling Korrel | Light pinch, nominal 12 m/s, aimed at the current position on release | 12 | Move sideways while it throws. A thin post or a corner can intercept it. |
| Drulepuul | 0.95 s brace, then a straight charge at 8.5 m/s | 15 | Leave the line after the claws rise. Shoot during recovery. |
| Kiln Zaandkieper | 1.2 s wind-up, then a lob with a nominal 6.25 m/s horizontal speed and 0.82–1.52 s planned flight | 30 direct or near, 10 outer | Reverse after release, outrun the limited lead, use the kiln or intercept the ball. |
| Zaandskipper | Ground patch stays fixed for a 1.8 s warning before eruption | 35 | Leave the 2.25 m radius or soak the base during the warning. |

One shield pearl absorbs a hit. Drulepuul and Zaandskipper values are unchanged. These are provisional values. For a new opponent, choose the movement that should work first, then set warning, travel, area, recovery and power separately. Test from a common distance with the movement motor before combining attacks.

## Future opponents

These are design proposals for the remaining [campaign roster](ZA-SP.md). Tune the values in a single encounter before placing a group. The four attacks above are playable now.

| Opponent | Proposed attack rhythm | Movement to reward |
| --- | --- | --- |
| Zaandwupper | Heavy committed leap after a deep crouch | Step out late and approach during the landing |
| Druul apien | Two light throws from above with a gap between them | Keep moving through both, then look up |
| Beddezeiker | Fast rolling charge with a slow turn and an exposed belly | Step across its path at the bend |
| Oorwurm | A travelling furrow that bursts once | Cross it sideways or jump it |
| Kraolesketer | Brief hover, fast dive, long climb back | Strafe across the dive and shoot during the climb |
| Mogge | Very quick, low-power nips at short range | Back away and keep the swarm in sight |
| Inkeldekinkeldekoria | Slow shield turn followed by a short shove | Circle around its exposed side |
| Ouwe logger | Long warning before a powerful local slam | Leave the impact area, then close in |
| Pinnevoegel | Sustained drying of a damp ally | Move for a clear shot to interrupt it |
| Klaas Vaak | Alternate light spreading throws and a heavy ground sweep | Move between the gaps, then jump the sweep |

## What changed

- [Patrolling Korrels](../project/campaign/patrolling_korrel.gd) throw twice as fast as the original sentries and apply 12 points instead of 20. This changes travel time and power. The warning, jump and recovery remain as in [ZA-SP05](ZA-SP05.md). The stationary courtyard comparisons still use 6 m/s and 20 points.
- The [kiln thrower](../project/campaign/kiln_keeper.gd) watches lateral movement while it can see the player. Its arm turns towards the predicted position over the last part of the wind-up. Easy has no lead. Medium uses 80% of the estimated lateral travel, capped at 5 m. Hard uses 93%, capped at 6 m. Breaking sight freezes the aim. The thrower follows through and turns back towards the player.
- At release, the [ball](../project/campaign/sandball.gd) follows a fixed arc from the animated hand. It checks a 0.22 m radius along its path each physics tick. A centre ray alone let a visible part of the ball pass through a kiln corner. That same retreat now blocks the shot. Water interception still uses a separate 0.25 m target. A direct hit or a burst within 0.85 m costs 30 points. The outer band extends to 1.8 m. Solid cover blocks the splash.
- The [new model](../project/campaign/kiln_keeper_view.gd) shares its sand, rope and shell materials with the Korrel. A broad scallop, chipped bronze trim, shell bracers and a large bright clump distinguish the lob. The shell is ornamental. The existing head and body zones, five soak points, hit reaction and sleeping state remain.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Compatibility, Jolt, 60 physics ticks per second. The [movement comparison](../tests/attack_variation.gd) staged one thrower seven metres away, then sent movement keys through the normal player motor. These are results from the specified starting positions and timing.

| Movement | Korrel, Medium | Kiln Zaandkieper, Medium |
| --- | ---: | ---: |
| Stand still | 12 in 0.50 s | 30 in 0.93 s |
| Walk sideways before release | 0 | 10 |
| Reverse on release | — | 0 |
| Sprint sideways | — | 0 |

Times run from observed release to first contact. The walking and reversing runs produced the same launch and impact positions. Only the player’s position changed. Easy missed the steady walk. Hard caught the player at the outer edge. A timing or distance change can change these outcomes.

The [continuous pistol run](../tests/kiln_run.gd) used ordinary input from spawn through exit. It took a glancing hit, reversed to dodge, moved behind the kiln, shot down a ball, soaked both opponents and collected the key. Eight shots in 28.9 seconds left four units of water. Peak drowsiness was 22%. The optional pearls were skipped.

### Campaign checks with the faster pinch

On Hard the old Sun Gate route stopped to shoot in the final street. It reached 96% drowsiness and fell asleep near the last pearl. The revised [input run](../tests/sun_gate_run.gd) steps sideways at each of the last three throws, then reacquires the guard. The player entered the street at 72% and took no further hits. The level, guards, supply placements and scores were unchanged between these attempts.

| Starter-pistol check | Time | Shots | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: |
| Sun Gate full, Easy | 141.8 s | 35 | 36% | 7 |
| Sun Gate full, Medium | 145.2 s | 46 | 36% | 3 |
| Sun Gate full, Hard | 146.7 s | 51 | 72% | 2 |
| Bucket Bazaar full, Medium | 189.2 s | 53 | 24% | 7 |
| Bucket Bazaar west, Hard | 76.1 s | 29 | 67% | 6 |
| Bucket Bazaar east, Hard | 82.4 s | 30 | 88% | 6 |

Full runs earned all three 100% scores. Each direct Bazaar route cleared ten guards. These are scripted runs, including intentional exposure during some fights. The east approach on Hard merits a human check before changing the recovery clock again.

Run from the repository root.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/attack_variation.gd
godot --headless --path project --fixed-fps 24 --script ../tests/kiln_run.gd
godot --headless --path project --fixed-fps 24 --script ../tests/sun_gate_run.gd -- full hard
godot --headless --path project --fixed-fps 20 --script ../tests/bucket_bazaar_run.gd -- east hard
```

**Manual Mac mini M1 verification remains open.** Check whether the turning arm is legible during a strafe, whether the ball can be intercepted reliably with normal mouse aim and how the lighter pinch feels in a crossfire. The silent Linux capture uses software OpenGL, a smaller shadow map and no multisampling.

**Next proposed round · ZA-SP07.** Build the full Kiln Steps map around one teaching fight and a second encounter where the player can use the chimney to separate a Korrel from a Zaandkieper. Check the two routes with the pistol before connecting 1-3.
