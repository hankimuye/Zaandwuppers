# ZA-SP04.3 · The Korrel at Sun Gate

**30 December 2026 · Single-player art and combat**

Open [Sun Gate](../project/sun_gate_trial.tscn) in Godot 4.8 and press **F6** for Medium. Walk towards the first two guards. Watch the nearer Korrel patrol, then get close enough for it to crouch. Its eyes brighten, the shell crest lifts and a fistful of sand comes up over its shoulder. Sidestep as the sand leaves the hand. A hit or a close pass can warn its partner.

## Visual direction for the game

The owner selected Drulepuul A as the reference for the whole game. Use weathered coastal materials and distinctive silhouettes. Let worn objects tell the joke. One creature shelters under a dented bucket, another wears overlapping mussel shells and a twisted rope with a brass fitting. Keep summer colours and strong sunlight. Show danger by changing stance, expression and movement. No arrows or floating attack symbols.

Apply this direction as the remaining enemies, environments, weapons and menus are built or revised. This round delivers the Korrel. The previous round delivered the Drulepuul. The heavier enemies still use their earlier prototype art.

The [sculpt](../project/campaign/korrel_sculpt.gd) borrows the swept crest and hooked profile from concept C. The low body and oversized hands suit a hopping thrower. The [view](../project/campaign/korrel_view.gd) uses the actual distance covered for the walking cycle and the attack clock for the wind-up. The sand in the hand marks the launch point. The existing body and head targets follow the crouch and jump. Aim at the eyes, below the ornamental crest. The sand darkens with each soaking hit. When the Korrel falls asleep it folds from its current pose and stops blocking the player.

## Provisional resistance

The Sun Gate patrols and [Bucket Lane](ZA-SP04.md) Drulepuuls share this tuning. A direct pistol hit on the head or bucket contributes two points. A body hit contributes one. Surviving a hit leaves the attack active. The game still fixes difficulty for the entire adventure at the bridge.

| Difficulty | Pistol body hits | Pistol headshots | One headshot and one body hit |
| --- | ---: | ---: | --- |
| Easy | 2 | 1 | First headshot ends the fight |
| Medium | 3 | 2 | Enough |
| Hard | 4 | 2 | One point short |

On Medium, a pistol headshot gives an advantage while the second guard still has time to react. The pressure blaster can finish a fresh guard with one accurate headshot. In Bucket Lane an accurate double-barrel split can catch both buckets at once. The weapon costs, supply placements and attack damage stay the same. The HUD reports a damp hit without guessing how many shots remain. The stationary Korrels in the old courtyard fixtures and campaign placeholders retain two points. The Zaandkieper and Zaandskipper retain five and sixteen respectively.

## Automated Linux verification

Godot 4.8 stable 6b1d9928d, Compatibility, Jolt, 60 physics ticks per second. The [continuous runs](../tests/sun_gate_run.gd) sent keyboard and mouse events from the entrance to the exit. Each full circuit used the starter pistol, took the entrance shield, broke the crate for the reserve pack and returned to the entrance barrel before heading west. It used both staircases and collected the key, one secret and both pearls. All sixteen Korrels were asleep at the exit. Six of the shots in each total opened the crate.

| Full Sun Gate circuit | Time | Shots | Sand throws | Peak drowsiness | Water at exit |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 138.8 s | 37 | 8 | 40% | 5 |
| Medium | 146.7 s | 48 | 15 | 40% | 2 |
| Hard | 148.4 s | 52 | 19 | 60% | 1 |

The route deliberately takes a hit to check recovery. It favours the eyes when water runs low. All runs covered 567.4 m. On Hard the final four guards cost eleven units from a full twelve. The renewable entrance barrel remains within reach after the drop. Check how often first-time players run dry here before raising resistance again. These scripted results measure resource use and completion. They cannot establish how difficult the fights feel.

The direct Medium west route used the pistol and finished in 60.9 seconds with nine water. The east route used the pressure blaster and finished in 58.0 seconds with ten. Both soaked seven guards. The patrol and refill demonstration passed. The [watch checks](../tests/sun_gate_watch.gd) passed 17/17 and [Drulepuul checks](../tests/drulepuul.gd) passed 25/25. The three Bucket Lane runs retained full scores. Original courtyard encounter, hit zone and mixed encounter checks also passed.

Run from the repository root.

```sh
godot --headless --path project --fixed-fps 60 --script ../tests/sun_gate_watch.gd
for mode in easy medium hard
do
    godot --headless --path project --fixed-fps 24 --script ../tests/sun_gate_run.gd -- full "$mode" || exit 1
done
```

The posed close-up uses an extra camera on the gallery. The silent first-person clip uses normal controls on Medium, showing three body shots on the first patrol and a headshot plus a body hit on its partner. Godot rendered it offline with the project settings at 1280 × 720, 24 fps on Linux software OpenGL.

**Manual Mac mini M1 verification pending.** Check frame pacing with the full patrol, readability of the wind-up at pistol range, aiming under the crest and the return route's water margin. No checkpoint or campaign route changes.

**Next round · ZA-SP05.** Build the two approaches and high return shortcut for the full-size Bucket Bazaar prototype. Test the starter pistol water budget with the tougher Drulepuuls before placing the larger fights.
