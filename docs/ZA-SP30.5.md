# ZA-SP30.5 · Campaign pursuit and weapon balance

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

[Midnight Nursery](ZA-SP30.2.md) established how to follow a player between floors. The [weapon trial](ZA-SP30.3.md) changed the tank and the blaster. All 17 full-size levels now use both changes, whether started from the menu or opened directly with F6. The three temporary encounters at 4-3 through 4-5 also use the campaign guns when entered from the island. The practice yard remains peaceful. The separate gateway trial keeps its original rules and saves.

## What a guard can learn

A patrolling Korrel that sees you take a staircase can follow you up or down. One takes the stairs at a time. On Medium and Hard, a free guard on the destination floor can move to one side of the landing to intercept you. Break sight and change direction. The helper has a report of where you were. It must see you before it can aim a throw.

| Bridge | Pursuit speed | Search on a report alone | Landing cover | Noise distance multiplier |
| --- | ---: | ---: | ---: | ---: |
| Easy | 2.05 m/s | 1.4 s | None | 0.65 |
| Medium | 3.75 m/s | 4 s | 3 s | 1 |
| Hard | 5.75 m/s | 8 s | 4 s | 1.25 |

Confirmed contact lasts for the attempt. Weapons 2–6 can draw one free Korrel towards the firing position within 18 m on Medium. A launcher impact can do the same within 24 m. The guard checks the route around cover, and an investigator cannot relay the noise to a chain of allies. An empty trigger stays quiet. The pistol can still raise the alarm through a sighting, near miss or hit. Turning the volume down has no effect on enemy hearing.

The [stair builders](../project/levels/courtyard.gd) supply both ends of each flight. The [watch](../project/campaign/korrel_watch.gd) chooses a clear approach beside refill barrels. It connects nearby landings over supported ground. Both ends are checked when the guard commits, so a Korrel waits for Crown Reef's causeway to rise. Sun Gate adds two gallery crossings. Midnight Nursery retains its own paths around the ship and across the moving rail.

This extends pursuit for patrolling Korrels. It does not give every creature a route through every maze. Other species keep their movement and attacks. Enemy counts, health, item positions and the playable geometry are unchanged.

## Water and weapons

The shared tank holds **24** units. A pack adds up to six and pays first. The HUD shows the complete shots available for the selected weapon. The double barrel spends once for both jets. Direct explosive hits apply their damage once.

| Weapon | Body soak | Head soak | Water per shot | Full tank | With full pack |
| --- | ---: | ---: | ---: | ---: | ---: |
| Water pistol | 1 | 2 | 1 | 24 | 30 |
| Pressure blaster | 3 | 6 | 3 | 8 | 10 |
| Double barrel | 2 per jet | 4 per jet | 3 | 8 | 10 |
| Water bomb | 4 | 4 | 8 | 3 | 3 |
| Rotary water gun | 1 | 2 | 1 | 24 | 30 |
| Water rocket | 6 | 6 | 12 | 2 | 2 |

The blaster reaches 20 m and can put a regular Korrel to sleep with one body hit on Medium or two on Hard. Both jets together deliver four points at close range. Doubling launcher costs keeps a tank at three bombs or two rockets. A six-unit pack alone no longer pays for a rocket.

Numbered vats still contain 3, 6 or 12 units. A renewable barrel fills the tank in one dip. Swimming restores 12 units per second and leaves the pack alone.

Within a world you carry at least 12/24. Entering a new world gives you a full pistol. Old saves keep their fill ratio, so 9/12 becomes 18/24. Hero-bound saves allow half steps in the existing water field. This lets 17/24 round-trip as 8.5 twelfths. **Earlier builds cannot load a checkpoint containing a half step.** The original gateway records still require whole units. Hero, bridge, gear and replay rules are unchanged.

## Automated Linux playthroughs

