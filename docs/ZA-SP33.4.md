# ZA-SP33.4 · Movement and weight

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

Eight campaign creatures now carry their weight differently. All levels that use these views inherit the animation. Distances, guard decisions, attack windows, weapon settings, saves and deathmatch rules stay as before. The existing wing and Ouwe logger targets still follow the moving parts.

## Reading an attack

- **Ouwe logger.** The shoulders roll over the supporting forepaw. The hind legs take the load before the paws rise. The paws strike the marked spot, then the chest travels down about 40 cm more and rebounds. Watch the arms recover one at a time.
- **Drulepuul.** Opposite groups of three feet support the shell in a sideways scuttle. The stride lengthens during a charge. The smaller claw leads, the big pincer follows and the bucket rocks as the guard brakes.
- **Korrel and Zaandkieper.** The lighter sentry springs from one foot to the other, uses both arms when running and coils before a throw. The heavier thrower briefly has both feet down. Its fan follows the shoulders through the lob. Both torsos unwind to neutral at release.
- **Zaandwupper.** The legs start extending before the hands come forward. The jumper catches the landing on bent knees with the knuckles just above the ground. The crest follows through as the body recovers.
- **Mogge, Kraolesketer and Pinnevoegel.** The Mogge shortens one wing stroke on a turn and trails its legs. The Kraolesketer alternates powerful beats with a glide, then opens the rear wings to brake. The Pinnevoegel alternates broad and shallow strokes and finishes fanning after the warning ends.

## Linux verification

Godot 4.8 stable 6b1d9928d passed 374 checks across thirteen focused suites. The new [motion test](../tests/creature_motion.gd) checks support, landing clearance, recoil and wing movement. Its 13 checks include world-space foot placement and the lowest point on the moving fist meshes.

The other suites cover creature meshes (75), joints (9), guard footing (10), guard movement (14), hit reactions (9), Ouwe logger (53), Drulepuul (26), Zaandwupper (21), Zaandkieper (16), Mogge (34), Kraolesketer (43) and Pinnevoegel (51).

The comparison uses identical pose inputs on the previous and current Godot models under Mesa llvmpipe. No new mesh instances or triangles were needed. With one idle example of each of the fifteen species, the scene still totals 370 visible mesh instances and 308,632 triangles.

## Manual checks on Mac mini M1

In Bell Yard, watch the planted paws as the sand wave passes. Check the bucket when dodging a Drulepuul and check the Zaandwupper's hands at landing on Pennant Walk. Evaluate the legibility of wing movements at combat range and frame times in a crowded fight.

The next campaign playthrough remains [ZA-SP34](ZA-SP33.md#manual-checks-and-next-round). See the [deferred weapon 7 feedback](ZA-SP.md#next-balance-review) before changing any balance values.
