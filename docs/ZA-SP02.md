# ZA-SP02 · Sun Gate under fire

**30 December 2026 · Sand Kingdom 1-1 · Layout revision 2**

Sun Gate works as a short first castle level. The market gives a player using the water pistol a string of close fights. The east side rewards seeing a guard early and using the pressure blaster at range. The return across the rooftops gives a clear view of the exit and one last choice between fighting and slipping past. The most interesting change of pace comes from dropping behind the west stairs, finding the pearl store and approaching the gallery again from the east.

**Pacing is still provisional.** Either direct combat route sees seven of sixteen Korrels. A runner who knows the way can cross the entire map without taking a hit. The optional circuit more than doubles the travel distance, but the rear lanes still have long stretches between decisions. Keep the quick finish available. Before repeating this design in another level, watch whether new players notice the side paths and choose to explore. The [floor target](ZA-SP01.md) alone cannot answer that question.

## What changed after the first runs

On the ZA-SP01 build at `a81d4ac`, continuous combat routes finished in 50.7 seconds from the west and 50.0 from the east. West used the basic pistol and finished with six water. East picked up the blaster and had just one unit left, too little for a blaster shot. Both crossed the lower court on the way home. The revised runs use a different return and pickup sequence, so the timings are descriptive.

- **Find the stairs.** Coral steps point through the fruit stalls. Teal steps lead into the longer eastern firing lanes. The same markings continue underfoot and on the stairs. Moving an awning clears the western turn. Low counters and a breakable crate give cover.
- **Choose a weapon.** The pressure blaster now sits 2.5 metres to the right of the centre line, visible before the split. Walking straight ahead keeps the basic pistol. Two body hits with the pistol and one with the blaster both cost two units per Korrel. A pistol headshot saves one.
- **Water.** The three numbered vats face the approach. West offers six units, east three and the court below the bridge twelve. The entrance barrel remains renewable. A second renewable barrel behind the gallery key gives a player who has used up the stair vat a way to prepare for the return. Aim into the water, let the muzzle dip and press **E**.
- **Encounters.** A guard was inside the rear wall. Two others overlapped awning posts. All three now stand clear. Four additional Korrels cover the market bend, inner east lane, rear waterpack and high crossing. The roster grew from twelve to sixteen, with no change to attack timing, damage or detection rules.
- **Return.** A 40 m bridge leads from the gallery over the divider. Follow the gold chevrons toward the windmill, which starts turning with the key. Step off the end or drop through the side openings to keep exploring. The lower arcade remains open. The key is the only exit requirement.
- **Optional finds.** Look for three turquoise diamonds. At the west end of the gallery, descend to the outside of the arcade. Go around the short wall into the storeroom for the first pearl. The second is beyond the eastern practice targets near the south wall. Each has its own score entry.

## Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, 60 physics ticks per second. The [route test](../tests/sun_gate_run.gd) drives the actual F6 scene with keyboard and mouse events from spawn to the results screen. It knows the waypoints and aims at live guard positions. It never sets the player's transform, inventory, health, gate state or scores. It uses no jumps. Times include the opening look, turns, waits and refills and exclude the final scorecard hold. They measure scripted play, with no allowance for learning the layout.

| Route | Time | Travel | Shots | Sand throws | Peak drowsiness | Water left | Kills / secrets / treasure |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| West · starter | 55.5 s | 233.3 m | 14 | 4 | 0% | 10 | 7 / 0 / 0 |
| East · starter then blaster | 54.1 s | 238.4 m | 8 | 2 | 0% | 10 | 7 / 0 / 0 |
| Full circuit · starter | 133.2 s | 543.2 m | 38 | 10 | 20% | 4 | 16 / 1 / 2 |
| Key and exit only | 38.3 s | 224.7 m | 0 | 12 | 0% | 12 | 0 / 0 / 0 |

The shell absorbed the opening throw on all three combat routes. West reached the six-unit vat with two left and the gallery barrel with six. East reached the three-unit vat with four left and the gallery barrel with three. Both topped up to twelve on the gallery and spent two at the crossing. A skipped refill or a few misses can still leave a player short on the climb. Korrels throw at the position held on release, which explains why a moving player can evade twelve throws.

The full circuit broke the tall entrance crate with six pistol shots and took its pack. Waiting at the market bend allowed a sand hit. The west gallery drink restored full wakefulness. The route took the west pearl, used eight units from the large vat, reached the rear waterpack, climbed the east stairs and returned across the bridge before collecting the east pearl. The final screen showed **100% in all three categories**. The two direct runs scored 43% kills and zero discoveries. No save was loaded or written.

The [floor and gate check](../tests/sun_gate.gd) passed all 13 checks, including a new test for guard capsules intersecting scenery. It measured **9,606.31 m²** of connected floor on the existing 25 cm grid with the gate shut and crates intact. Its separate position checks still move the player directly. The [courtyard objective check](../tests/level.gd) passed all 12 checks after the shared gate signal was added.

From the repository root, choose one route or run the focused set.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/sun_gate.gd
for route in west east full rush
do
    godot --headless --path project --fixed-fps 24 --script ../tests/sun_gate_run.gd -- "$route" || exit 1
done
```

The silent gameplay recording follows the west route. Linux software rendering used Compatibility at 960 × 540, 24 fps with reduced shadow settings and MSAA disabled in the capture copy. The project retains its normal 1280 × 720 settings. Recording speed says nothing about Mac performance.

## Scope and next round

The [shared map](../project/levels/sun_gate.gd) owns the bridge, landmarks and cover. The [encounter](../project/campaign/sun_gate_encounter.tscn) and [roster](../project/campaign/sun_gate_guards.tscn) still own solo content. The gate emits a tick while the session advances the unlocked exit, so the mill stops with pause or completion. The HUD reads the scene's two hints and keeps the earlier defaults elsewhere. F5, gateway trial encounters, checkpoint files and translation support are unchanged.

**Manual Mac mini M1 review remains open.** Check whether a first-time player sees the fork before reaching the divider, recognises the mill after turning from the key, spots the pearl clues and can dip the gun comfortably. Time an unassisted first clear and an exploration run. Check mouse feel and frame pacing looking along the bridge and through the market.

**Proposed ZA-SP03 · From the Bult to the dyke.** Build the first playable stretch of the fictional island opener. Show the giant sandcastle in Het Verdronken Land from the starting viewpoint. Let a first-time player dodge one Korrel, refill in shelter and find the lower causeway by sight. Verify the route with the pistol. Keep this an isolated part of the island until the full level, hall transition and production checkpoints have their own checks.
