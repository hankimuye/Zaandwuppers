# ZA-SP09 · Pennant Run

**30 December 2026 · Sand Kingdom 1-4 · Playable prototype**

Press **Enter** on the Kiln Steps scorecard in the [island campaign](../project/island_run.tscn). For a fresh Medium run without saves, open [pennant_run_trial.tscn](../project/pennant_run_trial.tscn) and press **F6**. [Pennant Walk](ZA-SP08.md) remains available for practising the leap on its own.

## Pick a climb

The first Zaandwupper patrols alone in the mustering yard. Let it commit to its jump, step sideways, then turn to face it as it lands. The shell on the paving covers a missed dodge. The three-barrel rotary water gun is on the right.

- **West arcade.** Turn left beneath the striped arches. A pair of Drulepuuls can wake each other. Duck out through a gap between piers or use a reel of sailcloth to break sight. At the far end, two flights with red edges take you onto the north walk and up to the key.
- **East battlements.** Turn right and climb nine metres in one flight. A Zaandkieper can lob over the crest. Circle behind the blue storehouse, then cross the high bridge. Watch the thrower at the far end while the parapets restrict your sidestep.
- **Return.** Take the key beneath the forked sun flag. Step off the open edge between the green pennants, drop three metres, then take the two lower flights back to the twin blue domes. Only the key is required to leave.

The return stairs also work in reverse. Squeeze under the short saffron flags and look behind the low wall for a hidden ledge with a pearl. A second pearl sits at ground level between the mast foundation and the sea wall. Enter the dye stores under either battlement or drop into them from the return walk. The Bunting and Silk crates each hide a reserve pack.

## Layout and encounters

The [level](../project/levels/pennant_run.gd) has **10,911.56 m²** of connected walking area. The floor test samples the actual player capsule at 0.25 m spacing with crates intact and the exit shut. It follows stairs, counts overlapping storeys separately and ignores moving actors. The distant island towers are scenery.

The [roster](../project/campaign/run_guards.tscn) places 20 patrolling Korrels, seven sidestepping Zaandkiepers, five Drulepuuls and six Zaandwuppers. The jumpers stay on their own storeys. Two Korrel pairs can alert a partner within sight. The player can leave most guards behind. The [encounter](../project/campaign/run_encounter.tscn) provides five finite vats and ten renewable barrels, plus the renewable barrel at the entrance.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Compatibility, Jolt, 60 physics ticks per second. The [continuous routes](../tests/pennant_routes.gd) send keyboard and mouse events from spawn to scorecard. Each starts with the basic water pistol, twelve units of water and no carried gear. Attacks count visible attacks and warnings, including launches that miss. Water left includes any reserve. Times reflect a scripted player familiar with the layout.

| Run | Time | Travel | Shots | Attacks | Peak drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy arcade | 91.1 s | 315.4 m | 41 | 8 | 30% | 8 |
| Easy bridge | 72.5 s | 255.0 m | 30 | 7 | 0% | 8 |
| Medium arcade | 93.5 s | 315.4 m | 47 | 15 | 0% | 9 |
| Medium bridge | 73.5 s | 255.0 m | 32 | 10 | 28% | 9 |
| Hard arcade | 96.3 s | 315.4 m | 52 | 24 | 28% | 9 |
| Hard bridge | 74.9 s | 255.0 m | 36 | 13 | 46% | 8 |
| Medium full circuit | 258.2 s | 899.1 m | 96 | 34 | 70% | 12 |

The arcade route cleared 18 guards. The bridge route cleared 12 and saved about 20 seconds on Medium and Hard. The bridge player reached higher peak drowsiness on both settings despite facing fewer attacks. A well-timed sidestep avoided the first landing with the shell intact. The timing of a hit relative to a shield or a drink can change the peak substantially. These runs establish reachability and supply margins. Human play is still needed to judge difficulty.

**Water adjustment.** An early Medium bridge run ran dry on the descent. A six-unit vat now stands just beyond the bridge, on the left before the mast. The Medium player took five units there. The Hard arcade player used the last shot just before the first renewable barrel. A six-unit pack on the left inside the arcade allows for misses on that stretch.

The full circuit entered the dye stores first, climbed through the arcade, searched the ledge and crossed the blue battlements before returning to the gate. The scorecard recorded all 38 guards, one secret and two pearls in a single run.

- [48 floor, alert and objective checks](../tests/pennant_run_floor.gd) cover the area threshold, five stair flights, stacked routes, guard clearance, alerts between both Korrel pairs, exposed supplies, rotary pickup, locked gate, treasure and secret. Staged pickups also confirm the key opens the gate with zero kills.
- [51 island progression checks](../tests/island_progress.gd) include entering on Hard with the launcher selected, six water, two shield hits and 50% drowsiness. Disk reload and retry restore the entrance equipment. The rotary gun carries into the 1-5 test room and survives relaunch. World 2 stays locked until the fifth exit. The bridge save revision and original gateway trial are unchanged.

From the repository root, run the last command with `west` or `east` and a difficulty, or with `full medium`.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/pennant_run_floor.gd
godot --headless --path project --fixed-fps 60 --script ../tests/island_progress.gd
godot --headless --path project --fixed-fps 20 --script ../tests/pennant_routes.gd -- east medium
```

The tower foundation blocked sight between two guards in an early roster. The lower alarm pair now patrols the open aisle beneath the southern battlements. Both pairs passed a direct alert check. The full circuit uses the revised pairing. The six direct runs avoid the lower aisle and predate that adjustment.

The silent gameplay preview cuts between moments from a Medium bridge run. It uses Linux software OpenGL at 864 × 486, reduced shadow resolution and no multisampling. The scenery stills use separate cameras.

**Manual Mac mini M1 checks remain open.** Check frame pacing looking across the whole level, whether the two climbs and the return are clear on a first visit, and water margins with ordinary mouse aim.

**Proposed ZA-SP10 · Sandglass.** Build the last Sand Kingdom level around the narrowing waist of the glass. Test the exposed bridge and Drulepuul tunnels with the pistol. Verify that the fifth exit returns the player to the courtyard and opens the Underground Labyrinth after a reload.
