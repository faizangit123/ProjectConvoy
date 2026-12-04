# Test report

## Codex Cloud Linux

Validated with Godot 4.7.2 and Blender 4.3.2 on x86-64 Linux.

| Check | Result |
| --- | --- |
| Godot headless import and normal main-scene startup | Passed. Import and startup completed without engine errors. |
| Headquarters and deployment | Passed. Deploy opened the expedition HUD, advanced the convoy and spawned enemies. |
| Campaign regression | 54 assertions passed, including the first route’s extraction landmark and starting and final objectives. Tested damaged saves, lockouts, steering release, formation, Rally, pause, abandon, defeat, recruitment unlock, crew selection, upgrades, and saved mission rewards. A scripted controller stepped the existing gameplay loop through all three victories. |
| Blender batch conversion | 44 editable `.blend` files written from the tracked GLBs. |
| Asset regeneration | Ran both Python generators in a staging directory using Python 3.12, NumPy 2.2.6, SciPy 1.15.3 and trimesh 4.8.3. All 44 original and 44 regenerated GLBs loaded and contained meshes. Regenerated Mason has 58 parts and 9,140 triangles. |

| Expedition | Distance | Hull remaining | Defeated | Caches | Rescued |
| --- | ---: | ---: | ---: | ---: | ---: |
| Road to Safehouse | 260 m | 100 | 53 | 10 | 3 |
| Industrial Crossing | 340 m | 104 | 59 | 13 | 3 |
| Last Stand | 420 m | 114 | 70 | 17 | 3 |

The campaign automation used deterministic steering, Wedge, available crew abilities and one level each of armor and firepower after the first victory. The last expedition cleared the Overlord gate.

Manual touch sessions, Android export, and physical-device performance remain open. The combat assertions cover gameplay and save behavior. Visual quality, touch ergonomics and animation require separate play-testing.

A 405 × 720 Godot Compatibility renderer capture reproduced the washed-out vehicles. After correcting the glTF color factors and lowering scene lighting, a second capture showed a red pickup, dark wheels, tan escort and orange cache. The 50 campaign assertions also passed with these assets.

Godot imported Mason’s skinned mesh and Rally clip. The campaign checks activate the ability through the HUD, measure arm rotation, verify the active countdown and pause the pose mid-gesture. A Linux Compatibility render confirmed the raised arm on the moving pickup at gameplay and close-up camera distances.

## Windows laptop

Ran `tools/validate_cloud.sh` through Git Bash with the installed Godot 4.7.2 in a temporary project copy with isolated user data. Import and startup passed, and all 56 campaign assertions passed across the three expeditions. The Mason checks cover the active Rally label, the cooldown label and the button becoming available again.

Blender 5.3.0 opened the tracked Mason scene and reported 13 bones and the Rally action. The game opened in the Compatibility renderer for manual play-testing.
