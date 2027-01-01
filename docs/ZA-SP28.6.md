# ZA-SP28.6 · Grubbelt and Naaltjen

**1 January 2027 · Single-player campaign**

Press **V** on the island to switch between Grubbelt and Naaltjen. Look for the gold frame and name below the selected portrait. Landing on the far bank confirms the choice. The pause screen shows the current name. The choice lasts through retries, new levels and returns to the courtyard. On a new launch, choose again before crossing the bridge to a saved adventure.

## Artwork

The woman on the right in the [owner’s second clothing reference](https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTS_-atQv3XFHD9_xnHU_3jCfou5vhEbQ3_FI-U-FiVlhLt7FiElBAaxpI&s=10) guided the edit to the [original illustration](ZA-SP28.5.md). Naaltjen wears a pink patterned bodice, navy short sleeves, a black neckband and a striped apron. The AI-assisted edit removed the woollen shawl. Her weapon hand uses navy, rose and pale trim.

The revised [icon](../project/title/Urker.png) gives Naaltjen an original face with freckles, copper-blonde hair, a wry smile and a fuller build. A later costume reference inspired the gold birds on her bodice. The edit used the previous illustration as its only image input. The selector and combat HUD share a crop of the icon. No reference photographs ship with the game.

### Opening screen

The [new painting](../project/title/zaandwuppers.png) brings Grubbelt and Naaltjen together on the breakwater. Grubbelt wears a yellow oilskin Zuidwester. The AI-assisted illustration used the previous splash and Naaltjen’s icon as references. Godot adds the [editable title](../project/title/lettering.gd) in the sky above them. The [island scene](../project/island_run.tscn) crops Grubbelt’s portrait from the new painting. Naaltjen’s portrait still comes from her icon.

## Implementation

The [island scene](../project/island_run.tscn) holds the names and campaign settings. The selector shows no statistics or character descriptions. Both characters use the same jump impulse, collision shape, underwater air supply, crawl and swim speeds, starting equipment and weapon rules. See the [session design](ZA-02.md#za-sp286--character-names-and-campaign-tuning). The existing adventure and gateway save formats are unchanged.

## Focused Linux verification

Godot 4.8 stable 6b1d9928d, Compatibility renderer and Jolt. Checks used isolated checkpoint directories after a clean import.

| Check | Result |
| --- | --- |
| [Character input and combat](../tests/hero_balance.gd) | 16 passed. Measured acceleration, walking, running and braking for both characters. Walked into the Sun Gate patrol and took shielded and unshielded hits. |
| [Hard crossing](../tests/island_walk.gd) | 29 passed for Grubbelt and 34 for Naaltjen. Each missed the gap, recovered, jumped across, practised shooting and refilling and entered Sun Gate. Naaltjen also returned to the courtyard. |
| [Island progression](../tests/island_progress.gd) and [status bar](../tests/status_bar.gd) | 230 and 11 passed respectively. |
| Presentation | Inspected the selector and combat HUD at 1280 × 720. In a staged Shell Breakwater capture, Naaltjen collected and fired slot 6, spending six units of water. |
| Icons | The 1024 px PNG and all 11 ICNS and seven ICO images decoded at their intended sizes. The largest ICNS image matched the imported PNG. |

After the portrait revision, a fresh import passed the 24 launch and 16 character checks. The selector and Sun Gate HUD retained the full face in the existing crop. All 18 native icon images decoded successfully. The 32 and 64 px images matched pixel for pixel between ICNS and ICO.

With the two-character splash installed, [launch](../tests/title_launch.gd) passed 24 checks covering all five skip inputs and the four-second timeout. The 16 character checks passed again. Inspected the rendered title at 1920 × 1080 and 1280 × 800 and the island selector at 1280 × 720.

Manual play on the Mac mini M1 and visual checks of the exported icons in Finder, the Dock and Windows are still pending. No platform binary was built.

**Next campaign round · ZA-SP29, Quilt Gardens.**
