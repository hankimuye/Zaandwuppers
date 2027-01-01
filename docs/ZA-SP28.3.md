# ZA-SP28.3 · Skallebieter and the opening screen

**1 January 2027 · Underground Labyrinth 2-5**

## Play the fight

Open [skallebieter_trial.tscn](../project/skallebieter_trial.tscn) in Godot 4.8 and press **F6**. The trial starts a few steps from the key on the real overlook. It uses Medium and the water pistol, omits the other guards and leaves the campaign checkpoints alone. The [full level](../project/stien_trial.tscn) keeps its two climbs and the patrols on the way to the key.

Taking the key wakes Skallebieter. The centipede rises from a coil over 1.15 seconds. Eight body segments lift off the deck, eleven stay curled below, and 19 pairs of legs move in sequence. Watch the jaws gather a banded sand bomb. Stay on the move, reverse after a throw and aim at the head. Some bombs lead a strafe. Each bomb commits to a fixed arc on release and can be intercepted by a water jet. Its splash reaches 1.8 m.

The bottom bar shows how much of the guardian remains. Headshots soak twice as much as body hits. When half the armour is gone, the rest between volleys shortens by 40%. The two turquoise pillars shelter renewable barrels. Dip the nozzle and press **E**. A drink near each pillar takes off up to 40 percentage points of drowsiness.

| Setting | Soak to defeat | Bombs per volley | Direct hit | Gap between bombs |
| --- | ---: | ---: | ---: | ---: |
| Easy | 40 | 3 | 25% | 0.64 s |
| Medium | 60 | 4 | 30% | 0.53 s |
| Hard | 80 | 5 | 35% | 0.46 s |

Putting Skallebieter to sleep cancels its remaining bombs and starts the tide. Head down the central ramp beneath the Ommelebommele Stien and cross the exit to complete the world. The guardian is required once per attempt. Other guards, both pearls and the secret remain optional. The full map now has 74, 77 or 81 opponents. Its connected floor measures 9,176 m² at 25 cm sampling.

## Opening artwork

**Attack of the Zaandwuppers** remains a working title pending an Urker name. The [painting](../project/title/zaandwuppers.png) is an original AI-generated illustration for this game. It depicts a fisherman fighting sand creatures at sea. The revised art omits the invented village and lighthouse. Godot draws the [lettering](../project/title/lettering.gd) separately. One or two lines can be set on the Lettering node without repainting the scene. The illustrated fisherman is a poster character. No player model or historical reconstruction changed.

**F5** shows the picture for four seconds. Enter, keypad Enter, Space, Escape or a left click skips to the same island opening. Trials opened directly remain independent. The fixed user data folder and existing save identities are unchanged.

## Linux evidence

Godot 4.8 stable 6b1d9928d, Compatibility renderer and Jolt. These are scripted checks. The numbers below measure the [isolated fight](../tests/skallebieter_run.gd) using movement, mouse, fire and refill inputs from the short trial's spawn. All three reached the gate using the starter pistol.

| Setting | Shots | Bombs launched | Refills | Peak drowsiness |
| --- | ---: | ---: | ---: | ---: |
| Easy | 20 | 4 | 1 | 0% |
| Medium | 30 | 8 | 1 | 0% |
| Hard | 43 | 20 | 3 | 10% |

Standing still without firing at the key cost 75% on Easy and ended the attempt during the first volley on Medium and Hard. [29 checks](../tests/skallebieter.gd) cover awakening, pause, projectile interception, both sheltered refills, scoring and cancellation on sleep. A complete Easy run along the west route took 163.6 seconds with 93 pistol shots, 33 opponents defeated and 30% peak drowsiness. The other full routes have not been retuned or reverified this round.

The [floor checks](../tests/stien_floor.gd) passed 142 assertions. All 45 full-map difficulty configurations passed the roster checks. [Island progression](../tests/island_progress.gd) passed 229 assertions including the World 2 exit, replay and subsequent saves. The progression fixture applies soak directly to test the lock separately from the input-driven fight.

The [opening checks](../tests/title_launch.gd) passed 24 assertions. Compatibility renders were inspected at 1280 × 720, 1080 × 810 and 1440 × 640. The launch flow, timing of the dodge, first sight of the guardian on each approach and frame pacing still need a manual Mac M1 playtest.

Next planned campaign map remains **ZA-SP29 · Quilt Gardens**.
