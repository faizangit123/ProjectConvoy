"""Run from Blender's Scripting workspace or with --background --python.
Creates one editable .blend per GLB in a sibling folder, not inside Godot.
"""
import bpy
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT.parent / 'ProjectConvoy_Blender'
for source in sorted((ROOT / 'assets').rglob('*.glb')):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(source))
    dest = OUT / source.parent.name / (source.stem + '.blend')
    dest.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(dest))
    print('Saved', dest)
