# ZA-SP29 · Six exits off the starting line

**2 January 2027 · Campaign routes**

The entrance stays boarded after the key turns. Look for an arched turquoise door with a gold lock and an EXIT sign elsewhere in the level. Coloured paving, flags, rails and short landmark hints help the player find it. The launch position and start line stay put.

| Level | Where to look after the key | Door centre (x, z) | Connected floor |
| --- | --- | --- | ---: |
| Bucket Bazaar | Turn back from the high walk landing towards the cistern. Look for a roof bucket on the east shop. | 11.75, 13 | 11,750 m² |
| Pennant Run | Descend through the low pennants. Cross beneath the high walk to the foot of the signal mast. | 33.25, −5 | 10,896 m² |
| Rattleworks | Follow the low ore rails beneath the crown gear. The gap in the west rail of the spillway offers a direct drop. The stepped route still works. | −9, −35.75 | 9,754 m² |
| Reed Locks | Take the open sluice back to the fork, then follow the red paving to the west wharf. | −46, 42.75 | 10,452 m² |
| Bell Foundry | Pass through the raised shutter and turn towards the red arch. Check its near buttress. | 16, 44.25 | 10,417 m² |
| Crown Reef | Cross the raised causeway and follow the blue quay east. Walk around the end of the coral terrace to the seaward side. | 48.25, 60 | 11,263 m² |

The level scripts position the original `ExitGate` and build its surround through `market.gd`. The same gate still drives the machinery through `unlocked_tick`. Keys, enemy rosters, treasure and completion rules remain with the encounter. Each changed layout has a new revision.

## Linux checks

Godot 4.8 passed the six individual floor tests at 0.25 m spacing, including physical obstruction before the key and a valid crossing after it. The areas above are rounded estimates. The doors were also inspected in the Compatibility renderer with Mesa software rendering.

`tests/exit_paths.gd` stages a Medium player at the real key, then at the last junction with live enemies. It follows each final approach using ordinary movement and mouse input. All six finishes registered under fire. The continuous route scripts use those same final approaches.

```sh
godot --headless --path project --disable-render-loop --single-threaded-scene --fixed-fps 30 --script ../tests/exit_paths.gd
```

These checks cover the new routes in isolation. Full combat replays from level start, unaided discovery and manual Mac M1 play remain open.
