# ZA-SP19.2 · A second dodge at Sun Gate

**30 December 2026 · Single-player combat**

The two Korrels at the entrance used to throw together. One short sidestep could beat both. Now the rear guard looks for a clear angle while the nearer guard winds up. Watch the second raised fist. Stopping after the first dodge leaves time for the second guard to aim at the new position.

This trial covers the entrance and west market in [Sun Gate](../project/sun_gate_trial.tscn). The other groups keep their [local reinforcement behaviour](ZA-SP19.1.md). Soak thresholds, weapon strength, damage, attack warnings and difficulty selection are unchanged.

## How the pair cooperates

The [solo roster](../project/campaign/sun_gate_guards.tscn) gives SunCourt and MarketBend two possible firing positions each. The guard getting hit keeps its existing attack. A nearby assigned partner that has yet to start a throw can flank. Shoot the helper first and the other guard still responds under the ordinary rules.

- The helper must see the player to choose a side. It picks the widest clear angle from the player's viewpoint, with at least 12° between the caller and the proposed position. The post must be in throwing range, at least 3 m from both the player and the caller and within a 10 m run.
- The [lane](../project/campaign/guard_lane.gd) checks capsule clearance along the approach and samples floor support at intervals of at most 40 cm. Movement still checks obstacles at each step. If neither side works, the guard takes the ordinary short approach.
- The guard commits to one route. It can pass behind a post without knowing where the player has moved. It needs sight again to start a throw and checks cover again at release.
- The helper lets its partner jump first. Once ready, it waits up to 1.25 seconds before starting its own normal warning. If the caller falls asleep, loses its shot or has already thrown, the helper can attack independently. Repeated hits never restart the plan. After the jump the guard retraces the run and resumes its patrol.

## Automated Linux verification

Godot 4.8 stable 6b1d9928d, Jolt and the Compatibility renderer. The [entrance test](../tests/sun_gate_pair.gd) uses ordinary keyboard and mouse events. Its aim and timing are more precise than a first-time player's.

| Medium entrance test | Result |
| --- | --- |
| One sidestep, then stop | The throws left the guards' hands 57 physics ticks apart (0.95 s). The second hit added 12% drowsiness. |
| Reverse after the second release | Neither throw connected. A further dodge during the close fight let the player clear both veterans with ten pistol body hits, two water left and 0% drowsiness. |
| Three headshots in 0.40 s | The first guard fell asleep before release. Its partner continued the attack and hit the stationary player. |

A separate comparison replayed the same five body shots and single sidestep with fixed timing on ab76bf0 and on this revision. Both runs reached the same player position. The earlier build had both projectiles in flight on the first release tick and dealt no damage. The new build caught the stationary player with the second throw.

The [24 market checks](../tests/flank_posts.gd) used staged starting positions. Moving the player 0.9 m across the gap between counters changed the selected side. A low obstruction on the preferred route forced the other side. Blocking both approaches or screening both lines of fire restored direct assistance. The tests also covered pausing, delayed throws from a fresh start and returning to patrol. The 24 patrol, 13 movement and 13 reinforcement checks passed, along with the live refill and pause demonstration.

### Full pistol runs

All three [Sun Gate sweeps](../tests/sun_gate_run.gd) cleared all 16 guards, the secret and both pearls. Shot counts include breaking the supply crate.

| Mode | Time | Pistol shots | Throws | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 143.7 s | 38 | 10 | 24% | 7 |
| Medium | 148.2 s | 52 | 17 | 36% | 2 |
| Hard | 148.4 s | 55 | 22 | 72% | 1 |

Peak drowsiness on each full sweep matched the previous round. The shorter Medium west route actually dropped from 48% to 24%. An alert player can move through the gap between attacks. This is evidence for a different dodge decision, with no general increase in measured difficulty.

The silent recording opens with two staged market views (0–11 s), then shows a single sidestep (11–17.6 s) and a moving pistol clear (17.6–30.75 s). It uses a temporary single-worker copy with lower shadow settings for software rendering. No recording settings ship in the project.

### Repeat the focused checks

Run from the repository root after importing the project.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/flank_posts.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/sun_gate_pair.gd -- stop
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/sun_gate_pair.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/sun_gate_pair.gd -- precision
```

## Outstanding manual Mac mini M1 verification

Check how easily the second guard can be seen in the entrance shadow, whether the pause between attacks feels natural with a mouse and whether both market routes leave room to retreat. Frame pacing on the reference Mac remains unmeasured.

## Next round

Keep ZA-SP20 for the Mogge trial. Once its solo warning and dodge work, pair one low approach with a Korrel to test cooperation between different attack types.
