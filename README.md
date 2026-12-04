# Project Convoy

An offline, portrait Godot campaign prototype for a survival convoy game. Start at Headquarters, take expeditions and bring salvage back for upgrades and recruitment.

## Play

1. Install Godot 4.7.2 or use the existing Godot installation in the Cloud environment.
2. In the Godot project manager, import `project.godot` from this checkout. Open the project and press **F5**.
3. At Headquarters, choose **Deploy**. Steer with **A/D**, arrow keys, or the on-screen controls. On touchscreens, drag on the road to steer. Combat is automatic. Approach orange caches and survivors to collect supplies and rescue people.
4. Switch between Column and Wedge to reposition the escort. Use your active crew ability when charged. Use **II** to pause, resume or abandon.

The game writes progression to `user://convoy_campaign_v2.json`. It uses the v0.2 format and location. Abandoning an expedition awards no salvage.

## Validate

On Linux or Codex Cloud, run `tools/validate_cloud.sh` from the checkout. It imports the project, starts it, then runs a campaign check with isolated user data.

On Windows, press **F5** for a manual check or run the existing PowerShell import and short startup validation with your Godot console binary:

```powershell
powershell -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\validate_on_windows.ps1 -GodotExe 'D:\actual\Godot_console.exe'
```

Read [TEST_REPORT.md](TEST_REPORT.md) for completed checks and remaining device work.

## Work with assets

Open GLBs from `assets/` in Blender through **File → Import → glTF 2.0**. To batch-convert with Blender 4.3.2, run this command from the repository:

```bash
blender --background --factory-startup --python-exit-code 1 --python tools/import_in_blender.py
```

The script writes a sibling `ProjectConvoy_Blender` directory and can replace previous exports. Preserve any edited source files before rerunning it. `tools/generate_models.py` regenerates the original GLBs and uses NumPy and trimesh. Mason's convex hull generation also requires SciPy. It also replaces Mason. Run `tools/refine_mason.py` afterward to recreate the refined blockout.

See the [game design](GAME_DESIGN.md), [art bible](ART_BIBLE.md), [asset tracker](ASSET_TRACKER.md) and [roadmap](ROADMAP.md).

Open `art_source/mason.blend` in Blender to edit the poseable commander. In Object Mode, select MasonRig and scrub frames 1–33 to see the Rally signal. To rebuild the rig and its GLB from the static Mason blockout, run `blender --background --factory-startup --python-exit-code 1 --python tools/rig_mason.py` from the repository. This rebuild replaces both rig asset files.
