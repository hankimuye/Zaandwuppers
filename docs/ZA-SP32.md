# ZA-SP32 · Last Chime

**2 January 2027 · Kingdom of Dreams · 4-4**

[Last Chime](../project/last_chime_trial.tscn) follows [Lost Slippers](ZA-SP31.md). Continue from 4-3 to bring your character, difficulty and gear, or press **F6** in the trial scene for a fresh pistol on Medium. Nineteen of the twenty realm maps now have full-size prototypes. The last slot still uses a temporary encounter.

## The climb

Follow the gold runner west, around the gear pedestal and up to the golden key. The stairs behind the gold diamonds lead under the west court. A pair of Korrels patrol the cellar even on Easy.

The red stair climbs inside the tower. The turquoise stair climbs the east terrace. Pull the handle on either first landing with **E**. Both move together and the big clock runs from 11:05 to 11:55. The key and handle work in either order. The inner route turns back on itself, with cover between fights. Outside, the next stair is straight ahead, but the balcony gives enemies a longer shot. Cross between the routes at 6, 12 or 18 metres.

Look behind the clock face on the second landing for five moving gears, a pearl and a golden shield. The scoped water rifle lies a few steps east along the same shelf. Other pearls are in the cellar, the north court, the winding gallery, the outer landing and the belfry. All six are optional. The map has ten breakable supply crates, 25 renewable refill points including the start barrel, and pickups for weapons 2–7.

## Defend the dial

The blue carpet joins the two climbs under a bronze bell. With the key and clock ready, spend **four seconds** on the dial. You can dodge within its six-metre diameter. Step out to take cover and the hands pause. Step back to continue. At midnight the clapper swings, the circle turns turquoise, and the gate opens to the north. Cross the threshold to score.

Four Pinnevoegels tend veteran Korrels. A splash can interrupt a rescue. Seven Zaandskippers cast sandstorms, including one next to the bell. Watch for the ring around your feet and hit the narrow base of the funnel during the warning. Three Zaandwuppers, two Kraolesketers and a Zaandkieper join the patrols. Easy, Medium and Hard have 34, 40 and 46 Korrels respectively, for **51, 57 and 63** active enemies. On Medium and Hard a partner can move to cut off the west key lane, the upper gallery or the belfry crossing.

The first Medium probe dashed across the circle and reached the exit with two shots. We moved several shields off the direct line and gave the dial its four-second turn. The player can still evade most guards and complete the objective without clearing the room.

## Implementation

- [Court](../project/levels/last_chime.gd) owns the solid geometry, cellar, six upper flights, stair rail lights and [floor inlay](../project/levels/chime_floor.gdshader). The physical backing of the clock stays in the wall. Solo rewards and progression live in the [encounter](../project/campaign/last_chime_encounter.tscn).
- [Clock](../project/levels/chime_clock.gd), [plate](../project/levels/chime_plate.gd) and [bell](../project/levels/chime_bell.gd) expose their poses to the [objective](../project/campaign/chime_objective.gd). Only feet on the plate within 20 cm of its elevation count. Once the turn completes, the clapper uses the strike timing from Bell Foundry. The door opens independently of audio playback.
- The [watch](../project/campaign/chime_watch.gd) can send a free sentry to investigate the operated handle or the bell on its own floor. This works even with sound muted. The [peal](../project/player/water_audio.gd) uses a low hum, detuned partials and a short impact through the effects bus.
- The campaign uses slot 19 and the existing checkpoint format. Retry and reload start a fresh attempt. Replay leaves the saved entry to 4-5 intact. The original gateway trial and deathmatch are unchanged.

## Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt and isolated user directories. Captures use Compatibility with software OpenGL.

| Scope | Result |
| --- | --- |
| [Floor](../tests/last_chime_floor.gd) | 126 checks. The 25 cm survey reached 13,573.19 m² of connected walking surface with the gate shut and crates intact. It checked the crossings, lever approaches, starter jet access to the crates, all guns, vats, six pearls and the secret. |
| [Campaign](../tests/chime_progress.gd) | 33 checks. Staged 4-3 to 4-5 with Naatjen on Hard. Both handles, both orders, wrong floor, near miss, pause and resume, strike timing and sound reports, exit crossing, retry, reload, replay isolation and rifle carry. |
| [Encounters](../tests/chime_interceptions.gd) | Three safe opening seconds on Hard, four butterfly rescues including two interruptions, three storm interruptions and three defended crossings across all difficulties. |
| [Rosters](../tests/difficulty_rosters.gd), [pursuit](../tests/campaign_pursuit.gd) and [passage](../tests/campaign_passages.gd) | Focused on slot 19. Increasing counts, pursuit on eight stairways in both directions and the cellar crossing both ways. |
| [Sound](../tests/menu_sound.gd) | 24 checks covering settings and reusable effects including the bell waveform. |

### Live routes

[Route driver](../tests/last_chime_run.gd) sends keyboard and mouse events from the normal spawn. It takes the key first, uses exactly one handle and aims at the base of the final storm maker. Attack counts are observed sand launches. These are direct runs by a script that knows the route. They measure feasibility and exposure. Human exploration time and perceived difficulty remain open.

| Route | Distance | Time | Shots | Sand launches | Peak sleepiness | Exit |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Medium, inside, starter pistol | 385.2 m | 75.7 s | 12 | 74 | 52% | 48% |
| Medium, outside, starter pistol | 426.6 m | 76.6 s | 12 | 69 | 24% | 24% |
| Hard, outside, carried blaster then pistol | 443.9 m | 80.9 s | 10 | 153 | 95% | 95% |

The Medium runs put three enemies to sleep and skipped the secret. Neither required a barrel. A first Hard run with a carried pressure blaster fell asleep leaving the outside handle. A detour past the recovery drinks helped the player reach the bell. Standing still on the dial still led to defeat, even with a full gold shield. Repeating the same approach and strafing during the turn gave the player just enough time to escape. Two pressure blasts and eight pistol shots used 14 water units. A Hard pistol-only finish remains unverified.

Reproduce the live checks after the Godot import with `godot --headless --path project --fixed-fps 30 --script ../tests/last_chime_run.gd -- inside medium pistol` from the repository root. Replace the three trailing arguments with `outside medium pistol` or `outside hard carry` for the other routes.

### Manual checks still open

On a Mac mini M1, check frame pacing from the square, the west runner, visibility of the outside handle and whether the circular defence reads clearly with sound muted. Compare the strike against the clapper on speakers. Try a blind run, a thorough treasure hunt and a Hard pistol finish. No player completion time, full-clear result or Mac performance figure is inferred from the Linux runs.

## Next round

**ZA-SP33 · The Sandman's Throne.** First test Klaas Vaak in a small encounter with pillars. Check that the player can read the sand fan, jump the wave and hit the sack during the yawn with a water pistol. Use those distances and timings to lay out the lofts of 4-5.
