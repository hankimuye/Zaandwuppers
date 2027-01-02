# ZA-05B · Urk deathmatch and launcher combat

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

Open **Deathmatch → Host a match**. Choose a first arena and **Recharge** setting. Defaults are Ginkies, On, four players including the host, five minutes and UDP 24680. Guests use **Join a match** and inherit the server's rules. Everyone should update to the same build. Press **Esc** to see the active setting and, on the host, the LAN address. The match continues. Hold **Tab** for scores.

## Two ways to refill

| Host setting | What the player does | What other players see |
| --- | --- | --- |
| **On** | Dip the nozzle into a blue barrel and press the refill binding, normally E. | The barrel remains available to everyone. |
| **Auto** | Run through a blue water drop to fill the tank immediately. | A collected drop disappears for eight seconds. Players with a full tank leave it for others. |

In either mode, walk over a new weapon to take it. A weapon you already own refills the shared **24-unit tank** without changing the weapon in your hands. Even with a full tank you take the duplicate off the pad. Both new and duplicate guns return after 12 seconds. A refill preserves the firing delay.

For example, pick up a rocket launcher and then a water-bomb launcher. Fire two bombs. When you return to the rocket pad after it reappears, the tank goes from 8 to 24 and the bomb launcher stays equipped. This gives another player a reason to challenge you for the pad.

**Balance trial.** Keep barrels as the default until players have tried both rules. On the same map with the same players, compare two short rounds. Notice how often an empty tank interrupts a chase, whether anyone can monopolise the rocket pad and whether stopping to dip creates a fair opportunity for an opponent. Eight seconds for a drop is provisional.

## Arenas

The default rotation is **Ginkies → Westhaven → Tideworks → Breakwater → Ginkies**. The first map setting chooses the starting point in this cycle. Each map has twelve starts and one pad for each of guns 2–6. Scores, gear and pickups reset after each five-second results screen. The host's recharge setting persists.

| Map | Connected floor with barrels | Refill locations | How it plays |
| --- | ---: | ---: | --- |
| Ginkies | 886 m² | 4 | Cut through tight passages between gabled houses. The main lane runs from the raised stoop towards the lighthouse. Two stairs lead back up. |
| Westhaven | 2,930 m² | 6 | Cross on the gantry, slip underneath or take the outer pontoon. Shoot across the moorings. The rails keep players on land. |
| Tideworks | 1,922 m² | 4 | Climb opposite galleries for bombs and rockets. The rotary gun sits under the wheel. |
| Breakwater | 1,887 m² | 4 | Choose the high bridge or the launcher pads on opposite sides below. |

The standing-area check samples connected, capsule-clear positions at 0.25 m intervals. Auto opens up the barrel footprints. The two new arenas measure 898 m² and 2,948 m² with drops. The solo floor target applies only to scored campaign levels.

### Urk references

