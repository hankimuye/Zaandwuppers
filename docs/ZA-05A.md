# ZA-05A · LAN deathmatch

For the current maps, refills, weapons and server options, see [ZA-05B](ZA-05B.md). This page records the first LAN trial.

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

The owner brought forward a multiplayer weapon trial during single-player production. The Deathmatch menu opens its own session. It never loads an adventure, writes a checkpoint or changes a campaign character. Both characters move identically in this mode. Other players appear as coloured capsules holding their current weapon.

## Play on the same local network

Use the same game revision on every computer. Start the project with F5. Select **Deathmatch** after the splash.

1. Choose **Host a match**, a character and an optional name. Set the player limit from 2 to 8, the duration from 1 to 60 minutes and the starting arena. Defaults are 4 players, 5 minutes, Tideworks and UDP port 24680. The host counts as one player.
2. Select **Start server**. The round starts immediately. Press **Esc** to see the host's local addresses and port. Share the address for the network your guests are on. The match keeps running while the menu is open.
3. On another computer choose **Join a match**. Enter the host's LAN address or host name and the same UDP port. A player can join during play, even during the results interval. If the match is full, try again after someone leaves. For two instances on the same machine use `127.0.0.1`.
4. Hold **Tab** to compare scores. **Esc** opens Resume and Leave Match for a guest. The playing host can end the server here. A departing guest frees a place. A lost host ends the connection.

This first trial uses direct connections on a trusted LAN. Allow incoming traffic for the host application on that network if prompted. There is no public lobby, sign-in, invitation service, host migration or Internet relay.

## Dedicated computer

From the repository root, after importing the project in Godot 4.8, run the following command. The first `--` separates Godot's options from the game's arguments.

```bash
godot --headless --path project -- --dedicated --players 6 --minutes 10 --port 24680 --map tideworks
```

