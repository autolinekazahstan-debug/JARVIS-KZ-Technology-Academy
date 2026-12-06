#!/usr/bin/env python3
"""Build the original, fully local NEON mascot GLB with Blender.

No network access, paid services, API keys, external textures, or generated assets.
Run: blender --background --python build_neon_character.py -- --output <path> --preview <path>
"""
import argparse
import math
import os
import sys
import bpy
from mathutils import Vector

def arguments():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", required=True)
    parser.add_argument("--preview", required=True)
    return parser.parse_args(argv)

def material(name, color, metallic=0.0, roughness=0.3, emission=None, emission_strength=0.0, coat=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if "Coat Weight" in bsdf.inputs:
        bsdf.inputs["Coat Weight"].default_value = coat
    if emission is not None:
        socket = bsdf.inputs.get("Emission Color") or bsdf.inputs.get("Emission")
        if socket:
            socket.default_value = (*emission, 1.0)
        strength = bsdf.inputs.get("Emission Strength")
        if strength:
            strength.default_value = emission_strength
    return mat

def smooth(obj):
    if obj.type == "MESH":
        for poly in obj.data.polygons:
            poly.use_smooth = True
    return obj

def add_uv(name, location, scale, mat, bone, segments=64, rings=48):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    obj.data.materials.append(mat)
    smooth(obj)
    bind(obj, bone)
    return obj

def add_curve(name, points, bevel, mat, bone, cyclic=False):
    curve = bpy.data.curves.new(name + "Curve", "CURVE")
    curve.dimensions = "3D"
    curve.resolution_u = 16
    curve.bevel_depth = bevel
    curve.bevel_resolution = 5
    spline = curve.splines.new("BEZIER")
    spline.bezier_points.add(len(points) - 1)
    for point, co in zip(spline.bezier_points, points):
        point.co = co
        point.handle_left_type = "AUTO"
        point.handle_right_type = "AUTO"
    spline.use_cyclic_u = cyclic
    obj = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.convert(target="MESH")
    obj = bpy.context.object
    smooth(obj)
    bind(obj, bone)
    return obj

def add_tapered_pod(name, location, radius, depth, mat, bone):
    bpy.ops.mesh.primitive_cone_add(vertices=96, radius1=radius * 0.68, radius2=radius, depth=depth, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.data.materials.append(mat)
    bevel = obj.modifiers.new("Soft precision edge radii", "BEVEL")
    bevel.width = 0.09
    bevel.segments = 6
    obj.modifiers.new("Weighted corner normals", "WEIGHTED_NORMAL")
    smooth(obj)
    bind(obj, bone)
    return obj

def bind(obj, bone_name):
    if obj.type != "MESH":
        return
    group = obj.vertex_groups.new(name=bone_name)
    if obj.data.vertices:
        group.add(list(range(len(obj.data.vertices))), 1.0, "REPLACE")
    mod = obj.modifiers.new("NEON articulated rig", "ARMATURE")
    mod.object = rig
    obj.parent = rig
    obj.matrix_parent_inverse = rig.matrix_world.inverted()
    model_objects.append(obj)

def make_rig():
    global rig
    data = bpy.data.armatures.new("NEON_Skeleton")
    rig = bpy.data.objects.new("NEON_Rig", data)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bones = [
        ("Root", (0, 0, 0.05), (0, 0, 0.42), None),
        ("Torso", (0, 0, 0.42), (0, 0, 1.45), "Root"),
        ("Head", (0, 0, 1.42), (0, 0, 2.45), "Torso"),
        ("Shoulder.L", (0.48, 0, 1.32), (0.82, 0, 1.10), "Torso"),
        ("Arm.L", (0.82, 0, 1.10), (1.04, 0, 0.46), "Shoulder.L"),
        ("Hand.L", (1.04, 0, 0.46), (1.08, 0, 0.22), "Arm.L"),
        ("Shoulder.R", (-0.48, 0, 1.32), (-0.82, 0, 1.10), "Torso"),
        ("Arm.R", (-0.82, 0, 1.10), (-1.04, 0, 0.46), "Shoulder.R"),
        ("Hand.R", (-1.04, 0, 0.46), (-1.08, 0, 0.22), "Arm.R"),
    ]
    edit = {}
    for name, head, tail, parent_name in bones:
        bone = data.edit_bones.new(name)
        bone.head = head
        bone.tail = tail
        edit[name] = bone
    for name, head, tail, parent_name in bones:
        if parent_name:
            edit[name].parent = edit[parent_name]
            edit[name].use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    rig.show_in_front = True
    rig.data.display_type = "OCTAHEDRAL"
    rig.animation_data_create()
    return rig

def key_pose(action_name, frames):
    # Reset every pose channel so one NLA action cannot inherit another action's pose.
    for pose_bone in rig.pose.bones:
        pose_bone.rotation_mode = "XYZ"
        pose_bone.rotation_euler = (0.0, 0.0, 0.0)
    bpy.context.scene.frame_set(1)
    action = bpy.data.actions.new(action_name)
    rig.animation_data.action = action
    for frame, values in frames:
        bpy.context.scene.frame_set(frame)
        for bone_name, rotation in values.items():
            pose_bone = rig.pose.bones[bone_name]
            pose_bone.rotation_mode = "XYZ"
            pose_bone.rotation_euler = rotation
            pose_bone.keyframe_insert(data_path="rotation_euler", frame=frame, group=bone_name)
    action.use_fake_user = True
    track = rig.animation_data.nla_tracks.new()
    track.name = action_name
    strip = track.strips.new(action_name, 1, action)
    strip.blend_type = "REPLACE"
    strip.extrapolation = "NOTHING"
    rig.animation_data.action = None
    return action

def make_animations():
    zero = (0.0, 0.0, 0.0)
    key_pose("Idle", [
        (1, {"Head": zero, "Torso": zero, "Arm.L": (0.0, 0.0, -0.035), "Arm.R": (0.0, 0.0, 0.035)}),
        (30, {"Head": (0.015, 0.0, 0.0), "Torso": (0.0, 0.0, 0.012), "Arm.L": (0.0, 0.0, -0.02), "Arm.R": (0.0, 0.0, 0.02)}),
        (60, {"Head": zero, "Torso": zero, "Arm.L": (0.0, 0.0, -0.035), "Arm.R": (0.0, 0.0, 0.035)}),
    ])
    key_pose("Greeting", [
        (1, {"Head": zero, "Arm.R": (0.0, 0.0, 0.035), "Hand.R": zero}),
        (12, {"Head": (-0.06, 0.0, 0.0), "Arm.R": (0.0, 0.0, -0.55), "Hand.R": (0.0, 0.0, 0.18)}),
        (22, {"Arm.R": (0.0, 0.0, -0.25), "Hand.R": (0.0, 0.0, -0.22)}),
        (32, {"Arm.R": (0.0, 0.0, -0.58), "Hand.R": (0.0, 0.0, 0.20)}),
        (44, {"Head": zero, "Arm.R": (0.0, 0.0, 0.035), "Hand.R": zero}),
    ])
    key_pose("Listening", [
        (1, {"Head": zero, "Arm.L": (0.0, 0.0, -0.035), "Arm.R": (0.0, 0.0, 0.035)}),
        (24, {"Head": (0.0, 0.12, 0.04), "Arm.L": (0.0, 0.0, -0.08), "Arm.R": (0.0, 0.0, 0.08)}),
        (48, {"Head": zero, "Arm.L": (0.0, 0.0, -0.035), "Arm.R": (0.0, 0.0, 0.035)}),
    ])
    key_pose("Thinking", [
        (1, {"Head": zero, "Arm.L": zero}),
        (18, {"Head": (0.10, 0.0, 0.08), "Arm.L": (0.0, 0.0, -0.28)}),
        (36, {"Head": (0.08, 0.0, 0.04), "Arm.L": (0.0, 0.0, -0.20)}),
        (54, {"Head": zero, "Arm.L": zero}),
    ])
    key_pose("Success", [
        (1, {"Head": zero, "Arm.L": zero, "Arm.R": zero}),
        (12, {"Head": (-0.04, 0.0, 0.0), "Arm.L": (0.0, 0.0, 0.42), "Arm.R": (0.0, 0.0, -0.42)}),
        (24, {"Head": zero, "Arm.L": (0.0, 0.0, 0.24), "Arm.R": (0.0, 0.0, -0.24)}),
        (36, {"Head": zero, "Arm.L": zero, "Arm.R": zero}),
    ])

def build_character():
    global rig, model_objects
    model_objects = []
    pearl = material("NEON Pearl Ceramic", (0.90, 0.94, 0.99), 0.18, 0.19, coat=0.68)
    pearl_edge = material("NEON Titanium Pearl", (0.63, 0.73, 0.84), 0.58, 0.24, coat=0.42)
    obsidian = material("NEON Obsidian Face Glass", (0.006, 0.012, 0.026), 0.52, 0.075, coat=1.0)
    cyan = material("NEON Cyan Luminous Eyes", (0.025, 0.58, 0.98), 0.12, 0.13, (0.015, 0.55, 1.0), 3.2)
    gold = material("NEON Brushed Kazakh Gold", (0.78, 0.48, 0.16), 0.78, 0.21, (0.36, 0.12, 0.015), 0.45)
    dark = material("NEON Graphite Joints", (0.025, 0.045, 0.075), 0.72, 0.24)
    glow = material("NEON Levitation Cyan", (0.015, 0.48, 0.92), 0.18, 0.16, (0.01, 0.40, 1.0), 3.8)

    make_rig()
    # Main tapered pearl pod: dense smooth shell, with a broad shoulder and a refined lower taper.
    add_uv("NEON Pearl Torso", (0, 0, 0.92), (0.57, 0.43, 0.78), pearl, "Torso")
    add_uv("NEON Floating Neck Joint", (0, 0, 1.53), (0.22, 0.22, 0.18), dark, "Torso")
    # Rounded head and glossy face visor.
    add_uv("NEON Rounded Pearl Head", (0, 0, 2.05), (0.82, 0.57, 0.63), pearl, "Head", 96, 64)
    add_uv("NEON Obsidian Face Visor", (0, -0.505, 2.06), (0.69, 0.105, 0.43), obsidian, "Head", 96, 64)
    # Cyan crescent eyes are true curved mesh tubes, not flat decals.
    for side in (-1, 1):
        x = side * 0.285
        pts = []
        for i in range(13):
            t = i / 12.0
            pts.append((x + (t - 0.5) * 0.34, -0.615, 2.00 + math.sin(t * math.pi) * 0.19))
        add_curve("NEON Cyan Crescent Eye %s" % side, pts, 0.035, cyan, "Head")
    # Pearl shoulder shells and long expressive greeting petals.
    for side, suffix in ((1, "R"), (-1, "L")):
        add_uv("NEON Shoulder Joint " + suffix, (side * 0.56, 0, 1.34), (0.19, 0.20, 0.19), pearl_edge, "Shoulder." + suffix)
        arm = add_uv("NEON Greeting Petal " + suffix, (side * 0.82, -0.005, 0.92), (0.19, 0.24, 0.59), pearl, "Arm." + suffix)
        arm.rotation_euler[1] = side * -0.10
        add_uv("NEON Gold Wrist Ring " + suffix, (side * 0.98, -0.01, 0.43), (0.18, 0.22, 0.075), gold, "Hand." + suffix)
        add_uv("NEON Pearl Hand " + suffix, (side * 1.00, -0.02, 0.28), (0.15, 0.19, 0.18), pearl, "Hand." + suffix)
    # Fine gold shoulder and torso trim.
    add_curve("NEON Gold Collar", [(-0.39, -0.405, 1.48), (-0.22, -0.455, 1.55), (0, -0.47, 1.57), (0.22, -0.455, 1.55), (0.39, -0.405, 1.48)], 0.018, gold, "Torso")
    # Vertical Kazakh-inspired ornament on the front shell, with small horn curls.
    add_curve("NEON Kazakh Ornament Spine", [(-0.22, -0.405, 1.32), (-0.18, -0.445, 1.10), (-0.25, -0.40, 0.90), (-0.18, -0.39, 0.70), (-0.21, -0.32, 0.48)], 0.014, gold, "Torso")
    for z in (1.22, 0.96, 0.70):
        add_curve("NEON Ornament Horn L %.2f" % z, [(-0.20, -0.43, z), (-0.31, -0.43, z + 0.07), (-0.34, -0.40, z + 0.01), (-0.30, -0.40, z - 0.05)], 0.012, gold, "Torso")
        add_curve("NEON Ornament Horn R %.2f" % z, [(0.20, -0.43, z), (0.31, -0.43, z + 0.07), (0.34, -0.40, z + 0.01), (0.30, -0.40, z - 0.05)], 0.012, gold, "Torso")
    # Gold sun emblem with radial rays.
    add_uv("NEON Gold Sun Emblem", (0, -0.438, 1.18), (0.105, 0.028, 0.105), gold, "Torso")
    for i in range(16):
        a = math.tau * i / 16
        x, z = math.cos(a), math.sin(a)
        add_curve("NEON Sun Ray %02d" % i, [(x * 0.13, -0.43, 1.18 + z * 0.13), (x * 0.17, -0.415, 1.18 + z * 0.17)], 0.009, gold, "Torso")
    # Subtle cyan levitation core under the torso.
    add_uv("NEON Levitation Core", (0, 0.01, 0.12), (0.22, 0.18, 0.055), glow, "Root")
    # Small readable brand mark on the chest, converted to mesh for reliable glTF export.
    bpy.ops.object.text_add(location=(0, -0.455, 0.58), rotation=(math.radians(90), 0, 0))
    label = bpy.context.object
    label.name = "NEON KZ Chest Mark"
    label.data.body = "NEON  KZ"
    label.data.align_x = "CENTER"
    label.data.size = 0.105
    label.data.extrude = 0.0015
    label.data.materials.append(pearl_edge)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = label
    label.select_set(True)
    bpy.ops.object.convert(target="MESH")
    label = bpy.context.object
    bind(label, "Torso")
    # Rigged animation set, each NLA strip exports as a named glTF clip.
    make_animations()
    # Camera, stage and lighting exist only for the QA preview, not in the exported GLB.
    return pearl, pearl_edge, obsidian, cyan, gold, dark, glow

def render_preview(output_path):
    bpy.ops.object.select_all(action="DESELECT")
    # Add studio floor, camera and large soft sources.
    floor_mat = material("Preview Dark Navy Floor", (0.012, 0.025, 0.055), 0.45, 0.25)
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, -0.04))
    floor = bpy.context.object
    floor.name = "QA Preview Floor"
    floor.data.materials.append(floor_mat)
    bpy.ops.object.camera_add(location=(3.8, -7.6, 2.9))
    camera = bpy.context.object
    camera.name = "QA Preview Camera"
    target = Vector((0, 0, 1.35))
    direction = target - camera.location
    camera.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    camera.data.lens = 55
    bpy.context.scene.camera = camera
    for name, location, energy, size, color in [
        ("Key Softbox", (3, -4, 6), 950, 5.0, (0.66, 0.82, 1.0)),
        ("Blue Rim", (-4, 1, 4), 1200, 4.0, (0.08, 0.45, 1.0)),
        ("Warm Gold Fill", (4, 2, 2.5), 750, 3.0, (1.0, 0.60, 0.28)),
    ]:
        bpy.ops.object.light_add(type="AREA", location=location)
        light = bpy.context.object
        light.name = name
        light.data.energy = energy
        light.data.shape = "DISK"
        light.data.size = size
        light.data.color = color
        light.rotation_euler = (target - light.location).to_track_quat("-Z", "Y").to_euler()
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items.keys() else "BLENDER_EEVEE"
    if hasattr(scene, "eevee"):
        scene.eevee.taa_render_samples = 96
    scene.render.resolution_x = 1200
    scene.render.resolution_y = 1200
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = output_path
    scene.world.color = (0.012, 0.02, 0.045)
    scene.view_settings.view_transform = "Standard"
    bpy.ops.render.render(write_still=True)

def export_model(output_path):
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    for obj in model_objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = rig
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=output_path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_animations=True,
        export_nla_strips=True,
        export_skins=True,
        export_morph=True,
        export_yup=True,
        export_materials="EXPORT",
    )

def main():
    args = arguments()
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    bpy.context.scene.render.fps = 30
    build_character()
    export_model(os.path.abspath(args.output))
    render_preview(os.path.abspath(args.preview))
    print("NEON_GLTF_EXPORT_OK", os.path.getsize(args.output))
    print("NEON_PREVIEW_RENDER_OK", os.path.getsize(args.preview))

if __name__ == "__main__":
    main()
