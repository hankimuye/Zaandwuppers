# ZA-SP29 · Persistent pursuit

**2 January 2027 · Single-player combat**

A guard that spots the player or takes a hit stays in the fight until soaked or the attempt ends. Ducking behind cover freezes the last known position. Mobile guards close on that point, check nearby ground and circle back to search again. They can pick up a retreat across open ground beyond normal firing range. A jet hit reveals where the shot came from. A water bomb or rocket splash gives away the blast location.

The first sighting also sends nearby guards to investigate, even if the player never fires. The caller needs a clear line to the listener within three metres of its height. An investigating guard can pass the word on once it sees the player itself. Each guard can call again after 2.5 seconds. Near misses still raise a brief alarm and the existing paired flanks still respond to impacts.

| Bridge | Call radius | Unconfirmed report lasts | Search radius | Korrel pursuit speed |
| --- | ---: | ---: | ---: | ---: |
| Easy | 7 m | 1.4 s | 2.8 m | 2.05 m/s |
| Medium | 10 m | 4 s | 4.2 m | 3.75 m/s |
| Hard | 13 m | 8 s | 6 m | 5.75 m/s |

These report durations replace the search timeouts in [ZA-SP28.2](ZA-SP28.2.md). Once a guard confirms contact, the timer can no longer send it back to its beat.

Ground movement checks for solid floor and tries to skirt obstacles. A stalled guard changes the part of the area it searches. Pursuit is local to the same storey. A locked passage, a staircase or a complex detour can still separate the player and a pursuer. Wall climbers, stationary casters and the arena boss keep their positions or routes. A Pinnevoegel follows its assigned guard during a chase and can search independently after losing its partner.

## Verification

Godot 4.8 stable on Linux, headless, in an isolated project copy. Six focused suites passed 163 checks.

- [Pursuit](../tests/pursuit.gd) covered twelve seconds behind a Sun Gate wall and reacquisition in the open on all three settings. The Korrel kept searching without following the hidden player's movements or throwing blind. A separate encounter checked the first call, masonry, relay limits, near misses, a direct pistol hit and sleep.
- [Guard movement](../tests/guard_movement.gd) recorded a second Korrel joining the opening fight before the player fired. A stationary player at the test position took three hits in eight seconds, up from two.
- [Flank posts](../tests/flank_posts.gd), [watch](../tests/sun_gate_watch.gd), [reinforcements](../tests/reinforcements.gd) and [Pinnevoegel](../tests/pinnevoegel.gd) covered coordinated throws, relief runs and support behaviour.

Manual M1 verification is pending. Check how a human fares when multiple groups converge, how much room remains to refill, and frame pacing while several guards search.
