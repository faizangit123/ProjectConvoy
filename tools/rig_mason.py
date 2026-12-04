"""Build the poseable Mason blockout in Blender 4.3 from the static prototype."""
from math import radians
from pathlib import Path

import bpy
from mathutils import Quaternion

ROOT = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(ROOT / "assets/characters/mason.glb"))
parts = [obj for obj in bpy.context.selected_objects if obj.type == "MESH"]
skeleton = bpy.data.armatures.new("MasonSkeleton")
rig = bpy.data.objects.new("MasonRig", skeleton)
bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
rig.show_in_front = True
bpy.ops.object.mode_set(mode="EDIT")


def bone(name, head, tail, parent=None):
    joint = skeleton.edit_bones.new(name)
    joint.head, joint.tail = head, tail
    if parent:
        joint.parent = skeleton.edit_bones[parent]


bone("Hips", (0, 0, .85), (0, 0, .99))
bone("Chest", (0, 0, .99), (0, 0, 1.48), "Hips")
bone("Head", (0, 0, 1.48), (0, 0, 1.84), "Chest")
for sign, side in [(-1, "L"), (1, "R")]:
    shoulder = (sign * .30, 0, 1.38)
    elbow = (sign * .40, .01, 1.17)
    wrist = (sign * .44, .04, .94)
    hip = (sign * .145, 0, .91)
    knee = (sign * .162, .012, .52)
    ankle = (sign * .189, 0, .19)
    bone("Arm." + side, shoulder, elbow, "Chest")
    bone("Forearm." + side, elbow, wrist, "Arm." + side)
    bone("Thigh." + side, hip, knee, "Hips")
    bone("Shin." + side, knee, ankle, "Thigh." + side)
    bone("Foot." + side, ankle, (ankle[0], .18, .06), "Shin." + side)

bpy.ops.object.mode_set(mode="OBJECT")


def attachment(name):
    stem, _, side = name.rpartition("_")
    if side in ("L", "R"):
        for joint, names in (
            ("Arm", ("upperarm", "shoulder")), ("Forearm", ("forearm", "glove", "wrist")),
            ("Thigh", ("thigh", "cargo")), ("Shin", ("shin", "knee_pad")),
            ("Foot", ("boot", "sole")),
        ):
            if stem in names:
                return f"{joint}.{side}"
    if name.startswith(("ear_", "brow_", "eye_", "pupil_", "hair_")) or name in (
        "head", "jaw", "nose", "beard", "mouth", "neck"
    ):
        return "Head"
    return "Hips" if name in ("pelvis", "belt", "buckle") else "Chest"


# Rigid weights preserve the separately modeled pieces at this stage.
bpy.ops.object.select_all(action="DESELECT")
for part in parts:
    transform = part.matrix_world.copy()
    part.parent = None
    part.matrix_world = transform
    group = part.vertex_groups.new(name=attachment(part.name))
    group.add(list(range(len(part.data.vertices))), 1, "REPLACE")
    part.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
bpy.ops.object.join()
body = bpy.context.object
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
body.name = "Mason"
body.parent = rig
body.modifiers.new("Skeleton", "ARMATURE").object = rig

# Signal high with the right arm, hold, then return to the riding pose.
poses = {"Arm.R": ((0, 1, 0), -120), "Forearm.R": ((1, 0, 0), 30),
         "Chest": ((0, 0, 1), 8), "Head": ((0, 0, 1), -12)}
for name, (axis, degrees) in poses.items():
    joint = rig.pose.bones[name]
    rest = joint.bone.matrix_local.to_quaternion()
    for frame, strength in [(1, 0), (9, 1), (21, 1), (33, 0)]:
        joint.rotation_quaternion = rest.inverted() @ Quaternion(axis, radians(degrees * strength)) @ rest
        joint.keyframe_insert(data_path="rotation_quaternion", frame=frame)

rig.animation_data.action.name = "Rally"
scene = bpy.context.scene
scene.render.fps = 24
scene.frame_end = 33
scene.frame_set(1)
rig.select_set(True)
bpy.context.view_layer.objects.active = rig
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "art_source/mason.blend"), compress=True)
bpy.ops.export_scene.gltf(filepath=str(ROOT / "assets/playable/mason.glb"),
                          use_selection=True, export_animation_mode="ACTIONS")
