# ZA-SP33.1 · Stairs, shorelines and tunnel rewards

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

## What to try

At Sun Gate, look for the gold diamond on the street below the gallery. The cellar contains Double Damage. Pick it up on the way out if you want to use it against the guards upstairs. In Westhaven, look for the green and red sheds with lifebuoys. Both lead to the double-barrel water gun in the rope store.

### Campaign

The [underground crossings](ZA-05G.md#campaign) remain optional. All twenty now have a reward. Fourteen pickups moved downstairs. Rattleworks and Lantern Vault gained Double Damage and the Stien gained a gold shield. The last three maps already had shields downstairs. The seventeen newly placed rewards sit two metres off the main line so a player can leave one for the return trip. Weapon progression, secrets, treasure totals and the save format are unchanged.

| Reward | Levels |
| --- | --- |
| Double Damage, 15 seconds | 1-1 through 1-4, 2-2, 2-4, 3-1 through 3-3, 3-5, 4-1, 4-2 |
| Coral shield, two points | 1-5, 2-3, 3-4 |
| Gold shield, three points | 2-1, 2-5, 4-3, 4-4, 4-5 |

### Deathmatch

| Arena | Landmark below ground | Reward |
| --- | --- | --- |
| Tideworks | Mill wheels | Shield |
| Breakwater | Sluice screens | Double Damage |
| Ginkies | Cellar between the alleys | Shield |
| Westhaven | Rope store | Double-barrel water gun |
| Havenkom | Ice store | Rotary gun |
| De Bult | Anchor Hall | Water-bomb launcher |
| Ommelebommelestien | Beacon cellar | Water-bomb launcher |

The four guns moved from the surface. Existing high and underwater bonuses stay in place. Kotter retains its hold pickups and the Double Damage on the botter. The server still handles possession, duplicate gun refills and respawn times. All peers need this build because the [join check](../project/deathmatch/session.gd) includes the seven revised arena layouts.

## What changed in play

- **Stairs.** The top of the brick and its cap used to occupy the same plane. Shorter risers stop below the cap. On the [shared flights](../project/levels/market.gd), the darker leading edge and the tile meet edge to edge, so the steps are visible looking down. Collision ramps and route endpoints stay in place.
- **Map limits.** Timber gates and foundations close the gaps between the end houses in Ginkies and De Bult. Rails now continue along the outer quays in Havenkom and Ommelebommelestien. In Kotter, buoy lines run down to weights on the sand. The distant quay reaches the bed and the camera can see the shore from the opposite corner. These are visual changes at the existing movement limits.
- **Botters.** The open well extends about 32 cm below the waterline on the standard model. The [hull outline](../project/deathmatch/moored_botter.gd) cuts the water surface once when building the arena. The cut follows the boat's orientation and scale. The swim volume still extends under the keel.
- **Pursuit.** At a blocked step, a guard can hold a supported sidestep for 0.32 seconds instead of changing sides every tick. A Drulepuul scuttles while looking towards the last sighting and checks the leading edge of its 45 cm body radius before advancing a charge. It still defends one storey. Korrels can use the stair routes.
- **Sand.** The creature shaders use lighter warm grains and a small amount of fill in shadow. Wet sand still darkens on impact. Eyes, armour and level lighting keep their previous colours.

## Focused Linux checks

The 13 focused suites reported 1,003 passes and zero failures, counting each campaign map once. The existing map suites cover all eight arenas. Bonus and protocol tests passed 30 and 43 checks respectively. An earlier De Bult run logged one Jolt job capacity warning. The repeat run passed all 117 checks without a warning.

- [Guard footing](../tests/guard_footing.gd) reproduced the Hard Sandglass landing case. Across 300 physics ticks the Drulepuul reversed 5 times, down from 272. Peak turning fell from 3.14 to 0.12 radians per tick. A missed charge spent zero ticks unsupported, down from 194. A direct charge still dealt 15 damage. All 10 checks passed, including reacquisition and Korrel travel in both directions. [Nursery pursuit](../tests/nursery_hunt.gd) passed 67 checks, including the two cellar flights.
- [Campaign passages](../tests/campaign_passages.gd) passed all 20 levels with enemies paused. Walk both ways, take the reward on the return trip, spend it and verify it cannot be taken twice. Check guard routes at both ends. In a separate timing run at 7 m/s, all 24 exits on the twelve Double Damage maps left roughly 4 to 11 seconds at street level. Combat and stops will reduce that margin.
- [Tunnel rewards](../tests/dm_tunnel_rewards.gd) passed 21 checks of map revision, dry approach, actual collection and cooldown in seven arenas. [Waterlines](../tests/dm_waterline.gd) passed 21 checks across five boats in four arenas. [Kotter](../tests/dm_kotter.gd) passed 146 checks including boarding, diving and returning.
- Inspected Compatibility renders on Linux with Mesa software rendering. The Sandglass comparison places a Drulepuul, Korrel and Zaandwupper together under the same shadow. This grouping is for inspection only.

## Still to check on Mac mini M1 and LAN

1. Walk down the Ginkies and Havenkom stairs while panning slowly. Inspect the Sandglass landing from both directions. Watch for flicker during motion and see whether other enemy types still get stuck.
2. Check the Westhaven botter from the quay and swim underneath. Dive near the Kotter buoy line and look back at the lighthouse. Check the gates and rails from the blocked approaches.
3. Try a contested pickup with two LAN players and check the respawn. Play the longer campaign routes under fire, particularly Quilt Gardens, and see whether the remaining boost justifies the detour.

**Next round.** [ZA-SP34](ZA-SP33.md#manual-checks-and-next-round) remains the combined Last Chime and Sandman's Throne playthrough with carried weapons and a fresh pistol.
