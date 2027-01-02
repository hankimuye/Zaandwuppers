# ZA-05D · Havenkom and Westhaven

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

Open **Deathmatch → Host a match** and choose **Havenkom**. On the high bridge the rocket launcher is in plain view. Taking it puts you in sight of the lookout. On the low route, the arches let you slip under that position with the double-barrel gun. You can also dive beneath the quay to break sight and refill.

The default rotation is **Ginkies → Westhaven → Havenkom → Tideworks → Breakwater → Ginkies**. The first map setting chooses the starting point. Ginkies and the castle courts keep their existing routes and pickups. All participants need the updated build, including a dedicated host. From the imported repository root, for example, run

```bash
godot --headless --path project -- --dedicated --players 6 --minutes 10 --port 24680 --map havenkom --recharge auto
```

## Water and bonuses

Hold **C** to dive or **Space** to rise. Remapped Crawl and Jump work too. At the surface you float with your head clear. Below it you can stop at depth. Watch the air bubbles and swim up a yellow-tipped slipway to leave the water. Both harbours have four exits each.

- Air lasts 12 seconds underwater and recovers at four seconds per second spent breathing. Running out bypasses protection, soaks you and returns you to a start after two seconds. Nobody earns a point.
- Swimming fills an empty 24-unit tank in two seconds, even at the surface. Both **On** and **Auto** allow this. The choice still controls the barrels or drops on land.
- The two pearls on a shell absorb two points of soak. Excess damage passes through. A partially spent shield can be topped up to two. The shell returns 25 seconds after collection.
- The gold sun doubles the strength of shots fired for ten seconds. All six weapons pay their usual water cost. A bomb or rocket launched in time keeps the bonus until impact. The sun returns after 35 seconds.
- The first eligible player takes the pickup. A full shield or active damage bonus leaves the corresponding pickup for someone else. Neither carries over to another life or round. These values are provisional for playtesting.

## Routes

[Havenkom](../project/deathmatch/havenkom.gd) has twelve starts, five weapon pads and six refill locations. Six archways connect the dry passages beneath the upper quay. The fixed drawbridge and terrace stand 5 m above the lower quay. Two approaches lead to the exposed 8.5 m lookout. All starts and guns connect on foot. [Westhaven](../project/deathmatch/urk_arena.gd) keeps its quays, sheds and central weapon pier. Both slips now open onto the water.

<details>
<summary>Where to find the two secrets</summary>

**Havenkom** — Look for paired mooring posts at the foot of the brick quay. Dive below either lintel and turn into the passage lined with copper hoops. The shell is midway between the two openings. Leave by the other opening. The sun is above the dry tunnel, on the lookout.

**Westhaven** — Dive beside the rocket pier between the botter and the cutter. Swim through the lit opening to find the shell and come out in the opposite slip. The sun sits in the open on the outer pontoon.

</details>

## Reference and scope

The village edge, compact piers and basin draw on the [present-day harbour map](https://www.openstreetmap.org/#map=17/52.6600/5.5980) © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). The map was a visual reference. The walkable geometry, elevations, vaults, bridge and underwater routes were designed for this arena. No burial or memorial sites appear in the play area.

Both harbours use the owner's original **Urk3D_Botter_Moored.glb**, copied unchanged as [botter_moored.glb](../project/deathmatch/botter_moored.glb). SHA-256 `0df1e9c1b0d93bd8dc22aac75467770085b4ce823894ad032fea0941925bac58`. The [instance](../project/deathmatch/moored_botter.gd) adjusts the material colours for the arena. The solid hull and mast give cover. The rigging and furled canvas are decorative. You can swim below the keel. The boat stays moored. There is no dependency on a historical project.

The [arena](../project/deathmatch/arena.gd) supplies swim volumes and bonus positions. The [fighter](../project/deathmatch/fighter.gd) uses the shared movement and refill code. The [server](../project/deathmatch/battle.gd) decides movement, air, soak, bonuses and pickup availability. Each [snapshot](../project/deathmatch/snapshot.gd) packs soak, shield, swimming, head and nozzle immersion into one byte, with two four-bit timers in the next. Eight players still fit in 1,097 bytes before RPC headers. The [session](../project/deathmatch/session.gd) requires ZA-05D/1 to avoid mismatched geometry and state layouts. Player animation, campaign saves and translation are unchanged.

## Verification

**Automated Linux** · Godot 4.8 stable `6b1d9928d`. All 376 focused checks passed.

| Suite | Passed | Coverage |
| --- | ---: | --- |
| [Havenkom](../tests/dm_havenkom.gd) | 76 | All elevations, starts, refills, weapons, exits and a dive through the culvert |
| [Urk arenas](../tests/dm_urk.gd) | 138 | Ginkies, Westhaven, boat cover, swimming under the pier and all slipways |
| [Bonuses](../tests/dm_bonuses.gd) | 29 | Competition, timers, damage, air, refill and respawn |
| [Combat](../tests/dm_combat.gd) and [launchers](../tests/dm_launch.gd) | 47 | Direct hits, splash, scoring and movement |
| [Presentation](../tests/dm_view.gd) | 45 | Controls, pickups, local HUD, opponents and feedback |
| [Menu](../tests/dm_menu.gd) and [protocol](../tests/dm_protocol.gd) | 41 | Arena choice, host settings and eight-player snapshot |

Connected floor estimates use the 0.25 m sampling grid and exclude the seabed. In On and Auto respectively, Havenkom measured 3,208 and 3,226 m² above water. Westhaven measured 2,965 and 2,982 m² of connected standing area. The campaign minimum only applies to scored single-player levels.

```bash
for suite in dm_menu dm_protocol dm_view dm_bonuses dm_urk dm_havenkom dm_combat dm_launch; do
  godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script "../tests/$suite.gd" || exit 1
done
bash tests/dm_network.sh
```

Separate [ENet loopback runs](../tests/dm_network.sh) passed with a playing host, a guest, a full match, a replacement player and two guests on a dedicated host. Additional two-process checks staged a guest at the sun and then at the water with an empty tank. The guest used normal controls to dive, take the shield and surface in one life in Westhaven On and Havenkom Auto. Both peers agreed on the remaining air, the two shield points and the full tank. An initial run started the bonus during guest loading. Waiting for the first guest input before staging the pickup also verified the active timer at the far end without changing its duration.

Both peers also rotated from Westhaven through Havenkom to Tideworks with Auto enabled. The last map started with no harbour bonuses. A separate command-line launch opened Havenkom as a six-player dedicated server.

**Still open** · Mac mini M1 performance, play across physical machines, and human judgement of bridge exposure, underwater visibility and the balance between the two rewards.
