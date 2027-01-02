# ZA-SP30.4 · Main menu and saved games

**2 January 2027 · Godot 4.8 stable · Compatibility · Jolt**

The four-second splash opens the [main menu](../project/title/menu.tscn). Enter, Space, Escape, left click, A, B and Start skip the splash. Use the mouse, arrow keys and Enter, or the D-pad and A to navigate. Esc or B goes back. At the top level, leaving requires confirmation.

## Starting and resuming

**New Game** offers Grubbelt and Naatjen. The choice holds from the first step on Urk through retries, courtyard visits and subsequent loads. The corrected display name keeps the same character ID. The island’s three bridges still decide difficulty. The first successful crossing creates a separate checkpoint even when the same hero has already taken that bridge in another game.

**Load Game** shows four games per page, newest first. Each has a destination, hero, difficulty and local save time. Crossing a bridge or finishing a world saves a courtyard start. Other required exits save the next level entrance and equipment. Mid-level position, kills and pickups are temporary. To return to the menu, pause and press M or View. The same shortcut works on defeat and results screens. Standalone F6 trials retain their own lifecycle.

The [save library](../project/campaign/save_library.gd) reads the existing two-file store. Each new adventure has a random ID, a `three-bridges-v2` campaign revision and a profile containing the hero ID and difficulty. The first checkpoint records `bridge` before the first scored exit. Subsequent commits follow the existing world route. The three older bridge IDs still identify their original difficulties. Those saves did not record a hero. Opening one asks for a hero and creates a new copy. Players can keep or delete the earlier save themselves.

Opening and deletion both recheck the selected record. Delete defaults to Cancel. On confirmation, the [store](../project/campaign/slot_store.gd) verifies the generation and digest and removes the backup before the primary. It only removes the two recognised slot files. The menu excludes the independent gateway trial, unknown revisions and unusable saves. A valid fallback appears as Recovered.

## Settings and About

- **Controls** shows 17 keyboard and mouse actions and nine controller actions. Select one to rebind it. Duplicate assignments give the name of the conflicting action. Esc or View cancels. Reset affects the selected device after confirmation. The device choice and bindings persist in `user://controls.cfg`.
- **Controller** enables gamepad play alongside keyboard and mouse. The left stick moves and the right stick aims. Both use a 20% dead zone. LT runs, A jumps or surfaces, B crawls or dives, X uses or refills and RT fires. LB and RB cycle collected weapons. Y retries and Start pauses. Disconnecting a controller in this mode pauses play. Controller menu navigation works before the player enables it.
- **Sound** has independent 0–100% sliders with preview buttons. Volumes apply live and persist in `user://sound.cfg`. Effects default to 80% and music to 65%. The [effects](../project/player/water_audio.gd) cover all six shots, successful refills and the slider preview. The [original twelve-second theme](../project/title/harbour.ogg) plays once when the menu first opens and stops when the game begins. Future level music can use the Music bus. The levels have no background score yet.
- **About** introduces the Urk bedtime story, the game and the Urk 3D project. The working title remains separate from the artwork.

## Verification

Automated on Linux with Godot 4.8 stable `6b1d9928d`. These checks use test profiles. The menu walkthrough refuses to write over existing campaign games or preferences.

| Test | Passed | Coverage |
| --- | ---: | --- |
| [Title launch](../tests/title_launch.gd) | 28 | Skip, timeout, repeat protection, focus and idle menu |
| [Menu flow](../tests/menu_flow.gd) | 20 | Mouse, keyboard and simulated pad events through settings, character choice, pause, resume and deletion |
| [Menu saves](../tests/menu_saves.gd) | 23 | Independent games, stale selections, next entrance, recovery, deletion and trial isolation |
| [Controls](../tests/player_controls.gd) | 25 | Persistence, conflict handling, sticks, triggers, weapon selection and pause |
| [Sound](../tests/menu_sound.gd) | 20 | Mixer levels, mute, persistence, previews, successful shots and refills |

The separate island progression check passed 283 assertions through the 4-3 entrance. A Hard walk with Naatjen reached Sun Gate and returned to the courtyard. Temporary pre-menu fixtures on all three difficulties retained their original contents after import. Linux Compatibility captures covered all pages and the handoff into gameplay. The recording uses sample saves and edited timings.

To repeat the menu checks on Linux, first let Godot import the project. Run from the repository root in a fresh test directory for each suite.

```sh
for suite in title_launch menu_flow menu_saves player_controls menu_sound
do
    XDG_DATA_HOME="$(mktemp -d)" godot --headless --path project --fixed-fps 30 \
        --disable-render-loop --single-threaded-scene --script "$PWD/tests/$suite.gd" || break
done
```

**Manual checks pending** on Mac mini M1 include menu scaling, pointer capture on return, keyboard layout, speaker levels, a physical controller and reconnect behaviour.

**Next proposed round · ZA-SP30.5.** Resume campaign-wide pursuit and weapon balancing. Compare both Sun Gate staircases with Midnight Nursery, then check the other maps in small groups. This menu round leaves combat tuning and shared level geometry alone.
