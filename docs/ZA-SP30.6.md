# ZA-SP30.6 · Bucket Bazaar and Kiln Steps

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

The [campaign pursuit changes](ZA-SP30.5.md) let Korrels follow the player between floors. The next question was where a second guard could get ahead. The most useful place in Bucket Bazaar proved to be the street underneath the walkway. In Kiln Steps it was the far end of each climb.

## Playing the two maps

**1-2 · Bucket Bazaar.** Take the key under the copper bucket. The high walk gives you room to fight. The gap beside it lets you drop to the street and race for the exit. On Medium and Hard, two existing patrols now cover this street together. Tanner can alert Haul to move towards the cistern. On the east approach there is a six-unit vat beside the palm before you turn the corner into the fishmonger's line of fire.

**1-3 · Kiln Steps.** The red workshops lead through the west furnace lane. The blue arcade leads up to the east bridge. Korrels can send help to the far end of either crossing on Medium and Hard. On Hard, one guard covers the flank at the top of the long staircase. Two throwers on the way down now engage at different points on the shelf. You can still dodge around them after pulling the lever.

The east approach now has 12 units of water before the arcade and six on the terrace. Try the drink after the arcade fight. The foyer and crown drinks sit a few steps off the direct path, so you can leave them for later. Both maps keep their original water totals, objectives, floor plans and guard counts. There is no kill quota.

**Renewable water.** A white wave wraps around blue and teal barrel staves wherever the game uses the shared barrel. Numbered vats keep their natural wood. Look down to dip the nozzle, then use the recharge binding. Weapon costs, difficulty, saves and refill mechanics are unchanged.

## Combat runs

Automated on Linux with Godot 4.8 stable `6b1d9928d`. The [route driver](../tests/route_comparison.gd) sends keyboard and mouse events against live guards. It knows the layout and aims for heads. Each route is a demonstration of a possible finish. Human accuracy, exploration time and perceived difficulty still need playtesting.

Both loadouts start awake without a shield or pack. The pistol starts full at 24. The carried pressure blaster starts at 18 via the normal entry gear object and retains the pistol. The routes allow different tactics, including skipping a risky refill and slipping past a pursuing guard. The columns count player shots, enemy launches and drowsiness at the exit. Every direct run finished.

| Map and approach | Difficulty | Pistol shots | Launches | Exit | Blaster shots | Launches | Exit |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Bazaar west | Medium | 20 | 10 | 20% | 10 | 15 | 44% |
| Bazaar east | Medium | 20 | 9 | 20% | 10 | 9 | 20% |
| Bazaar west | Hard | 25 | 24 | 56% | 12 | 35 | 56% |
| Bazaar east | Hard | 28 | 23 | 92% | 13 | 28 | 88% |
| Kiln west | Medium | 31 | 9 | 27% | 13 | 13 | 27% |
| Kiln east | Medium | 32 | 8 | 15% | 15 | 8 | 15% |
| Kiln west | Hard | 35 | 24 | 63% | 15 | 24 | 63% |
| Kiln east | Hard | 36 | 28 | 39% | 17 | 21 | 77% |

The blaster needed fewer shots on every route but spent more water. In the Hard east arcade run it used 51 units across four refills. The pistol used 36 across three. The pistol runner slipped past Ridge as the guard came down the stairs. The blaster runner fought Ridge and peaked at 90% drowsiness.

**Running dry.** The Hard west Bazaar blaster run skipped the exposed upper barrel, spent its final three shots on the walkway and left with zero water and 56% drowsiness. A [separate recovery run](../tests/market_recovery.gd) supplied those values to the existing entry gear constructor. Kiln Steps started at 12/24 and 50%. The runner filled up on the left, took the shell, fought the first guard and went a few steps right for the drink. The west climb and descent took the runner to the exit with 15 water and 65% drowsiness. This checks the transition values in live play without writing a save.

**Medium pistol sweeps.** The [Bazaar route](../tests/bucket_bazaar_run.gd) covered 805 m in 186 seconds, soaked all 24 guards and used 54 shots and six refills. The [Kiln route](../tests/kiln_steps_run.gd) covered 844 m in 208 seconds, soaked all 32 guards and used 76 shots and nine refills. Both opened a supply stack, claimed the pack, found the storeroom and collected the two pearls on that circuit. Separate walking checks cover all four pearls on each map.

## Can you sprint past everyone?

These eight runs moved through the objectives without shooting or refilling. The Bazaar runner took the short drop. The Kiln runner pulled the lever and tried to descend the shelves. Falling asleep is a measured outcome only in sprint mode. It fails every combat run.

| Route | Medium exit | Hard exit | Hard launches |
| --- | ---: | ---: | ---: |
| Bazaar west | 20% | 44% | 35 |
| Bazaar east | 20% | 68% | 52 |
| Kiln west | 27% | Asleep after the lever at 35 s | 50 |
| Kiln east | 39% | 85% | 68 |

Before moving the two Bazaar patrols, the Hard sprints ended at 20% west and 56% east. The drop alone costs 20 points. The shortcut remains rewarding for someone who knows the street. On the east Kiln descent a guard blocked the straight line. Sidestepping left on the first shelf let the runner escape. Keep these options open. The 92% finish with the pistol on the east Bazaar route leaves little margin for a missed shot, so feedback from a human run matters before raising pressure again.

The accompanying 24.6-second gameplay recording shows the Hard west Bazaar drop followed by the Hard east Kiln arcade during tuning. The second excerpt uses the game's blaster and refill sounds synchronised to the five shots and one refill. The no-fire excerpt is silent.

## Focused verification

- [Three crossings](../tests/market_interceptions.gd) passed 18 checks over nine staged runs. With full rosters, Haul, Bead and Balcony moved to cover their respective lanes on Medium and Hard. Easy assigned no helper.
- [Water access](../tests/market_refills.gd) passed at all seven Bazaar and ten Kiln stations. With combat frozen, a connected standing position on the 0.25 m grid allowed a dip and the expected transfer at each clear rim.
- [Bazaar](../tests/bucket_bazaar.gd) passed 22 checks with 11,750.12 m² connected. [Kiln](../tests/kiln_steps.gd) passed 34 with 9,745.31 m² connected. Both retain locked gates, a secret, four pearls and a finish without compulsory kills.
- The [roster check](../tests/difficulty_rosters.gd) caught a patrol clipping the pottery rack. Shortening Shard's beat to 1.35 m cleared it. The check and the Hard east replays passed. The [Bazaar throw timing check](../tests/bazaar_tempo.gd) passed on all three difficulties.

After importing the project, run selected checks from the repository root with a disposable Linux profile. Substitute west or east, medium or hard and pistol, carry or sprint. Use full medium for a pistol sweep.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
run_market_check() {
    local suite="$1"
    shift
    godot --headless --path project --disable-render-loop --single-threaded-scene \
        --fixed-fps 30 --script "../tests/$suite.gd" -- "$@"
}
run_market_check market_interceptions
run_market_check market_refills
run_market_check market_recovery
run_market_check bucket_bazaar_run east hard pistol
run_market_check bucket_bazaar_run west hard sprint
run_market_check kiln_steps_run east hard carry
run_market_check kiln_steps_run full medium
```

**Manual Mac mini M1 verification remains open.** Check whether the white wave reads from the back, the second thrower gives enough warning and the east Bazaar fight feels fair with ordinary aim.

**Proposed ZA-SP30.7.** Finish the Sand Kingdom pass in Pennant Run and Sandglass. Compare pistol and carried gear, try entering low on water and check the route through the finale back to the courtyard. Lost Slippers remains the next new map.
