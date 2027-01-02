# ZA-05F · Kotters and the Anchor Hall

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

## Cross De Bult underground

Select **Deathmatch → Host a match → First arena → De Bult**. The green gable in the southwest and the red gable in the northeast have open double doors. A gold anchor inside each house marks a stairwell. Follow the coloured rails down four metres. The timber posts and lamps in each passage match the house at that end.

Two tunnels enter opposite corners of a 20 × 12 m hall. Cross early to see the far tunnel, or keep the central pillars between you and a pursuer and cross at the other end. The stairs turn out of sight of the long firing lanes. Both ways work on foot at full height. The original upper cellars, crawl passage to the shield and rooftop power-up are still accessible.

[De Bult](../project/deathmatch/de_bult.gd) divides the street slab around two 4 × 6 m openings and uses the existing stair builder for both flights. The [houses](../project/deathmatch/urk_quarter.gd) retain their pitched roof collision and have separate ground-floor walls. There is one continuous play space with no transfer trigger. The lower hall is a fictional addition to the deathmatch map.

## Find the kotters

At the **Ommelebommelestien** the green UK-45 lies southwest of the stone and the blue UK-46 northeast. The two botters remain at the opposite berths. **Westhaven** has a blue UK-46 in the eastern slip. Watch for the high bow, white stripes, raked bridge windows, yellow outriggers, net drums and red radar mast. The distant fleet off Westhaven and Havenkom uses simpler versions of the same model.

The references were the supplied Maaskant UK-46 *Willeke* general arrangement and the blue Z-525 and green UK-45 photos. The boats combine features from those references. In particular, the blue paint on UK-46 comes from Z-525. The 41.05 × 9 m drawing sets the proportions. The boats are 16.8 m long at the stone and 15.2 m long inside Westhaven so swimmers can still reach the ramps. The reference images are not distributed with the game.

[Beam trawler](../project/deathmatch/beam_trawler.gd) defines the sections from stern to stem. The host builds convex spans from those sections, plus solids for the wheelhouse and the two gantry legs. The hull and wheelhouse stop shots. A standing player can fire across the working deck. Thin wires and handrails let water jets through. Swimmers can dive below the keel. The boats stay moored.

[The mesh builder](../project/deathmatch/trawler_mesh.gd) batches each boat into a single indexed surface. Bow lettering follows the flare on both sides. A headless server skips the visible mesh and uses the same collision geometry. Distant boats have no collision.

## Joining a match

Hosts, dedicated servers and guests must all update to **ZA-05F/1**. The [session](../project/deathmatch/session.gd) checks the build before admission. Westhaven is revision 3, De Bult and Ommelebommelestien are revision 2. Havenkom only changes outside the playing area. The snapshot format, arsenal, campaign, saves and translations are unchanged.

## Verification

**Automated Linux** · Godot 4.8 stable `6b1d9928d`. All 419 focused checks passed.

| Test | Passed | Coverage |
| --- | ---: | --- |
| [De Bult](../tests/dm_bult.gd) | 115 | Street to street in both directions using different aisles, stair climbs, pillars and overhead cover, shield crawl, pickups and starts |
| [Ommelebommelestien](../tests/dm_stien.gd) | 116 | Both kotters, swimming beneath each keel and surfacing, all twelve slipways, stone jumps, diving for the shield |
| [Ginkies and Westhaven](../tests/dm_urk.gd) | 148 | Streets, starts, stations, weapons, cover, under-pier swim and slipway exits |
| [Protocol](../tests/dm_protocol.gd) | 40 | Server arguments, map selection, admission data and snapshot round trips |

The standing grid measured 2,260.62 m² on De Bult with barrels and 2,275.31 m² with drops. In a separate Linux ENet loopback exercise a guest ran from a normal spawn through the red house, surfaced outside the green house and returned by the other aisle in one life. Both processes tracked all eleven waypoints and agreed on the finishing position. The local first-person capture uses scripted input and the ordinary match motor.

**Manual checks still open** · On Mac mini M1, check frame pacing by the masts, handrail clearance in the houses and visibility of opponents in the hall. On two physical LAN machines, try meeting at the stairs from opposite ends and firing over the low deck at the stone. The Linux checks do not measure those conditions.
