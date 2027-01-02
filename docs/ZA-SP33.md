# ZA-SP33 · The Sandman's Throne

**2 January 2027 · Kingdom of Dreams · 4-5**

[The Sandman's Throne](../project/sandman_throne_trial.tscn) follows [Last Chime](ZA-SP32.md). Press **F6** in that trial scene for a fresh pistol on Medium. Continue the island campaign for the character, difficulty and equipment saved at the end of 4-4. All twenty realm slots now have full-size playable prototypes. The separate gateway trial keeps its original encounters and saves.

## Before boarding

The two lofts overlook the approach. Take either staircase up to each loft. A lower passage connects the sides of the starting court through the royal dressing room. It holds a pearl and the scoped water rifle. Search this side before leaving. Four pearls are on the starting side and three on the far side. The level has one secret, eight breakable supply crates, nineteen renewable refills including the starting barrel and pickups for weapons 2–7.

## VI to XII

The only crossing is a 28 m long, 5.2 m wide minute hand. Its tip moves gently around VI until both feet are well onto the hand. The first chime starts a 14-second clockwise sweep to XII. It stops against the far side. Stepping straight back onto the starting court before departure resets the hand. Once across, there is no return trip.

Three Kraolesketers dive across the path of the rider. They anticipate where the hand will carry you but commit to a line at launch. Walk along the blade to change your distance from the centre or shoot them. You can turn and aim freely. A jump leaves the moving surface. Falling into the clock shaft ends the attempt even with a full shield. **R** retries the level from its entry checkpoint.

## Klaas Vaak

The king waits at the other end. When you step ashore after riding the hand, he becomes vulnerable and prepares his first throw. His hands alternate. One throw aims at your current position, the other anticipates your movement. He speeds up when half soaked. His face takes double damage.

| Difficulty | Enemies including the king | Soak required | First wind-up | Direct hit |
| --- | ---: | ---: | ---: | ---: |
| Easy | 28 | 44 | 1.50 s | 32 |
| Medium | 36 | 56 | 1.30 s | 40 |
| Hard | 44 | 72 | 1.10 s | 48 |

Each bomb is 1.8 m across. A ring shows its intended landing point. Intercept the bomb with water, put a pillar between you and the impact, or get clear. The blast uses the actual impact point, including early hits against scenery. Full strength extends to 1 m and drops smoothly to zero at 5.5 m. Each bomb can damage the player only once. The king falls asleep when soaked, his current bomb disappears and the rear gate opens. Walk behind the throne and through the gate to score and save the completed campaign.

## Implementation

- The [court](../project/levels/sandman_throne.gd) owns permanent geometry. The horizontal [dial](../project/levels/chime_clock.gd) shares the belfry's enamel, numerals and gears. The [hand](../project/levels/clock_hand.gd) provides the only solid surface over the gap. It moves the grounded contact point once per tick, leaving the view independent. The [session](../project/campaign/throne_session.gd) owns clock timing, audio and fall defeat.
- The [moths](../project/campaign/clock_moth.gd) override the common dive target only in this encounter. The [objective](../project/campaign/throne_objective.gd) links the landing to the existing exit guard rule. The [king](../project/campaign/klaas_vaak.gd) owns throwing poses and timing. His [bomb](../project/campaign/vaak_bomb.gd) reuses the swept sand projectile, water interception and warning ring.
- [Island progression](../project/campaign/island_run.gd) replaces the temporary slot 20 encounter. The checkpoint format stays the same. A replay starts with a pistol and leaves the completed save intact.

## Linux verification

Godot 4.8 stable `6b1d9928d`, Jolt, isolated user directories. Captures used the Compatibility renderer with software OpenGL.

| Scope | Results |
| --- | --- |
| [Floor and supplies](../tests/throne_floor.gd) | 92 checks. Two separate 25 cm surveys covered 10,326 m² in total with the gate shut and crates intact. The survey excluded the hand and verified no static crossing, plus the lofts, cellar, supplies, seven pearls and secret. |
| [Last Chime checkpoint](../tests/chime_progress.gd) | 33 checks including the handover from 4-4 into the new 4-5 with the original profile and rifle. |
| [Final checkpoint](../tests/throne_progress.gd) | 29 checks. Staged Hard entry with Naatjen and rifle, pause, shielded fall, retry, early retreat, full ride, dormant king, guarded exit, final save, replay isolation and completed reload. |
| [Bombs](../tests/vaak_bombs.gd) | 17 checks. On Medium the test measured 40 on contact, 35 at 2 m, 5 at 4.5 m and zero at 5.6 m. A pillar at 3 m blocked the blast. Interception, hit zones, successive throws and sleep cancellation passed. |
| [Rosters](../tests/difficulty_rosters.gd), [pursuit](../tests/campaign_pursuit.gd) and [cellar](../tests/campaign_passages.gd) | Focused on slot 20. Increasing counts across the three modes, all six stairs both ways and the underground connection. |
| [Effects](../tests/menu_sound.gd) | 25 checks including the new sand impact waveform. |

### Continuous pistol routes

The [input driver](../tests/throne_run.gd) uses normal movement, mouse aiming and firing from spawn through the exit. It leaves the patrols active and goes straight for the objective. All three routes take the waterpack and gold shield. The driver tracks the head precisely and ignores the optional treasure. These timings describe automated routes.

| Mode | Distance | Time | Dives | Bombs | Shots | Peak sleepiness | Exit |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy | 214.4 m | 38.8 s | 3 | 4 | 22 | 0% | 0% |
| Medium | 220.5 m | 39.9 s | 6 | 5 | 28 | 56% | 17% |
| Hard | 247.9 m | 45.4 s | 6 | 8 | 18 | 84% | 59% |

On Hard the 30 available shots cannot supply the 36 ordinary pistol head hits needed without refilling. The first detour to double damage ended in defeat east of the throne. Returning via the recovery drink and the centre lane made it possible to finish within the 15-second boost. This explains the lower shot count on Hard.

After import, run `godot --headless --path project --fixed-fps 30 --script ../tests/throne_run.gd -- medium` from the repository root. Replace the final argument with `easy` or `hard` for the other routes.

### Manual checks and next round

Mac mini M1 verification is open. Check the visibility of approaching moths, footing when turning, blast radius with effects muted, impact volume and frame pacing. Try collecting the four starting pearls before boarding and the remaining three after landing. A complete treasure and enemy sweep and a fresh run of the entire campaign remain open.

**ZA-SP34.** Play 4-4 and 4-5 together. Compare carried weapons and a fresh pistol, including missed shots and refills. Assess whether the first crossing is readable and whether the fight lasts long enough before adjusting the numbers.
