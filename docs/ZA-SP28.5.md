# ZA-SP28.5 · The Urker heroine and application icon

**1 January 2027 · Single-player presentation**

This note records the first version. See [ZA-SP28.6](ZA-SP28.6.md) for the current names, clothing, icon and campaign controls.

Press **F5** in Godot 4.8. The approved splash screen still shows the fisherman. On the island, **V** switches between him and the woman in traditional Urker dress. The larger, gold-framed portrait is active. The pause screen lists the key. Once you land on the castle bank, the selected portrait follows you through the courtyard and into combat.

The heroine wears a rose cuff, dark stripe and cream sleeve. The fisherman keeps his blue sleeve. In first person the portrait stays visible even when the weapon hides most of the hand. Both start with the same pistol, movement, collision and water supply. The launcher in the icon is the regular slot 6 pickup.

The choice lasts for the run, including retries and returns to the courtyard. On a fresh launch, the fisherman is selected by default. Choose either character before crossing a bridge to resume that difficulty’s checkpoint. No save migration is needed. Standalone level tests keep their existing appearance. Multiplayer, full-body models and final character names remain open.

## Artwork

The [costume photograph supplied by the owner](https://prod-img.telegraaf.nl/public/incoming/ll0eyj-kledendracht-vrouw-369-def-online-16-9.jpg/alternates/BASE_FOUR_THREE/Kledendracht%20VROUW%20369%20DEF%20Online%2016-9.jpg) guided the rolled hair, lace-edged cap, black neck ribbon, pink floral bodice, striped shawl and apron. The heroine is a fictional illustrated character. The AI-generated painting also used a render of the game’s [water rocket launcher](../project/player/rocket_launcher.gd) and the existing splash painting as visual references. Only the resulting artwork ships in the icon. It carries no working title.

| Setting in [project.godot](../project/project.godot) | Asset |
| --- | --- |
| General application icon | [Urker.png](../project/title/Urker.png), opaque 1024 × 1024 |
| Native macOS icon | [Urker.icns](../project/title/Urker.icns), 11 representations including Retina |
| Native Windows icon | [Urker.ico](../project/title/Urker.ico), seven sizes from 16 to 256 px |

## Verification

Godot 4.8 stable 6b1d9928d on Linux with Compatibility and Jolt. Import the project first. In a clean checkout the island scene now needs both portrait textures.

- The [island walk](../tests/island_walk.gd) passed 34 checks with `hard miss woman`. It switched both ways, rejected input during pause and after the crossing, recovered from a missed jump, practised shooting and refilling, entered Sun Gate and returned to the courtyard. The default fisherman passed 27 checks on Easy.
- [Launch](../tests/title_launch.gd) passed 24 checks, [HUD and equipment](../tests/status_bar.gd) passed 11, and [island progression](../tests/island_progress.gd) passed 230 with isolated checkpoints.
- Inspected the character choice, combat portrait and low wakefulness in Compatibility renders. A staged Shell Breakwater capture collected and fired slot 6 with the heroine selected. One rocket spent six water units. The imported PNG and all 18 native icon images decoded at their expected sizes.
- Manual verification of the exported Mac mini M1 app in Finder and the Dock, and the exported Windows executable, is pending. No platform binary was built in this round.

**Next planned campaign round · ZA-SP29, Quilt Gardens.**