On a Mac with Godot in Applications, the equivalent is

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path project -- --dedicated --players 6 --minutes 10 --port 24680 --map tideworks
```

All four settings are optional. The map can be `tideworks` or `breakwater`. The port range is 1024–65535. Invalid settings exit with status 2. A bind failure exits with status 1. Wait for `DEATHMATCH READY`, then use Join a match on each playing computer. The dedicated process takes no player slot. Its clock starts when the first guest joins. An empty server resets the current arena and waits. Stop it with Ctrl+C.

## The weapon trial

A fresh life starts with the pistol and 24 water units. Walk over a gun to equip it. Each pickup returns after 12 seconds and can then go to another player. Use the usual weapon keys, mouse wheel or configured controller buttons. Look into any blue barrel, dip the nozzle and press the refill binding (E by default). These are the same [weapon and cover rules](../project/player/water_pistol.gd) used by the campaign.

| Default key | Weapon | Reach | Water | Soak per shot | Direct shots for five soak |
| --- | --- | ---: | ---: | ---: | ---: |
| 1 | Water pistol | 10 m | 1 | 1 | 5 |
| 2 | Pressure blaster | 20 m | 3 | 3 | 2 |
| 3 | Double barrel | 6 m | 3 | 2 per jet | 2 if both jets land |
| 5 | Rotary gun | 14 m | 1 | 1 | 5 |

The capsule has a single hit region. The shooter scores a point when an opponent reaches five soak. The soaked player returns after two seconds with a fresh pistol, no carried upgrades and 1.75 seconds of protection. Firing ends protection immediately. There are no campaign enemies, drowsiness, headshots, damage bonuses or campaign scores. Water bombs and rockets need their own networked flight and splash checks before entering this trial.

**Balance question.** A blaster can win in two hits at more than three times the double barrel's reach. The double barrel can also take two shots even at point blank. Start a human test with those two guns, alternating who takes the corner. A win in an automated duel establishes that the rules work. It tells us little about how often a moving player lands both jets.

## Maps and rotation

Both layouts use a 50 × 44 m base with 12 spawn points, four renewable barrels and three weapon pads. The [arena](../project/deathmatch/arena.gd) uses existing masonry and scenery builders. Its markers describe positions. The session owns player choice, pickup availability and scoring.

- **Tideworks** has 1,922.19 m² of connected standing area, two elevated galleries and a rotating wheel. The rotary gun is on the ground beneath the wheel.
- **Breakwater** has 1,886.88 m² of connected standing area. Four climbs reach a bridge with the rotary gun. Players can cross underneath it.

The timer determines the result. Most points wins, with a draw on equal top scores. The result freezes for five seconds. Everyone stays connected as the server switches to the other layout. New rounds reset points, lives, weapons and supplies. The two maps alternate indefinitely.

## Implementation boundaries

- [Session](../project/deathmatch/session.gd) runs Godot ENet on the chosen UDP port. A guest must present the expected protocol and map revisions. The server assigns identity from the sending peer, resolves duplicate names and limits admitted players. The playing host submits actions through the same battle methods as the guests.
- [Battle](../project/deathmatch/battle.gd) steps Jolt on the server. It picks a vacant start, preferring cover and distance. Each [fighter](../project/deathmatch/fighter.gd) uses the existing motor with an eye marker. Only the local [view](../project/deathmatch/view.gd) creates a camera. Losing focus or opening the menu cancels local input without stopping simulation.
- Ordered movement updates carry axes and aim. Numbered fire, use, jump and selection edges travel reliably. An input names its round, life and last observed tick. The server discards stale actions and never transfers an old hit to a new life. The server pays for a shot, tests cover and damage, and awards the point once.
- At 60 physics ticks per second guests send movement at 30 Hz and receive independent [snapshots](../project/deathmatch/snapshot.gd) at 20 Hz. An eight-player test with 16 four-byte characters per name takes 1,081 bytes before RPC headers. Presentation smooths positions, with immediate local aim. There is no client movement prediction or latency rewind. Aim and movement feel on physical machines remain open for review.

## Verification

Automated Linux checks used Godot 4.8 stable `6b1d9928d`. All networking below ran between separate processes on the same Linux machine over loopback.

| Check | Result |
| --- | --- |
| [Arenas](../tests/dm_arena.gd) | 52 checks across the two layouts, spawn positions, access, slopes and live refills |
| [Combat](../tests/dm_combat.gd) | 21 checks for cover, weapon costs, hits, pickup cooldown, protection, scoring, old actions, respawn and frozen results |
| [Protocol](../tests/dm_protocol.gd) | 11 checks for command-line options, eight distinct colours, packet size and exact round trip |
| [Presentation](../tests/dm_view.gd) | 14 checks for cameras, both characters, capsules, inventory, spray, respawn and results |
| [Deathmatch menu](../tests/dm_menu.gd) | 14 checks, plus 20 existing menu checks and 28 existing launch checks |
| [Loopback](../tests/dm_network.sh) | A late guest took the blaster, soaked the host and saw the same score, respawn, winner and second map. A third player was refused at capacity. A replacement joined the continuing match. Two guests filled a separate two-slot dedicated server. |

An additional dedicated run admitted eight clients at once. All eight saw the same roster with distinct starts, colours and names. A deliberately different protocol was rejected. The accompanying clip replays recorded states and shot events from three scripted Godot processes. Starting positions were staged, the first clock was shortened and the intermission was trimmed. The game’s own water effects follow the recorded shots.

To repeat focused checks from an imported repository, use a temporary profile.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
for suite in dm_menu dm_protocol dm_combat dm_arena dm_view; do
    godot --headless --path project --disable-render-loop --single-threaded-scene \
        --fixed-fps 30 --script "../tests/$suite.gd" || break
done
bash tests/dm_network.sh
```

The loopback script uses UDP ports 24689 and 24690 by default and an 18-second first round. Set `DM_PORT` to change the first port and `GODOT` to select an executable.

**Manual Mac mini M1 and two-computer LAN play remain unverified.** Check movement response, firing while strafing, full-server feedback, rejoining after the bridge appears and whether a refill can be recognised while under fire.
