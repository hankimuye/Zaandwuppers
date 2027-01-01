# ZA-SP29 · Quilt Gardens

**2 January 2027 · Kingdom of Dreams · 4-1**

Open [quilt_gardens_trial.tscn](../project/quilt_gardens_trial.tscn) in Godot 4.8 and press **F6** to enter the garden on Medium.

## Finding the loom

The two stitched paths meet at the first embroidered star. The rose path climbs six metres to the moon on the west terrace. The teal path passes the lotus beds to the eastern star. Pull a lever in each court in either order. The high bridge connects the courts directly. Going underneath it offers cover and a glimpse of a loose seam in the terrace wall.

Both threads run to a giant loom on the north wall. Once both levers are set, go through the opening, collect the key beneath the suspended crescent and look for the exit arch beyond the eastern tower. For all four pearls, search the west terrace, crawl into the loose seam, look behind the eastern flower beds and explore the far west end of the key garden.

The [garden geometry](../project/levels/quilt_gardens.gd) and [stitched paths](../project/levels/quilt_paths.gdshader) are separate from the campaign [encounter](../project/campaign/quilt_gardens_encounter.tscn) and [guards](../project/campaign/quilt_gardens_guards.tscn). The encounter supplies the moving barrier at the loom.

## Automated Linux verification

The [floor survey](../tests/quilt_gardens_floor.gd) passed 95 checks in Godot 4.8 stable with Jolt. It samples the standing player capsule at 0.25 m intervals from spawn, counting each accessible storey separately. Crates and barrels stay in place throughout.

| Loom | Connected standing area | Reachable from spawn |
| --- | ---: | --- |
| Closed | 8,947.00 m² | Both levers, all three stairways and both sides of the bridge |
| Open | 10,941.50 m² | Key garden and exit approach |

The survey opens the barrier directly for its second measurement. It checks scenery clearance for the Hard roster, all weapon pickups, supplies, pistol access to the nine crates and refilling at all 23 barrels. The crawl uses the player motor to reach the hidden pearl, score the secret and return to standing height. Its area is excluded from both measurements.

The Linux Compatibility preview used software rendering. Manual Mac mini M1 checks remain open for landmark visibility, movement under combat pressure and frame pacing around the bridge and loom.