The [present-day map](https://www.openstreetmap.org/#map=18/52.66125/5.59415) informed the relationship between the lighthouse, the lanes near Schoolstraat and Pieter Hakvoortstraat, the [Botterschuur](https://www.openstreetmap.org/node/3089670480) and the Westhavenkade piers. Map reference © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). The original arena layouts compress distances and change routes for play. They contain no downloaded map tiles, building outlines or historical project data.

Sand heaps take the place of the graveyard, Vissersmonument and war memorial in the fictional landscape. None of those sites appears as a model, objective or named location. The lighthouse is a landmark outside the combat boundary. The original castle courts also now look out over Urk's rooftops and tower.

The [lighthouse model](../project/deathmatch/urk_lighthouse.gd) uses the [RCE description](https://monumentenregister.cultureelerfgoed.nl/monumenten/35880) for the 13.90 m white masonry, arched windows, wall anchors and lantern gallery. The [Nederlandse Vuurtoren Vereniging](https://www.vuurtorens.org/vuurtoren/urk/) lists 18.5 m overall. The red lantern base, copper dome, keeper's house and engine room follow [photographic references](https://vuurtorensinnederland.nl/wp-content/uploads/2025/04/De-vuurtoren-van-Urk-april-2025.pdf). The adjoining buildings and fine detail are estimated from photographs. The tower group renders as one static mesh.

## All six weapons

Each player starts with a pistol. Five soak points award the attacker one point. A soaked player returns after two seconds, with 1.75 seconds of protection that ends on firing. Heroes have equal movement and soak in deathmatch.

| Key | Gun | Water per shot | Shots per tank | Soak | Time between shots |
| --- | --- | ---: | ---: | --- | ---: |
| 1 | Water pistol | 1 | 24 | 1 | 0.20 s |
| 2 | Pressure blaster | 3 | 8 | 3 | 0.33 s |
| 3 | Double barrel | 3 | 8 | 2 per jet | 0.65 s |
| 4 | Water bombs | 8 | 3 | 4 / 2 / 1 | 0.85 s |
| 5 | Rotary gun | 1 | 24 | 1 | 0.13 s |
| 6 | Water rockets | 12 | 2 | 6 / 3 / 1 | 1.10 s |

A bomb arcs over low cover. Its splash bands end at 1.15, 2.15 and 2.80 m. A rocket flies straight at 18 m/s and its bands end at 1.35, 2.70 and 3.60 m. A direct hit counts once at full power. A wall can shelter a nearby opponent. Shooting the ground at your feet gives a jump boost without soaking yourself. The tighter map makes it particularly important to test how often a player can chain full-power rockets and refills.

## Dedicated host

From the repository root after importing the project, a Mac host can run

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path project -- --dedicated --players 6 --minutes 10 --port 24680 --map westhaven --recharge auto
```

Use `godot` in place of the application path on Linux. Alternatives for `--map` are `ginkies`, `westhaven`, `tideworks` and `breakwater`. Use `--recharge on` for barrels. Both arguments are optional. The dedicated host takes no playing slot. See [LAN setup](ZA-05A.md#play-on-the-same-local-network) for joining instructions.

## Implementation

- [Server options](../project/deathmatch/server_options.gd) and the [host menu](../project/title/deathmatch_setup.gd) configure the same [session](../project/deathmatch/session.gd). The round message sets the mode before either side builds the arena. The protocol revision covers all four layouts.
- [Battle](../project/deathmatch/battle.gd) owns pickup cooldowns, payment, flight, impacts, jumps and scoring. All players see the same missing pickups through ordinary snapshots. The [arena](../project/deathmatch/arena.gd) chooses barrels or drop positions, and the [view](../project/deathmatch/view.gd) draws the drops.
- [WaterProjectile](../project/player/water_projectile.gd) retains its default solo effects. In deathmatch the server runs that trajectory and collision code without graphics. Clients receive reliable launch and impact events, draw [cosmetic flight](../project/deathmatch/flight_view.gd) and show confirmed hits. A guest joining mid-flight receives the current position and velocity. Old shots expire silently on timeout, shooter departure, shooter knockout or round end. They cannot score against a newly respawned target.
- Campaign rules, save data and translation behaviour are unchanged.

## Verification

Automated Godot 4.8 stable `6b1d9928d` on Linux passed **289 focused checks**.

| Suite | Passed | Coverage |
| --- | ---: | --- |
| [Urk arenas](../tests/dm_urk.gd) | 116 | Connected routes, starts, sight lines, four climbs, all weapon and refill positions, pier rails and shots across water |
| [Castle courts](../tests/dm_arena.gd) | 64 | Launcher access, perimeter after jump boosts, stairs, spawn separation and refills |
| [Launcher and refill rules](../tests/dm_launch.gd) | 26 | Delayed splash, cover, stale lives, duplicate guns, contested drops and measured jumps of 2.34 m and 3.88 m |
| [Existing combat](../tests/dm_combat.gd) | 21 | Other guns, scoring, protection and reset |
| [Presentation](../tests/dm_view.gd) | 27 | Both viewpoints, gun switching, projectiles, cancellations, drops and HUD |
| [Menu](../tests/dm_menu.gd) | 17 | Host and guest choices, gamepad navigation and validation |
| [Protocol](../tests/dm_protocol.gd) | 18 | Four maps, CLI options and an eight-player state of 1,081 bytes before RPC headers |

Separate [ENet loopback runs](../tests/dm_network.sh) used multiple Linux processes. A guest soaked the host with the blaster, picked up a drop and scored again with a bomb and rocket. The pair saw the same score and map change. The server refused an extra guest, then admitted a replacement. A dedicated Westhaven server used On with two guests. A further staged join during a rocket flight verified the remaining trajectory, expiry and all four map transitions with Auto. The timing of this last test was accelerated. Linux Compatibility captures used software rendering.

```bash
for suite in dm_menu dm_protocol dm_combat dm_launch dm_view dm_arena dm_urk; do
  godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script "../tests/$suite.gd" || exit 1
done
bash tests/dm_network.sh
```

**Still open** · Mac mini M1 performance, play across physical machines, and human assessment of water pacing and launcher balance.
