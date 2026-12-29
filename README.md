# Attack of the Zaandwuppers

A family-friendly first-person water fight inspired by Urk folklore. The campaign starts on an invaded island. Inside the sandcastle, players tackle four worlds in order. Each world has five levels. Completing a world unlocks the next. The same levels should later support deathmatch.

**Current step · [ZA-02 · Architecture and integration design](docs/ZA-02.md)**

The [requirements](docs/ZA-01.md) specify four sequential worlds of five levels each. ZA-02 proposes how to share gameplay across modes and preserve progress on replay. The [implementation plan](docs/ZA-02.md#6-proposed-implementation-rounds) starts with movement in a neutral courtyard. Implementation awaits approval.

## Framework reuse assessment

**29 December 2026 · Recommendation for review**

Source reviewed at [Urk 1832, `framework-only` · dbeff4b](https://github.com/hankimuye/urk-1832/tree/dbeff4b8110d612e35ec2630a3664562392802b7). The [earlier FPS proposal](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/review/Step-5A.md) supplies gameplay ideas. This assessment assumes an independent game with its own releases, settings and saves. No implementation has started.

**Reuse selected components.** Start with a separate Godot 4.8 project using Compatibility and Jolt. Bring across individual components when a playable feature needs them. Record the upstream revision, paths and relevant tests for each import. Review updates individually. Defer a shared library until both games need the same changes.

### Components worth reusing

| Component | Recommendation | Evidence and limits |
| --- | --- | --- |
| [Spatial audio mixer](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/audio/session_mixer.gd) | Reuse unchanged for splashes, footsteps, enemy warnings and menus. | Runs independently with one local listener. Supply game sounds and events separately from Urk’s wildlife and environment scheduler. |
| [Save slots](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/persistence/slot_store.gd) | Reuse the two alternating files and recovery checks when campaign saves are needed. | Keep the 32-character hexadecimal `adventure_id` and give the game its own user directory. Define a campaign payload for gateways, checkpoints and progress. Urk’s [session saves](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/foundation/session/world_session.gd#L1335-L1377) require a clock and player. |
| [Input bindings](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/input/logical_binding.gd) and [preferences](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/persistence/preference_file.gd) | Keep the binding format and recovery logic. Adapt the settings. | [Existing actions](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/input/input_preferences.gd#L4-L26) include flight and use left click for inspection. Separate fire from use. Drop animal and seasonal options. |
| [Geometry checks](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/physics/physical_geometry.gd) | Reuse for authored meshes if needed. | Triangle, convex shape and scale checks load with just `placement_transform.gd` and `geometry_checks.gd`. Godot and Jolt handle live collisions. |
| [Language catalogue](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/localization/catalogue.gd) | Available unchanged if needed. | Keep translation functionality frozen. Game text belongs here, separate from the historical journal. |

### What needs adapting

**Give the FPS its own session.** [Urk routes input to one player](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/foundation/session/world_session.gd#L674-L694) and pauses the whole session. A deathmatch needs independent players, including when the host opens a menu.

The [dry demo](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/worlds/demo_dry/ordinary/manifest.tres#L226-L241) selects geography, physical geometry, player and interaction. Its [session](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/foundation/session/world_session.gd#L4-L28) still loads scripts for weather, ecology and sailing. The [player provider](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/player/player_provider.gd#L1-L16) alone reaches **113 scripts** counting itself and following literal GDScript `preload` and `extends` references recursively. This count measures code dependencies only.

- **Movement.** Adapt walking, jumping, slopes, mouse look and [capsule clearance](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/player/native_pose.gd#L14-L50). Give each actor its own movement state. Keep the camera local and cancel held inputs on focus loss. Check occupied respawn points separately because the current clearance mask excludes players.
- **Creatures.** The [local detour helper](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/ecology/creature_detour.gd) could guide a Korrel around a crate on one floor. It requires a way to check each step. Jump arcs, routes between floors and attack decisions need their own rules. Enemy activity must stay independent of scenery detail settings.
- **Levels.** Share one layout and collision model. Place enemies, secrets and quest locks for solo play. Define separate spawn points, pickups and door states for deathmatch. [Urk’s zone checks](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/progression/progression.gd#L195-L210) ignore height. Use 3D triggers so crossing a gallery cannot reveal a secret downstairs.
- **World.** Borrow the [static lighting settings](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/environment/astronomy/reference_lighting.gd#L17-L26) for sunny days and clear nights with summer foliage. Leave historical reconstruction, weather, seasons, ecology and sailing in Urk. A refill point needs no water simulation. Revisit swimming only when a level needs it.
- **Level creation.** The [existing importer](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/addons/authoring/model_import.gd) accepts one reviewed test model. The [Valve 220 mapping trial](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/review/Step-5A-mapping.md) is promising for editor use. Player-built maps still need validation before distribution.

### What the FPS needs of its own

1. **Combat and match rules.** Resolve shots, water use and cover once, locally in solo and on the host in LAN play. An [inspection click](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/framework/interaction/interaction_provider.gd#L266-L294) cannot determine a hit. Reject duplicate shots and commands from an earlier life.
2. **Campaign.** Build water refills, sleepiness, enemy behaviour, boss encounters and gateway progress. Track unique eligible enemies defeated, secrets found and treasures collected per attempt for the three end-of-level percentages.
3. **Deathmatch.** Add host-controlled score, respawning, time and victory limits. Defer internet play.

### Reuse evidence

**Automated Linux checks** used Godot 4.8 stable `6b1d9928d`. The [dry check](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/tools/wp04e/runtime.py) verified the [inventory](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/tools/wp04e/runtime.lock), startup and world opening (237 resources). In separate temporary projects the original [mixer](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/tests/presentation/mixer.gd), [save slots](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/tests/persistence/run_slots.gd) and [preferences](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/project/tests/persistence/run_preferences.gd) tests passed 26/26, 26/26 and 7/7 respectively. Bindings, catalogue, geometry, lighting and the detour helper passed isolated script checks only. Gameplay, networking and Mac mini M1 performance remain unverified.

Urk Step 4CV remains pending. No Phase 4 change is needed for FPS planning. Demo assets still await [publication clearance](https://github.com/hankimuye/urk-1832/blob/dbeff4b8110d612e35ec2630a3664562392802b7/CURRENT.md#step-4cu--demo-asset-review).
