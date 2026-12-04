# Project Convoy v0.2 — campaign prototype

Extract the entire ZIP into a NEW folder, not over your existing working v0.1.1. Import `ProjectConvoy/project.godot` in Godot 4.7.2 (your installed version) and press F5. Headquarters appears at startup; click Deploy. Steer with A/D or arrows, hold LEFT/RIGHT or drag on the road on a touchscreen. Combat is automatic. Collect orange caches and approach survivors. Column/wedge changes position and damage reduction. Crew ability has a 20-second cooldown. II pauses.

## Progression
Three expeditions, initially locked except Road to Safehouse. Completing it unlocks Elena and Industrial Crossing. Completing the second unlocks Last Stand and its boss encounter. Salvage from kills, caches, rescues and mission rewards buys armor/firepower and recruits the remaining survivors. Progress is saved locally in `user://convoy_campaign_v2.json`. This build has a new project name and does not migrate any older saves. Abandoning a mission does not award salvage.

## Art and production
All 44 GLB files are editable prototype geometry. Mason has a new beveled, separately assembled character blockout with modeled face, hair, clothing, gear and boots. It is NOT the high-quality concept sculpt, nor is it skinned or rigged. Other survivors, vehicles, creatures and buildings remain earlier blockouts. Two synthesized prototype sound cues are included. The headquarters is a functional menu, not a buildable 3D settlement. Enemy roles are simplified; some differ primarily by speed/HP. Missions share a road template. No Android APK, final textures, full animation library, real physics collisions, commercial branding clearance, final audio or mobile benchmark.

For Blender, import `assets/characters/mason.glb` through File > Import > glTF 2.0. Existing `tools/import_in_blender.py` batch-converts all GLBs into `.blend` files when run in Blender. Save current work first. `tools/refine_mason.py` regenerates the enhanced Mason blockout using Python with numpy and trimesh; it is not necessary to run it to play. Running `generate_models.py` recreates the original blockouts and overwrites Mason, so run `refine_mason.py` afterwards if regenerating.

## Local validation
This build is not engine-tested here. In Windows PowerShell from the project directory, run:

```powershell
powershell -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\validate_on_windows.ps1
```

If downloaded scripts are blocked, inspect the file and use `Unblock-File .\tools\validate_on_windows.ps1` before running. Or simply import in Godot and press F5. The optional validation script uses your previously shown Godot path; pass `-GodotExe 'D:\actual\Godot_console.exe'` if different. It runs the import and a short startup smoke test, not a gameplay or performance test. Share `validation.log` if it reports errors. Play through all missions and test save/reload, abilities and upgrades manually.
