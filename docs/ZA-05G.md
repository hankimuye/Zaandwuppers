# ZA-05G · Beneath the shipyards

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

## Westerhaven

Choose **Deathmatch → Host a match → First arena → Westhaven**. Look for a white and red lifebuoy on an open shed. From the green shed, go downstairs and follow the green rails into the rope store. Use the reels and the pillars with gold ship's wheels as cover. Cross early or late, then follow the red fittings up to the other shed. The water-bomb launcher sits outside near the slipway.

This 22 × 16 m hall lies four metres below the shipyard. Its approaches turn before either stair comes into view. A player on the gantry can watch the open yards. A player below can change sides without crossing the gantry's line of fire. Neither gets to watch both exits from one position.

## Deathmatch routes

| Arena | How to find the crossing | Revision |
| --- | --- | ---: |
| Westhaven | Green shed on the landward side to red shed on the harbour side, through the rope store | 4 |
| Ginkies | Look for the lifebuoys in the north and south alleys. Two blind bends keep fights close. | 2 |
| Havenkom | Walk into either open quay house. The blue and white ice store runs under the vaults, separate from the shield swim. | 2 |
| Ommelebommelestien | Follow the eastern quay to the striped beacons. The dry cellar passes under the bridge approach. | 3 |
| Tideworks | Take the stairs at opposite corners of the court. Cross behind the mill wheels. | 3 |
| Breakwater | Find the two low stair enclosures below the high span. Staggered sluice screens break up the long shot. | 3 |
| De Bult | The original [Anchor Hall](ZA-05F.md) still links the green and red houses. | 2 |

Update the host, dedicated server and guests together. [ZA-05G/1](../project/deathmatch/session.gd) checks the arena revisions when joining. The command-line map names, both recharge choices and the rules for weapons and bonuses are unchanged.

## Campaign

Every full-size level has an optional route down and back up. Look for a coloured lintel with a gold diamond. The rails and wall details change colour towards the far exit. The four worlds use sun banners, timber grilles, brass deadlights and embroidered diamonds respectively.

The table gives standing positions one metre in front of each entrance in local X and Z metres. A tester can also start the corresponding trial scene with F6. Both stairs start on the ground floor. The route never deposits a player on a raised objective platform.

| Map | First entrance | Other entrance |
| --- | ---: | ---: |
| 1-1 Sun Gate | −40, 32 | 40, 30 |
| 1-2 Bucket Bazaar | −38, 26 | −40, −34 |
| 1-3 Kiln Steps | −40, −26 | 30, −24 |
| 1-4 Pennant Run | 24, 20 | 16, −18 |
| 1-5 Sandglass | 46, 22 | 44, −24 |
| 2-1 Chalk Shaft | −20, 4 | 28, 16 |
| 2-2 Rattleworks | 40, 38 | 28, −24 |
| 2-3 Whispering Forks | −34, 6 | 30, 6 |
| 2-4 Lantern Vault | 26, 22 | 24, −42 |
| 2-5 Stien | −24, −16 | 30, 0 |
| 3-1 Reed Locks | −54, 10 | −20, 12 |
| 3-2 Shell Breakwater | −30, 4 | 34, −14 |
| 3-3 Bell Foundry | −50, 50 | 42, 56 |
| 3-4 Funnel Court | −24, 28 | −30, −40 |
| 3-5 Crown Reef | −42, 46 | 40, 52 |
| 4-1 Quilt Gardens | −52, 32 | 36, 40 |
| 4-2 Midnight Nursery | 44, 40 | 42, −38 |

Both entrances of each passage are accessible before the objective unlocks. Keys, levers, treasure totals, shield swims and the campaign checkpoint format are unchanged. The peaceful island, its three difficulty bridges, the courtyard hub and the temporary encounters for 4-3 through 4-5 keep their previous layouts. The [Sand Kingdom combat pass](ZA-SP30.7.md) follows this change.

## Construction and pursuit

The [shared builder](../project/levels/underpass.gd) splits the paving around two wells. A path of straight segments and an optional hall define a single connected floor. Only the outside edges receive walls. Treads and rails share a MultiMesh with the trim. Players, projectiles and the server use the same static collision, including continuous slopes under the treads. Overlapping the floor colliders by one centimetre on each side keeps a downward ray on a seam from reading the vertical face of a neighbouring slab.

The [campaign builder](../project/levels/buried_gallery.gd) keeps the thick edges of the quays, cuts the decorative water plane only inside the dry foundations and keeps a running lane clear between the pillars. The map supplies the actual path and hall. The encounter owns all [pursuit decisions](../project/campaign/korrel_watch.gd). It connects the stair landings through the bends and adds intermediate points on long runs. The Nursery also links each landing to its authored surface route around the toy hull.

The clearance survey found three existing spawn overlaps. Dross in Bell Foundry moved a metre off a pillar. In Crown Reef, Tusk moved half a metre away from a crate and Dross a metre away from a ramp.

## Verification

Automated on Linux with Godot 4.8 stable `6b1d9928d`, Jolt and the Compatibility renderer.

| Test | Result |
| --- | --- |
| [Westhaven and Ginkies](../tests/dm_urk.gd) | 206 checks including both aisles, traversal in both directions and both recharge settings |
| [Tideworks and Breakwater](../tests/dm_arena.gd) | 88 checks |
| [Havenkom](../tests/dm_havenkom.gd) | 96 checks |
| [Ommelebommelestien](../tests/dm_stien.gd) | 128 checks |
| [Protocol](../tests/dm_protocol.gd) | 40 checks |
| [Campaign passages](../tests/campaign_passages.gd) | 34 standing runs on 17 Hard maps, plus guard routes to the interior from both streets |
| [Pursuit](../tests/campaign_pursuit.gd) | 301 checks, including 244 live Korrel climbs and descents across 122 flights |
| [Roster](../tests/difficulty_rosters.gd) | All 17 full-size levels on all three difficulties |

A separate Linux ENet guest ran from a normal Westhaven spawn through the red shed, crossed the rope store and emerged at the green shed. The return used the opposite aisle. Both processes saw the player stay dry and finish without a respawn.

A standing survey at 0.25 m spacing reached all 34 entrances and their bends from the corresponding starts. Seven focused floor suites, swimming and lever rewards passed 681 checks. Additional crawl probes collected the Sun Gate and Chalk Shaft pearls. These are geometry checks. Live fights in this round are recorded separately in [ZA-SP30.7](ZA-SP30.7.md).

After importing the project, run the focused checks from the repository root with Godot on the path.

```sh
for suite in dm_urk dm_arena dm_havenkom dm_stien dm_protocol campaign_passages campaign_pursuit difficulty_rosters
do
    godot --headless --path project --fixed-fps 30 --script "../tests/$suite.gd" || exit 1
done
```

**Manual checks still open.** On Mac mini M1 check frame pacing around the shipyard, readability of the coloured entrances and the sightlines on the stairs. On two LAN machines, meet in the rope store and try defending one aisle while the other player changes sides. Check the flanks during ordinary campaign play.