The comparison build was [ZA-SP30.4](https://github.com/hankimuye/Zaandwuppers/commit/da1f72c823bfcbd0708bcac06dec8ec731fec375). The [Sun Gate runner](../tests/sun_gate_run.gd) uses movement, aim, fire and refill inputs from the entrance through the exit. It uses only the pistol on the west route and also takes the blaster on the east. The routes use comparable plans with timing adjusted for combat. Throws count attack starts. The drowsiness column measures what actually got through by the exit. At 100% the attempt fails.

| Sun Gate route | Shots now | Water spent now | Throws before → now | Gallery climbers before → now | Exit drowsiness before → now |
| --- | ---: | ---: | ---: | ---: | ---: |
| Medium west | 23 | 23 | 10 → 12 | 0 → 1 | 63% → 75% |
| Medium east | 15 | 27 | 9 → 11 | 0 → 1 | 51% → 39% |
| Hard west with drink | 27 | 27 | 18 → 18 | 0 → 0 | 71% → 71% |
| Hard east | 19 | 33 | 16 → 35 | 0 → 2 | 87% → 87% |

On Hard east, Keeper and FiringLane reached the gallery. The run lasted 72 seconds and left 12 of 21 guards awake. On Hard west, skipping the drink saved 3.3 m and 1.6 seconds but left the player at **99%**. The drink makes that route much more forgiving. On Medium, both routes also worked with just the entrance refill. The player reached the exit with 16 units west and 12 east. The usual three stops look generous for these direct runs.

On Hard in [Midnight Nursery](../tests/midnight_nursery_run.gd), the direct route took 53 seconds and eleven pistol shots. Drowsiness peaked at 83% and ended at 43%. Only two enemies fell asleep. In a separate test, stopping exposed on the upper bridge after sprinting past the opposition ended the attempt in 2.43 seconds. Three ground-floor guards had climbed. Fighting the opening pair first allowed the player to survive three seconds of exposure at 84%. A separate four-guard encounter exhausted eight blaster shots in 2.52 seconds and put three guards to sleep.

The east stairs punish a careless retreat. A runner can still bypass much of a crowded room. Test what guards can cover along the actual objective route before increasing health or numbers.

The accompanying 11-second comparison starts at the foot of the east flight on Hard in each build. It uses the full roster and the same backwards retreat. The five shots in the second take use the game's pistol sound synchronised to the firing ticks. The clip illustrates one staged encounter, separate from the complete runs above.

## Focused checks

- [Campaign pursuit](../tests/campaign_pursuit.gd) passed 233 checks. All 470 patrolling Korrel placements across the 17 Hard rosters received routes. A controlled guard followed a last sighting over each of 88 stairways in both directions with live collision. The 176 traversals include checks for continuous movement, release and no blind fire. Separate cases cover the causeway, interception by difficulty and investigation around a wall.
- [Campaign balance](../tests/campaign_balance.gd) passed 37 checks covering 20 slots, the six weapons, HUD, vats, checkpoint bounds and standalone trials.
- [Island progression](../tests/island_progress.gd) passed 283 checks through the 4-3 checkpoint. Swimming passed 20, menu saves 23, gateway saves 23, Nursery balance 25, Nursery hunt 59 and Sun Gate watch 24. Three earlier bridge saves imported successfully.
- Seven Sun Gate runs finished. The two combat maps above provide early and late samples. The other fifteen maps still need encounter playthroughs under these rules.

After importing the project, run from the repository root with a disposable Linux profile.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
run_campaign_check() {
    local suite="$1"
    shift
    godot --headless --path project --disable-render-loop --single-threaded-scene \
        --fixed-fps 30 --script "../tests/$suite.gd" -- "$@"
}
run_campaign_check campaign_pursuit
run_campaign_check campaign_balance
run_campaign_check sun_gate_run west hard drink
run_campaign_check sun_gate_run east hard
run_campaign_check midnight_nursery_run hard
```

**Manual Mac mini M1 verification remains open.** Check how clearly the second guard announces itself, whether the drink is easy to spot during the fight and how the first pursuit feels on the busiest stairs.

**Proposed ZA-SP30.6.** Check Bucket Bazaar and Kiln Steps with the pistol and carried gear on Medium and Hard. Look for an uncovered sprint to the objective and a safe refill after a bad fight. Adjust individual encounters where the runs show a problem. Lost Slippers remains the next new map.
