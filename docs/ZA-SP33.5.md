# ZA-SP33.5 · Footsteps and creature sounds

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

Walk towards a Korrel and listen for the swish as the sand leaves its hand. The last water hit produces a wet collapse. In Bell Yard, the Ouwe logger growls as it lifts its paws and strikes with a separate thud. At 100% drowsiness the player snores once, with a whistling exhale. All these cues use **Settings → Sound → Sound effects**.

## Movement and hearing

[Footsteps](../project/player/footsteps.gd) measures actual horizontal travel. The stride is 1.35 m when walking, 1.70 m when running and 1.20 m when crawling. Running produces more steps per second and crawling is quieter. A landing after at least 0.16 seconds in the air gets one heavier sound. Standing against a wall, riding the clock hand, jumping through the air and swimming produce no walking sounds.

[Player audio](../project/player/action_audio.gd) cycles four boot samples independently for each actor. In deathmatch, each client uses the existing interpolated positions and posture. A new life resets the stride. Other players' steps come from their position and fade out by 22 m. No extra network messages are needed.

[Creature audio](../project/campaign/creature_audio.gd) uses four attack families with individual pitch and volume for all fifteen species. Throws, charges, wing dives and growls follow the actual release. Both jumper and logger signal ground contact separately. The Zaandskipper's eruption sounds at the marked spot, and the Pinnevoegel's fan sounds when it successfully dries a partner. A guard signals its collapse once. Armour, an interrupted storm and subsequent hits on a sleeping guard stay quiet. Spatial creature sounds fade out by 42 m. Sound travels through walls in this pass.

The eleven mono Ogg Vorbis clips in [sfx](../project/player/sfx) total about 119 KiB. Six original generated effects supplied boots on stone, dry sand, wings, a growl, wet sand and snoring. The edits include layered landings, a running scrape, a second wet splash and a synthesised exhale. Ground slams reuse the game's impact sound. The mixer can be muted without changing guard alerts, combat, weapons or saves.

## Linux verification

Godot 4.8 stable 6b1d9928d passed 71 [headless audio checks](../tests/action_audio.gd). With a display, the same test passed 75 checks including mute, routing, a single local snore and automatic speaker cleanup. Other focused runs passed for menu sound (25), match view (59), landings (40), Drulepuul (26), Ouwe logger (53) and Klaas Vaak's bombs (17).

A separate simulation fed 20 Hz snapshots to local and remote match actors at 30, 60 and 120 fps. Four seconds of movement produced six crawl, eleven walk or sixteen run sounds in each case. Knockout and respawn produced no extra steps.

The 10.46-second Godot recording uses two staged encounters with the actual game mix. The courtyard gives the starter pistol a clear line to one Korrel. Bell Yard starts at 75% drowsiness so the sand wave can put the player to sleep. These setups are confined to the recording.

## Mac mini M1

Manual listening is pending. Check the balance against sustained rotary fire, left and right positioning in a two-player match, and the transition from the last hit to the snore. The next campaign and [weapon 7 balance review](ZA-SP.md#next-balance-review) remain separate.
