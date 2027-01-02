# ZA-05C · Urker player configurator

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

Open **Deathmatch → Customise player** before hosting or joining. Choose Grubbelt or Naatjen. The two tabs keep separate outfits, so you can dress both before saving. The player on screen when you save becomes your match character. Both players can use every piece.

## Dressing a player

Click the arrows beside the model, or use Up and Down to choose a row and Left and Right to change it. The controller D-pad works the same way. Drag the model to see the back. The gold mark under each name shows your place in the row.

| Row | Choices |
| --- | --- |
| Hat | No hat, viltjen, Zuidwester, tasselled cap, lace bonnet |
| Skin | Pearl, peach, amber, copper, umber, walnut, sea blue, turquoise |
| Shirt | Red, blue or teal stripes, fisherman’s knit, Sunday jacket, blue, berry or green brocade |
| Pants / apron | Navy or sand breeches, blue, red or checked boezel over a dark skirt |

**Reset** restores the current character’s starting outfit. **Cancel**, Esc or controller B discards both drafts. **Save outfits** writes both selections to `user://deathmatch_outfits.cfg`. A missing or invalid entry falls back to the corresponding character’s default. Changing clothes preserves the nickname, connection details and host settings. Campaign characters and saves are unchanged.

## From the references to the match

The owner’s drawing supplies the capsule shape and four pairs of arrows. The supplied clothing photographs guide the black neck cord, gold collar studs, paired silver discs, lace edging, brocade and striped boezel. The game builds the meshes and [cloth patterns](../project/deathmatch/urk_fabric.gd) in Godot. No reference photos are distributed. These are stylised outfits for the game.

- The rotating [preview](../project/title/outfit_preview.gd) and the two small menu portraits share the [opponent model](../project/deathmatch/dressed_player.gd). Each preview draws on demand. The cloth materials and filtered texture tiles are shared.
- In play the local weapon sleeve uses the selected shirt fabric. Brocade lies over dark sleeves. For other players the aiming arm moves from the shoulder to the current gun. Name tags and mitts carry the scoreboard colours so two matching outfits remain distinguishable.
- All cosmetics use the original movement and hit capsule. A wide hat, skirt, shoes and sleeve add no collision. The dedicated server builds no character art.
- Update every participant and server together. The LAN protocol is now `ZA-05C/1`. The [host](../project/deathmatch/session.gd) checks the four indices before admitting a player. Three bits per index fit in a two-byte field per player in each [snapshot](../project/deathmatch/snapshot.gd). An eight-player test with 16 four-byte characters per name used 1,097 bytes before RPC headers. Joining during a round requires no additional wardrobe message.

## Verification

Automated on Linux with Godot 4.8 stable `6b1d9928d`. The five focused suites passed 124 checks.

| Suite | Passed | Coverage |
| --- | ---: | --- |
| [Outfits](../tests/dm_outfit.gd) | 23 | Both tabs, independent drafts, drag, keyboard, mouse, D-pad, reset, cancel, save, reopen and invalid entries |
| [LAN form](../tests/dm_menu.gd) | 17 | Host and guest setup, validation and navigation |
| [Protocol](../tests/dm_protocol.gd) | 22 | All 4,096 codes checked against 1,600 valid combinations, round trip and packet size |
| [Match view](../tests/dm_view.gd) | 35 | Both viewpoints, fabric, gun grip, protection, weapon changes, respawn and departures |
| [Menu flow](../tests/menu_flow.gd) | 27 | Existing main menu and campaign flow |

Separate [ENet loopback runs](../tests/dm_network.sh) verified different outfits on the remote models after respawn and rotation. An invalid outfit was refused before a replacement joined the vacant slot. Two guests also joined a dedicated server. The Compatibility captures used Linux software rendering, including a staged three-player view in Ginkies.

To repeat after importing the project, run from the repository root with an empty test profile.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
for suite in dm_outfit dm_menu dm_protocol dm_view menu_flow; do
  godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script "../tests/$suite.gd" || exit 1
done
bash tests/dm_network.sh
```

**Manual checks still open** · Mac mini M1 performance, physical controller feel and play between separate machines. Check how quickly two players in similar outfits can be identified at a distance in Westhaven.
