# ZA-SP30.7 · Pennant Run and Sandglass

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

The [previous pass](ZA-SP30.6.md) introduced coordinated ambushes in Bucket Bazaar and Kiln Steps. Pennant Run and Sandglass now each have two defended crossings. On Medium and Hard, a Korrel who sees you running into a crossing can call a nearby guard to the other end. Easy keeps ordinary pursuit. Each helper has to get there on foot.

## Playing the finale

**1-4 · Pennant Run.** Sidestep the first leap and decide whether to climb the blue ramp or take the longer west arcade. On the high walk the Korrels can catch you at the bend. The waterpack on the approach lets you run by the barrel there. In the arcade the two Drulepuuls now rush from staggered positions. Look for the pack and a drink on your way in, and double damage as you turn towards the north stairs. The signal mast marks two destinations at different heights. Take the key on top and return to the exit underneath.

**1-5 · Sandglass.** A coral shell at the first descent helps when the patrol joins in from the side. The high bridge is shorter but exposes you to the east squad. The lower gallery offers more water and two pairs of charging Drulepuuls. Both approaches reach the gold dial. The key alone leaves the gate locked. Descend past the teal pillars and pull the bell lever below the start.

The new passages under the ground floor are optional flanking routes. In Sandglass the gallery on the way to the dial is a separate, higher route. The encounters retain their existing roster sizes, pickup totals, weapon costs, checkpoint limits and objectives. Every gate can open with guards still awake.

## Live combat

The [Pennant Run](../tests/pennant_routes.gd) and [Sandglass](../tests/sandglass_routes.gd) checks use the same [driver](../tests/route_comparison.gd) as Bucket Bazaar and Kiln Steps. It sends movement, aim, fire and recharge inputs against live enemies from spawn to the gate. The pistol starts with 24 water. The carried pressure blaster starts with 18 and costs three units a shot. Neither loadout starts with a shield or pack. The driver knows the map and aims for heads. These runs test feasibility. They cannot establish how forgiving a first playthrough feels.

The table records individual finishes during tuning. Some runs precede the last pickup adjustments. The optional all-guard sweeps were outside this pass. An attack counts once when a guard starts a launch. A lower shot count can reflect a different choice of fights as well as a more powerful weapon.

| Map and approach | Difficulty | Weapon | Shots | Water spent | Attacks | Peak drowsiness | At gate |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: |
| Pennant west | Medium | Pistol | 43 | 43 | 24 | 47% | 27% |
| Pennant east | Medium | Pistol | 32 | 32 | 21 | 84% | 69% |
| Pennant west | Hard | Pistol | 47 | 47 | 66 | 77% | 57% |
| Pennant west | Hard | Blaster | 22 | 66 | 55 | 88% | 69% |
| Pennant east | Hard | Pistol | 30 | 30 | 37 | 57% | 49% |
| Pennant east | Hard | Blaster | 12 | 36 | 42 | 73% | 53% |
| Sandglass bridge | Medium | Pistol | 57 | 57 | 27 | 68% | 0% |
| Sandglass bridge | Medium | Blaster | 23 | 69 | 23 | 24% | 0% |
| Sandglass gallery | Medium | Pistol | 67 | 67 | 55 | 76% | 54% |
| Sandglass bridge | Hard | Pistol | 60 | 60 | 46 | 84% | 0% |
| Sandglass bridge | Hard | Blaster | 25 | 75 | 44 | 96% | 0% |
| Sandglass gallery | Hard | Pistol | 67 | 67 | 92 | 78% | 42% |
| Sandglass gallery | Hard | Blaster | 28 | 84 | 103 | 81% | 63% |

The Hard west route in Pennant Run used two refills with the pistol and four with the blaster. On the east side the Hard runner cut straight across the mast, slipping past two guards. That helps explain the lower peak compared to the Medium pistol run.

On the Medium bridge both weapons soaked 23 guards. The blaster saved 34 shots and spent 12 more water. The Hard blaster route reached 96% before the drink at the far end of the bridge. That leaves too little room for a mistake to justify another increase in enemy strength without a human playtest.

On the Hard gallery run the guards kept firing after the key pickup. The pistol runner fell asleep when stopping to fight on the teal terrace. Cutting straight across to the stairs and saving the last few shots for the bell worked. In 112 seconds the guards launched 92 attacks, twice as many as on the Hard bridge pistol run. The blaster let the runner soak the jumper from the stairs before stepping onto the dial. Both gallery runs finished with 28 guards soaked out of 55.

## Focused Linux checks

- [Pennant Run](../tests/pennant_run_floor.gd) and [Sandglass](../tests/sandglass_floor.gd) passed floor and objective checks including the four pearls on each map and a finish without compulsory kills. Connected area on the 0.25 m grid measured 11,060.81 m² and 12,610.62 m² respectively. A local copy of the [refill probe](../tests/market_refills.gd) with the map list changed to Pennant Run and Sandglass found a clear rim and a usable standing position at all 38 stations.
- The [roster checks](../tests/difficulty_rosters.gd) for slots 4 and 5 counted 38/41/45 and 48/51/55 guards respectively on Easy/Medium/Hard. Moving the mast barrel clear of Vane and moving Pennant and Piston off scenery cleared the Hard spawn checks.
- The [four crossings](../tests/kingdom_interceptions.gd) were tested from a running start with all three rosters. Helpers moved to cover the opposite ends on Medium and Hard. Easy assigned none.
- [Entry recovery](../tests/kingdom_recovery.gd) started each map on Hard with a carried blaster, zero water and 80% drowsiness on the previous map. Each checkpoint restored 12/24 water and limited drowsiness to 50%. Both runners filled up on the left, collected the shell and soaked the first jumper.
- The Sand Kingdom section of [island progression](../tests/island_progress.gd) checked Hard saves, restores and retries, the locked second door after Pennant Run, Sandglass returning to the peaceful courtyard and the new pistol on entering Chalk Shaft. This staged transition check uses a disposable profile.

From the repository root after import, use a temporary Linux profile. Substitute west or east for Pennant Run and bridge or tunnels for Sandglass.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
run_kingdom_check() {
    local suite="$1"
    shift
    godot --headless --path project --disable-render-loop --single-threaded-scene \
        --fixed-fps 30 --script "../tests/$suite.gd" -- "$@"
}
run_kingdom_check kingdom_interceptions
run_kingdom_check kingdom_recovery
run_kingdom_check pennant_routes east hard pistol
run_kingdom_check sandglass_routes bridge medium carry
run_kingdom_check sandglass_routes tunnels hard pistol
```

**Manual Mac mini M1 checks remain open.** Try the west arcade with ordinary aim, check whether you can spot reinforcements at the gold dial and see how easily you can tell the gallery from the new tunnels below the ground floor.

**Next campaign round · ZA-SP31.** Build [Lost Slippers](ZA-SP30.md) in the Kingdom of Dreams, with matching slipper arches across two floors.
