# ZA-05E · Oilskins, animated players and two new arenas

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

## Dressing Grubbelt and Naatjen

Open **Deathmatch → Customise player** on either tab. Choose a hero, select a row with Up or Down, then use Left or Right to change it. The mouse arrows and D-pad work too. Drag to turn the model. **Save outfits** remembers both designs locally and selects the hero on screen. **Reset** affects only the current draft. Cancel or Escape discards both drafts.

| Row | Choices |
| --- | --- |
| Hat | No hat, viltjen, Zuidwester, tasselled cap, lace bonnet |
| Hair | Hero’s original style, short, long, twin plaits |
| Hair colour | Original, black, chestnut, blond, copper, silver, pink, green, brown |
| Skin | Eight natural tones. Existing blue and turquoise slots now display Sand and Espresso. |
| Shirt / jacket | Three striped shirts, knit, Sunday jacket, three brocades, orange or yellow oilskin |
| Pants / apron | Two breeches, three boezels, orange or yellow bib trousers with boots |

The four new clothing references informed the [bonnet and hair](../project/deathmatch/capsule_head.gd) and [oilskins](../project/deathmatch/oilskins.gd). The black gathered back of the *hulle* closes around a white centre. Jackets have a folded hood, cords and press studs. The bib trousers have crossed braces and dark boots. Try a red stripe with yellow bibs. Jacket colour and trousers remain independent. No reference photos ship with the game.

## Two ways to play Urk

Open **Deathmatch → Host a match** and select the name beside **First arena**. The list shows the seven maps in rotation order. Choose one to return to the host form. Escape or Back returns without changing the map. The default cycle runs Ginkies → Westhaven → Havenkom → De Bult → Ommelebommelestien → Tideworks → Breakwater. All participants need the same build.

- **[De Bult](../project/deathmatch/de_bult.gd)** has four stairways to the 4 m market terrace. Two more climbs reach the 7 m rocket position. An alley stair and an upper crossing lead onto the tiled net loft. Four entrances connect the cellars. Break sight there, or risk the 6 m ridge for double damage.
- **[Ommelebommelestien](../project/deathmatch/ommelebommelestien.gd)** has raised crossings at 3 and 6 m, two moored botters and two kotters. The hulls screen shots and leave room below the keels. Make two running jumps to cross via the stone, follow the boardwalks to stay dry, or swim. Twelve marked slipways lead back out. Both recharge modes refill swimmers.

Each map has twelve starts, a pad for each of guns 2–6, a two-point shield and a ten-second double-damage pickup. The [harbour rules](ZA-05D.md) still apply. The Westhaven and Havenkom layouts remain unchanged.

<details>
<summary>Hidden shields</summary>

On De Bult, hold Crawl beneath the low timber shutters inside the western cellar. There is an exit at each end. At the Ommelebommelestien, dive to the sandy bottom and swim east or west through the lit cleft below the boulder. Hold Jump to surface once clear. The default keys are C and Space.

</details>

The lanes and waterfront take their cues from [western Urk](https://www.openstreetmap.org/#map=17/52.66215/5.59196) © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). The [local account of the Ommelebommelestien](https://touristinfourk.nl/locatie/9501/ommelebommelestien-vroemoer/) informed the offshore setting. The arena layouts, extra piers, stone dimensions and passages are inventions for play. Sensitive sites are omitted. The boats remain moored.

For a dedicated server, run either command from the imported repository root.

```bash
godot --headless --path project -- --dedicated --players 6 --minutes 10 --map de_bult --recharge on
godot --headless --path project -- --dedicated --players 6 --minutes 10 --map ommelebommelestien --recharge auto
```

## Model and network

[Outfit](../project/deathmatch/outfit.gd) preserves all 1,600 original clothing codes, with the two skin substitutions above. Bit 12 extends the shirt field. Bits 13–14 select hair and bits 15–18 select its colour. The host checks each choice before admission. [Snapshots](../project/deathmatch/snapshot.gd) put the outfit, hero, scoreboard colour and ground contact into the four bytes previously used for the outfit, hero and colour. The protocol is **ZA-05E/1**. Eight players with maximum-length four-byte character names still fit in 1,097 bytes before RPC headers.

The [dressed model](../project/deathmatch/dressed_player.gd) builds separate meshes around the waist, neck, shoulder, hips and knees. [Player motion](../project/deathmatch/player_motion.gd) drives them from confirmed movement. It blends breathing, steps, lateral movement, jumps, landing, ducking, swimming, aim, recoil and hit reactions. The [match view](../project/deathmatch/match_actor.gd) keeps the weapon arm attached and resets motion on respawn. The local view adds subtle weapon sway, leaving the camera steady. The editor idles while open and the two small portraits stay still. No joint transforms travel over the network. The server still uses the original collision capsule, aim and gun simulation. Campaign saves, hero statistics and translations are unchanged.

## Verification

**Automated Linux** · Godot 4.8 stable `6b1d9928d`. All 330 focused checks passed.

| Suite | Passed | Coverage |
| --- | ---: | --- |
| [Outfits](../tests/dm_outfit.gd) | 24 | Old files, new options, both heroes, input, saving and cancellation |
| [Menu](../tests/dm_menu.gd) | 22 | Arena selection, controller, return, host and guest settings |
| [Protocol](../tests/dm_protocol.gd) | 40 | All 100,800 codes per hero, colour choices, round trip and dedicated settings |
| [Presentation](../tests/dm_view.gd) | 59 | Both viewpoints, sleeves, movement, jumping, crouching, swimming and respawn |
| [De Bult](../tests/dm_bult.gd) | 83 | Both modes, all seven climbs, roof, connected dry routes and two-way crawl |
| [Ommelebommelestien](../tests/dm_stien.gd) | 102 | Both modes, twelve water exits, four hulls, jumps, dive and equipment |

The connected standing area sampled on a 0.25 m grid measured 1,898 m² with barrels and 1,913 m² with drops on De Bult. Above the water at the stone it measured 3,004 and 3,022 m² respectively. Scored campaign floor targets do not apply to deathmatch.

```bash
for suite in dm_menu dm_outfit dm_protocol dm_view dm_bult dm_stien; do
  godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script "../tests/$suite.gd" || exit 1
done
bash tests/dm_network.sh
```

Separate Linux ENet runs passed for the [playing host, guest, full server, replacement and two dedicated guests](../tests/dm_network.sh). A two-process rotation check carried the selected oilskins and hair through Havenkom, De Bult, Ommelebommelestien and Tideworks. Both new arenas started directly on six-player dedicated servers. The in-engine recording uses scripted controls with first-person and external cameras.

**Still open** · Mac mini M1 performance, play across physical machines, and human judgement of movement readability and weapon balance on the two routes.
