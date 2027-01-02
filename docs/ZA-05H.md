# ZA-05H · Kotter

**2 January 2027 · Eighth LAN deathmatch arena**

Choose **Deathmatch → Host a match → First arena → Kotter**. Hosts, guests and dedicated servers need the same update. To start a dedicated match from the imported repository root, run

```bash
godot --headless --path project -- --dedicated --players 8 --minutes 10 --map kotter --recharge on
```

## On board

The UK-46 plan and the photographs supplied for the [harbour kotters](ZA-05F.md) guided the profile, wheelhouse, yellow fishing gear and raised bow. The playing surface is deliberately oversized. The hull is about 77.5 m long and 20 m across. Both boats stay moored. The buoy line marks the edge of play and the village is scenery.

All twelve starts are on the kotter. A player can fight the entire round aboard it.

- **Bow and working deck.** Climb either flight to the rotary gun. The pressure blaster and water-bomb launcher sit among crates and reels on the main deck. Cross through the crew quarters or run down the sides to reach the stern.
- **Wheelhouse.** Take either outside stair to the upper deck. The rocket launcher sits behind the helm. Lower window openings overlook the deck. Both side doors and the rear door open onto the walkway.
- **Engine room and fish hold.** The teal hatch at the stern and the red hatch forward lead down four metres. Run between the two diesels for a two-hit shield or take an outside lane and approach the double-barrel gun past the fish bins. Two steel bulkheads break up the long sight line.
- **Botter.** From the starboard side, swim out to the wooden boat. There is a boarding ramp on each side of the botter. Pick up ten seconds of Double Damage between the reels. Fire from the boat or head back towards the lifebuoys beside the wheelhouse stairs for the quickest return. The forward ramp brings you up nearer the bow.
- **Under the hull.** Dive to pass below the keel and surface on the opposite side. Four ramps lead back aboard the kotter. Swimming refills the shared tank in both modes. On deck and below, six barrels become six water drops with Recharge Auto.

## Implementation

[The arena](../project/deathmatch/kotter.gd) assembles the [beam trawler](../project/deathmatch/kotter_hull.gd), [bridge and cabin](../project/deathmatch/kotter_bridge.gd), [lower deck](../project/deathmatch/kotter_hold.gd) and [boardable botter](../project/deathmatch/boarding_botter.gd). The hold uses the same stair cuts as the underground routes. Hull plates, floors, stairs and cover have matching physics on the host and clients. The thin rails, rigging and painted trim leave firing lanes open. One swim volume surrounds both boats. The dry floor of the hold is above the waterline.

[ZA-05H/1](../project/deathmatch/session.gd) appends `kotter:1` after the seven existing maps. Their indices and the default first arena stay the same. No change to weapon damage, bonus durations, campaign progress or saves.

## Verification

Automated on Linux with Godot 4.8 stable 6b1d9928d, Jolt and the Compatibility renderer for visual captures. From the repository root after import, run each script with `godot --headless --path project --fixed-fps 30 --script ../tests/dm_kotter.gd`, substituting the other script names as needed.

| Check | Passed | Coverage |
| --- | ---: | --- |
| [Kotter](../tests/dm_kotter.gd) | 144 | Capsule survey, dry routes in both directions, equipment, both refill rules, six boarding ramps, keel dive, botter return, pistol cover and eight simultaneous starts |
| [Deathmatch menu](../tests/dm_menu.gd) | 24 | Eight choices, controller selection and host/join options |
| [Protocol](../tests/dm_protocol.gd) | 42 | Dedicated map selection and existing packet checks |

A scripted crossing with both recharge settings returned to the short ramp with 3.78 seconds of Double Damage left. A separate two-process ENet loopback test accelerated the round deadlines for Ommelebommelestien → Kotter → Tideworks. The guest started the crossing on deck with 8/24 water, refilled to 24/24 while swimming and returned via the forward ramp with two seconds displayed. The host saw the same position. An independent dedicated launch accepted a guest on Kotter with six barrels and no host avatar.

**Still open.** Test on the Mac mini M1 and a physical LAN. In a human match, compare the two return ramps and check whether a player with the rocket launcher can control both from the wheelhouse. The simulated runs establish access and timing only.

**Next campaign round.** [ZA-SP31 · Lost Slippers](ZA-SP30.md) in the Kingdom of Dreams.
