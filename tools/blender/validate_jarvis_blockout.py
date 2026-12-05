"""Validate the generated Jarvis Blender scene and exported GLB."""
import json
import os
import struct
import sys

import bpy

JOINT_TEST_ACTIONS = {
    "JARVIS_" + joint + "_" + side + "_Bend_Test"
    for joint in ("Shoulder", "Elbow", "Wrist", "Hip", "Knee", "Ankle")
    for side in ("L", "R")
}
EXPECTED_ACTIONS = {"JARVIS_Idle", "JARVIS_Greeting", *JOINT_TEST_ACTIONS, "JARVIS_Face_Neutral", "JARVIS_Face_Smile", "JARVIS_Face_SpeechOpen", "JARVIS_Mouth_Neutral", "JARVIS_Mouth_Smile", "JARVIS_Mouth_SpeechOpen"}
rig = bpy.data.objects.get("JARVIS_RIG")
assert rig is not None and rig.type == "ARMATURE", "JARVIS_RIG armature is missing"
REQUIRED_BONES = {
    bone + "." + side
    for bone in ("upper_arm", "forearm", "hand", "thigh", "shin", "foot")
    for side in ("L", "R")
}
available_bones = {bone.name for bone in rig.data.bones}
assert REQUIRED_BONES.issubset(available_bones), (
    "Required articulated bones missing: " + ", ".join(sorted(REQUIRED_BONES - available_bones))
)
for joint_name in ["Elbow L", "Elbow pivot cap L", "Hip pivot cover L", "Knee L", "Knee pivot core L"]:
    joint = bpy.data.objects.get(joint_name)
    assert joint is not None and joint.parent == rig, f"Articulation geometry missing or detached: {joint_name}"
actions = {action.name: action for action in bpy.data.actions}
assert EXPECTED_ACTIONS.issubset(set(actions)), (
    "Missing actions: " + ", ".join(sorted(EXPECTED_ACTIONS - set(actions)))
)
for action_name in EXPECTED_ACTIONS:
    action = actions[action_name]
    assert len(action.fcurves) > 0, f"{action_name} contains no animation curves"
    assert any(len(curve.keyframe_points) >= 2 for curve in action.fcurves), (
        f"{action_name} contains no usable keyed motion"
    )
meshes = [obj for obj in bpy.data.objects if obj.type == "MESH"]
face_obj = bpy.data.objects.get("Human face")
mouth_obj = bpy.data.objects.get("Mouth")
assert face_obj is not None and face_obj.data.shape_keys is not None, "Human face shape keys are missing"
assert mouth_obj is not None and mouth_obj.data.shape_keys is not None, "Mouth shape keys are missing"
FACE_EXPRESSION_ACTIONS = {"JARVIS_Face_Neutral", "JARVIS_Face_Smile", "JARVIS_Face_SpeechOpen"}
MOUTH_EXPRESSION_ACTIONS = {"JARVIS_Mouth_Neutral", "JARVIS_Mouth_Smile", "JARVIS_Mouth_SpeechOpen"}
face_tracks = {track.name for track in face_obj.data.shape_keys.animation_data.nla_tracks}
mouth_tracks = {track.name for track in mouth_obj.data.shape_keys.animation_data.nla_tracks}
assert FACE_EXPRESSION_ACTIONS.issubset(face_tracks), (
    "Face shape-key actions are not stashed on NLA tracks: "
    + ", ".join(sorted(FACE_EXPRESSION_ACTIONS - face_tracks))
)
assert MOUTH_EXPRESSION_ACTIONS.issubset(mouth_tracks), (
    "Mouth shape-key actions are not stashed on NLA tracks: "
    + ", ".join(sorted(MOUTH_EXPRESSION_ACTIONS - mouth_tracks))
)
assert {"FaceSmile", "FaceJawOpen"}.issubset({key.name for key in face_obj.data.shape_keys.key_blocks}), "Required face morph targets are missing"
assert {"MouthOpen", "MouthSmile"}.issubset({key.name for key in mouth_obj.data.shape_keys.key_blocks}), "Required mouth morph targets are missing"
assert len(meshes) >= 20, f"Expected at least 20 mesh parts, found {len(meshes)}"
EXPECTED_MATERIALS = {
    "Jarvis | graphite composite",
    "Jarvis | brushed titanium",
    "Jarvis | cyan light",
    "Jarvis | warm gold",
    "Jarvis | face",
    "Jarvis | hair",
}
available_materials = {material.name for material in bpy.data.materials}
assert EXPECTED_MATERIALS.issubset(available_materials), (
    "Missing required materials: " + ", ".join(sorted(EXPECTED_MATERIALS - available_materials))
)
unassigned = [obj.name for obj in meshes if len(obj.data.materials) == 0 or all(slot is None for slot in obj.data.materials)]
assert not unassigned, "Mesh parts without assigned materials: " + ", ".join(unassigned)
assigned_materials = {slot.name for obj in meshes for slot in obj.data.materials if slot is not None}
assert EXPECTED_MATERIALS.issubset(assigned_materials), (
    "Required materials are not assigned to any mesh: " + ", ".join(sorted(EXPECTED_MATERIALS - assigned_materials))
)
assert all(any(mod.type == "ARMATURE" and mod.object == rig for mod in obj.modifiers) for obj in meshes), (
    "One or more mesh parts are not connected to JARVIS_RIG"
)
assert all(obj.parent == rig for obj in meshes), (
    "One or more skinned mesh parts are not parented to JARVIS_RIG"
)
assert bpy.context.scene.frame_start == 1 and bpy.context.scene.frame_end >= 48, "Unexpected animation range"

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
glb_path = args[0] if args else os.path.join(os.path.dirname(bpy.data.filepath), "jarvis_blockout.glb")
assert os.path.isfile(glb_path), f"GLB export not found: {glb_path}"
with open(glb_path, "rb") as stream:
    header = stream.read(12)
    assert len(header) == 12, "GLB header is truncated"
    magic, version, total_length = struct.unpack("<4sII", header)
    assert magic == b"glTF" and version == 2, "Invalid GLB header/version"
    assert total_length == os.path.getsize(glb_path), "GLB length header does not match file size"
    chunk_header = stream.read(8)
    assert len(chunk_header) == 8, "GLB JSON chunk header is missing"
    chunk_length, chunk_type = struct.unpack("<II", chunk_header)
    assert chunk_type == 0x4E4F534A, "First GLB chunk is not JSON"
    gltf = json.loads(stream.read(chunk_length).decode("utf-8").rstrip(" \t\r\n\0"))
