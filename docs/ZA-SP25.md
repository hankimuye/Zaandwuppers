# ZA-SP25 · Bell Foundry

**31 December 2026 · Sunken World 3-3 · Playable prototype**

Press **Enter** after Shell Breakwater to bring your gear. For a fresh Medium run, open [bell_foundry_trial.tscn](../project/bell_foundry_trial.tscn) in Godot 4.8 and press **F6**. If you arrive low on water, the first refill is four metres to the left. The pressure blaster is on the right.

## Across the foundry

The first Ouwe logger has the apron to himself until you close on the smaller guards. Jump as his forepaws land, then aim at his lowered face when the eyes go blue. Four more guard the routes, the bell and the return. Each of those four can call a veteran Korrel. Watch for the helper while the heavy recovers.

- **West arcade.** Follow the turquoise paving around the casting pits. You can climb the gallery for the rotary gun or pass beneath it. The covered aisle leaves little room for a sidestep when a Beddezeiker starts rolling. The open pit edge gives you space to jump a sand wave. The double barrel is near the south arch.
- **East casting deck.** Look behind the red arch for the water-bomb launcher. Take the stairs six metres up, then change sides around the brickwork. Check the wall above the first bend. A pearl sits on the far corner of the deck before the descent.
- **Crossings.** The turquoise arch spans the west channel. Farther north, a red stair joins the middle lane to the east deck. You can switch routes before taking the key. The rails stop sand waves and keep players out of the molten metal.
- **Great bell.** The key lies on the paving below the bell. The west stair leads under the rim, then a second flight climbs to a landing inside, twelve metres above the yard. The secret and second pearl are up there. The rocket launcher is behind the tower on the ground.
- **Return.** Taking the key swings the clapper for four seconds and raises the central shutter in 1.8 seconds. Follow the gold bands and weave around the two brass rails between the pits, or retrace a cleared route. The exit is behind the starting point. Only the key is required.

## Scale and opposition

The connected floor measured **10,429.25 m²** on a 0.25 m grid from spawn, with the shutter closed and crates intact. The survey counts walkable layers separately. It excludes the casting beds and scenery outside the rails. The [layout](../project/levels/bell_foundry.gd), [guard placements](../project/campaign/bell_foundry_guards.tscn) and [solo objectives and supplies](../project/campaign/bell_foundry_encounter.tscn) remain separate.

| Guard | Count |
| --- | ---: |
| Veteran Korrel | 18 |
| Zaandkieper | 14 |
| Drulepuul | 12 |
| Zaandwupper | 9 |
| Ouwe logger | 5 |
| Beddezeiker | 3 |
| Druul apien | 2 |
| Mogge | 2 |
| **Total** | **65** |

There are two Mogge–Korrel patrols in addition to the four heavy pairs. The two pairs of Korrels near the starting arches share alarms. All five upgrades are available. Fifteen crates hide supplies. Four of the 40 refill points hold twelve units each. The rest are renewable.

## Automated Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, Compatibility project. The [input driver](../tests/bell_foundry_routes.gd) follows known paths and aims for heads. It sends keyboard and mouse events to a fresh session. It uses only the basic pistol, with no other guns collected. Times are simulated. Attacks count visible starts, including waves. Peak drowsiness excludes hits stopped by shields. Water includes reserves.

| Route | Mode | Time | Distance | Pistol shots | Attacks | Peak drowsiness | Water left |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| West | Easy | 146.2 s | 344.8 m | 87 | 27 | 28% | 12 |
| West | Medium | 159.3 s | 350.2 m | 114 | 39 | 56% | 11 |
| West | Hard | 171.8 s | 362.2 m | 125 | 52 | 50% | 10 |
| East | Easy | 174.6 s | 409.7 m | 97 | 28 | 28% | 12 |
| East | Medium | 191.8 s | 415.3 m | 124 | 43 | 40% | 11 |
| East | Hard | 205.2 s | 424.6 m | 135 | 53 | 50% | 11 |
| West and bell | Medium | 182.9 s | 449.8 m | 121 | 39 | 56% | 11 |
| Full sweep | Medium | 411.4 s | 1,062.7 m | 225 | 77 | 42% | 16 |

The direct west route cleared 29 guards, the east route 33 plus the deck pearl. The bell detour cleared 31 and registered the secret and its pearl. On Medium the west and east runs used 13 and 16 refills respectively. The east Hard run reached the key fight with 16 units and had two left after the pair. The barrel beneath the bell gives the player a chance to refill before the return.

The full sweep cleared **65/65 guards, 1/1 secret and 2/2 pearls**. It explored the upper west gallery from the far stairs, climbed inside the bell, cleared the return lane and then looped back up the east deck before exiting. The runner refilled 33 times. The extra stops changed the timing of the later patrols.

An early west approach put the runner in sight of a Zaandkieper during the key fight. Both Medium and Hard attempts ended in sleep. Picking up the reserve and closing along the tower kept that fight manageable. The west Medium run reached a higher drowsiness peak than Hard despite facing fewer attacks. Timing and the line taken around cover matter. These observations cannot establish human difficulty.

A separate no-fire experiment exposed a straight sprint from the key to the exit. A Medium runner finished in 52.4 seconds with 30% peak drowsiness and two shield charges. Moving two shields and three drinks to the sides removed the free protection but left the peak unchanged. Two low rails now extend out from opposite sides. A runner that steered around them still finished in 55.1 seconds, this time with 48% peak drowsiness and no shield left. A clean escape remains possible. Keep the key-only rule and check the risk with human players before adding more guards.

The [177 layout checks](../tests/bell_foundry_floor.gd) include seven flights, stacked floors, climbing lanes, crate and refill access, rail collision at wave and jump heights, alarms in both directions for six mixed patrols, the shutter, clapper, pause, reload, both pearls, the secret and a key-only finish. The floor and progression checks place the player at the boundaries under test.

The [191 progression checks](../tests/island_progress.gd) include entry from Shell Breakwater on Hard, retry, disk resume, replay isolation, gear carry into the temporary 3-4 encounter and the fourth hall staying locked. The island checkpoint revision and original gateway trial saves are unchanged.

Run from the repository root in an isolated test profile.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/bell_foundry_floor.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 20 --script ../tests/bell_foundry_routes.gd -- west medium
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/island_progress.gd
```

Choose `west` or `east` with `easy`, `medium` or `hard`. Use `bell medium` for the optional climb or `sweep medium` for the full score.

## Outstanding manual Mac mini M1 checks

Check whether a first-time player reads the colour split and both crossings, notices the shutter opening and finds the inside stair. Compare the supported slams on the raised deck and in the central lane with carried weapons. Measure frame times looking across all four casting pits and during the bell swing. The Linux recordings use software rendering and do not measure M1 performance.

## Next round

**ZA-SP26 · Funnel Court, 3-4.** Build the drained basin around the existing Zaandskipper. Test whether a player can read the forming funnel and interrupt it with the pistol. Put a waterpack behind a drain and verify the handoff from Bell Foundry to 3-5.
