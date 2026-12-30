# ZA-SP24 · Ouwe logger

**31 December 2026 · Bell Yard · Sunken World enemy trial**

Open [bell_yard_trial.tscn](../project/bell_yard_trial.tscn) in Godot 4.8 and press **F6**. The standalone trial starts on Medium with a basic water pistol. The campaign still has twelve full-size realm maps, with a temporary encounter in 3-3. Bridge difficulty, checkpoints, translations and the original gateway trial are unchanged.

## Bell Yard

### ZA-SP24.1 · Design B

The Ouwe logger now walks on four legs. A curling wave of sand forms its back. Two ridged ivory horns frame its eyes. The original upright bell carrier has been retired. The attack timing, expanding sand wave, difficulty settings and partner behaviour are unchanged.

When the animal rises on its hind legs, an amber ring marks the outer edge of the coming slam. Its aim is fixed. Back out, get behind solid cover or jump as both forepaws come down. The sand comes outwards from the space between the paws. Once the crest passes, it is safe to land.

The forepaws stay planted while the head drops and the eyes turn blue. This is the opening for water. The face takes double jet damage. The body and solid crest take normal damage. The horns and forepaws still deflect shots. A direct bomb or rocket can soak the exposed guard once. When the animal stands up it keeps all previous soak and starts closing in again.

The [sculpt](../project/campaign/logger_sculpt.gd) combines a double curl with a [horned head](../project/campaign/logger_head.gd) and [four eroded feet](../project/campaign/logger_legs.gd). The [animation](../project/campaign/logger_view.gd) moves diagonally opposite feet together, braces the hind legs for the strike and lowers the head after impact. Individual guards share the meshes and keep separate poses, hit reactions, wetness and sleep state. The [water targets](../project/campaign/logger_zones.gd) approximate the main volumes. Fine horn tips, individual toes and the outermost curling lip are decorative.

The far court adds a veteran Korrel. Even a deflected shot can alert a nearby partner. The Ouwe logger approaches on the side opposite the Korrel when he can see him. Brick piers block sight and break the call. Neither guard passes on an alarm just for hearing one. This works silently.

A coral shell and a waterpack sit on the middle route. The two outer passages give room to retreat. Look for a pearl by the eastern furnace and a second in the western mould store. Four crates conceal supplies. The key hangs under the great bell. Take it back to the entry gate. The key alone opens the exit.

## First tuning pass

| Difficulty | Approach limit | Lift | Recovery | Soak | Clean pistol headshots |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 2.05 m/s | 1.04 s | 1.42 s | 14 | 7 |
| Medium | 2.45 m/s | 0.80 s | 1.10 s | 18 | 9 |
| Hard | 2.85 m/s | 0.58 s | 0.86 s | 22 | 11 |

The guard can commit from 4.75 m away. A 0.21 s downswing follows the lift. The wave expands to 5.2 m in 0.35 s. Feet more than 45 cm above the impact floor clear the crest. Each slam can remove one shield charge or add **38 percentage points of drowsiness**. Three unshielded hits put a stationary player to sleep. The stance, mark, wave and recovery share the encounter clock and pause together.

The [wave](../project/campaign/logger_wave.gd) assumes continuous paving. Keep the centre and full spread off gaps between platforms at the same height, or give the pit a raised solid edge. See the [placement notes](ZA-02.md#za-sp24--a-slam-that-can-be-jumped).

## Automated Linux verification

Rechecked with design B on Godot 4.8 stable `6b1d9928d`, Jolt physics, Compatibility renderer. The [driver](../tests/logger_run.gd) sends keyboard and mouse events. It knows the layout, tracks heads and times jumps from the attack phase. These results establish feasibility with a fresh basic pistol. They give a highly practised player an advantage over someone learning the cues.

Each full run tried one shot against closed armour, backed away from the first slam, jumped subsequent waves, refilled at the east barrel and took the coral shell and middle waterpack. All four ended with **3/3 guards asleep, 1/1 secret and 2/2 pearls**. Attacks count visible starts. Shields count remaining charges. Drowsiness is the peak before any recovery drinks.

| Run | Time | Travel | Shots | Attacks | Shields | Drowsiness | Water left |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy, Korrel first | 39.8 s | 133.3 m | 17 | 4 | 2 | 0% | 9 |
| Medium, Korrel first | 45.2 s | 135.1 m | 22 | 6 | 1 | 0% | 6 |
| Hard, Korrel first | 48.9 s | 137.3 m | 26 | 8 | 1 | 0% | 4 |
| Hard, Ouwe logger first | 47.8 s | 135.4 m | 26 | 10 | 0 | 24% | 4 |

**Target choice mattered.** On Hard the first guard used the entire starting tank, including the deflection. The optional reserve to the left gives room for mistakes. In the far court, turning to the Korrel during the first recovery cost another slam cycle. It also cut the Korrel's successful hits from four to one. Both routes used the same water. Keep this choice in Bell Foundry and give the player sight of the supporting guard before the fight.

**Two Medium comparisons.** A 35-tick walking sidestep during the lift left the player inside the rim and cost 38% drowsiness. Sprinting out along the west rail and returning along the east took 18.2 s over 98.3 m, with three attacks, no shots, no drowsiness and no optional score. The side lanes make this a very forgiving escape. Place a guard where the routes cross in 3-3, leaving room to disengage.

- [53 guard and wave checks](../tests/logger.gd) cover all three timings, planted hind feet, fixed aim, repeat hits, height, solid cover, a crate breaking mid-wave, pause and two-way assistance.
- [26 water checks](../tests/logger_water.gd) cover both horns and forepaws, the exposed face, crest and body hits, recoil, boosted shots, twin streams, direct bombs and rockets, sleep and scoring.

The silent ZA-SP24.1 clip shows the first Medium attack with a tracking camera, then the first duel from the player’s view. Both takes use live inputs from the same driver, Linux software rendering at 960 × 540 and 30 fps, reduced shadows and antialiasing and the same 60 Hz simulation. The stills use a staged camera in Bell Yard. The older full run and Hard comparison show the original design.

### Repeat from the repository root after import

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/logger.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/logger_water.gd
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 60 --script ../tests/logger_run.gd -- hard
```

Use `easy`, `medium`, `hard` or `pressure` for full runs. The last option reverses the target order on Hard. Use `sidestep` or `bypass` for the two Medium comparisons.

## Outstanding manual Mac mini M1 checks

Check whether a first-time player reads the raised forepaws and lowered head without instructions, can judge the jump on bright paving and can find water after missed shots. Check visibility of the Korrel, mouse tracking, frame pacing and the wave shader at the usual resolution. Human difficulty and reference hardware performance remain open.

## Proposed next round

**ZA-SP25 · Bell Foundry, 3-3.** Build at least 8,000 m² of connected accessible floor around the casting pits. Link a low route and a raised route, hide a secret inside the great bell and place a mixed patrol near the crossing. Verify both pistol routes, an objective-only finish and saved progression from Shell Breakwater through to 3-4.