animations = {item.get("name", "") for item in gltf.get("animations", [])}
gltf_morph_targets = {
    name
    for mesh in gltf.get("meshes", [])
    for name in mesh.get("extras", {}).get("targetNames", [])
}
primitive_target_count = sum(
    len(primitive.get("targets", []))
    for mesh in gltf.get("meshes", [])
    for primitive in mesh.get("primitives", [])
)
assert primitive_target_count >= 4, f"Expected at least four exported facial morph targets, found {primitive_target_count}"
assert {"FaceSmile", "FaceJawOpen", "MouthOpen", "MouthSmile"}.issubset(gltf_morph_targets), (
    "Required facial morph target names missing from GLB: "
    + ", ".join(sorted({"FaceSmile", "FaceJawOpen", "MouthOpen", "MouthSmile"} - gltf_morph_targets))
)
assert len(gltf.get("meshes", [])) >= 1, "GLB contains no meshes"
assert len(gltf.get("skins", [])) >= 1, "GLB contains no skin/armature"
assert len(gltf.get("materials", [])) >= len(EXPECTED_MATERIALS), (
    f"GLB has only {len(gltf.get('materials', []))} materials; expected at least {len(EXPECTED_MATERIALS)}"
)
assert EXPECTED_ACTIONS.issubset(animations), (
    "Required animations missing from GLB: "
    + ", ".join(sorted(EXPECTED_ACTIONS - animations))
)
for animation in gltf.get("animations", []):
    if animation.get("name") in EXPECTED_ACTIONS:
        assert animation.get("channels"), f"{animation.get('name')} has no animation channels"
        assert animation.get("samplers"), f"{animation.get('name')} has no animation samplers"
EXPRESSION_ACTIONS = {
    "JARVIS_Face_Neutral",
    "JARVIS_Face_Smile",
    "JARVIS_Face_SpeechOpen",
    "JARVIS_Mouth_Neutral",
    "JARVIS_Mouth_Smile",
    "JARVIS_Mouth_SpeechOpen",
}
for expression_name in EXPRESSION_ACTIONS:
    expression = next(item for item in gltf.get("animations", []) if item.get("name") == expression_name)
    assert any(
        channel.get("target", {}).get("path") == "weights"
        for channel in expression.get("channels", [])
    ), f"{expression_name} has no exported morph-weight animation channels"
print("JARVIS_BLOCKOUT_VALIDATION_PASSED")
print(f"Blender meshes: {len(meshes)}")
print(f"Actions in .blend: {sorted(EXPECTED_ACTIONS)}")
print(f"GLB meshes: {len(gltf.get('meshes', []))}; skins: {len(gltf.get('skins', []))}")
print(f"Blender materials assigned: {sorted(assigned_materials)}")
print(f"GLB materials: {len(gltf.get('materials', []))}")
print(f"GLB animations: {sorted(animations)}")
print(f"Articulation bones: {sorted(REQUIRED_BONES)}")
print("Articulation test clips: JARVIS_Arm_Bend_Test, JARVIS_Knee_Bend_Test")
print(f"GLB facial morph targets: {sorted(gltf_morph_targets)}")
print(f"GLB size: {os.path.getsize(glb_path)} bytes")
