#!/usr/bin/env python3
"""Build the original, fully local NEON mascot GLB with Blender.

The approved character reference is the source of truth; do not simplify the shield silhouette or ornament layout.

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


def add_shield_body(name, center_z, mat, bone):
    """Smooth, tapered shield shell matching the approved front silhouette."""
    profiles = [
        (0.18, 0.055, 0.075),
        (0.25, 0.13, 0.13),
        (0.38, 0.25, 0.22),
        (0.62, 0.43, 0.31),
        (0.92, 0.56, 0.37),
        (1.20, 0.62, 0.38),
        (1.43, 0.60, 0.34),
        (1.57, 0.52, 0.29),
        (1.64, 0.38, 0.23),
    ]
    segments = 96
    vertices = []
    for z, half_width, half_depth in profiles:
        for i in range(segments):
            angle = 2.0 * math.pi * i / segments
            vertices.append((half_width * math.cos(angle),
                             half_depth * math.sin(angle),
                             z))
    faces = []
    for ring in range(len(profiles)-1):
        for i in range(segments):
            a = ring*segments+i
            b = ring*segments+(i+1)%segments
            c = (ring+1)*segments+(i+1)%segments
            d = (ring+1)*segments+i
            faces.append((a,b,c,d))
    faces.append(tuple(range(segments-1,-1,-1)))
    top = (len(profiles)-1)*segments
    faces.append(tuple(top+i for i in range(segments)))
    mesh=bpy.data.meshes.new(name+"Mesh")
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(mat)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    for poly in mesh.polygons:
        poly.use_smooth=True
    sub=obj.modifiers.new("Ceramic silhouette refinement","SUBSURF")
    sub.levels=2
    sub.render_levels=2
    bind(obj,bone)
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
    pearl = material("NEON White Ceramic Shell", (0.94, 0.97, 1.0), 0.10, 0.16, coat=0.82)
    pearl_edge = material("NEON Ice Pearl Edge", (0.64, 0.84, 0.88), 0.28, 0.20, coat=0.6)
    obsidian = material("NEON Deep Black Face Glass", (0.002, 0.006, 0.014), 0.32, 0.055, coat=1.0)
    cyan = material("NEON Electric Cyan Eyes", (0.01, 0.54, 1.0), 0.08, 0.10, (0.005, 0.48, 1.0), 4.5)
    turquoise = material("NEON Turquoise Kazakh Ornament", (0.015, 0.62, 0.57), 0.28, 0.22, (0.005, 0.15, 0.13), 0.35)
    gold = material("NEON Champagne Gold Inlay", (0.88, 0.66, 0.25), 0.72, 0.19, (0.25, 0.13, 0.025), 0.25)
    dark = material("NEON Hidden Graphite Joints", (0.018, 0.035, 0.055), 0.68, 0.22)
    glow = material("NEON Levitation Cyan Core", (0.01, 0.48, 0.92), 0.15, 0.14, (0.01, 0.38, 1.0), 3.6)

    make_rig()

    # The approved silhouette: large smooth pearl head, compact shield-shaped body,
    # and two slim hanging side arms. The torso is a softly rounded ellipsoid with
    # a broad shoulder line and a gently tapered lower half.
    add_shield_body("NEON Sculpted Shield Torso", 0.94, pearl, "Torso")
    add_uv("NEON Floating Neck Connector", (0, 0.015, 1.56), (0.19, 0.19, 0.16), dark, "Torso")
    add_uv("NEON Neck Pearl Collar", (0, -0.005, 1.57), (0.28, 0.22, 0.085), pearl_edge, "Torso")

    # Rounded EVE-like head and deep black oval visor.
    add_uv("NEON Rounded Pearl Head", (0, 0, 2.12), (0.84, 0.57, 0.65), pearl, "Head", 128, 96)
    add_uv("NEON Black Oval Face Visor", (0, -0.505, 2.12), (0.70, 0.105, 0.435), obsidian, "Head", 128, 96)

    # Two bright, horizontally oval cyan eyes, each with a subtle inner highlight.
    for side, suffix in ((-1, "L"), (1, "R")):
        x = side * 0.285
        add_uv("NEON Cyan Eye " + suffix, (x, -0.610, 2.14), (0.155, 0.043, 0.112), cyan, "Head", 64, 48)
        add_uv("NEON Eye Inner Glow " + suffix, (x, -0.647, 2.14), (0.102, 0.014, 0.070), cyan, "Head", 48, 32)

    # Distinct turquoise-and-gold ornament on the crown and temples.
    add_curve("NEON Crown Central Ornament", [
        (-0.34, -0.36, 2.58), (-0.22, -0.43, 2.68), (-0.10, -0.45, 2.72),
        (0, -0.46, 2.65), (0.10, -0.45, 2.72), (0.22, -0.43, 2.68),
        (0.34, -0.36, 2.58)], 0.030, turquoise, "Head")
    add_curve("NEON Crown Gold Inlay", [
        (-0.24, -0.445, 2.67), (-0.10, -0.46, 2.70), (0, -0.47, 2.63),
        (0.10, -0.46, 2.70), (0.24, -0.445, 2.67)], 0.010, gold, "Head")
    for side, suffix in ((-1, "L"), (1, "R")):
        add_curve("NEON Temple Ornament " + suffix, [
            (side * 0.69, -0.27, 2.37), (side * 0.76, -0.31, 2.28),
            (side * 0.72, -0.34, 2.18), (side * 0.78, -0.30, 2.08),
            (side * 0.72, -0.32, 1.99)], 0.026, turquoise, "Head")
        add_curve("NEON Temple Gold Detail " + suffix, [
            (side * 0.70, -0.30, 2.34), (side * 0.74, -0.34, 2.27),
            (side * 0.70, -0.36, 2.19)], 0.009, gold, "Head")

    # Slim articulated side arms with separate white shells and ornamental inlays.
    for side, suffix in ((-1, "L"), (1, "R")):
        add_uv("NEON Shoulder Pivot " + suffix, (side * 0.60, 0, 1.39), (0.17, 0.18, 0.19), pearl_edge, "Shoulder." + suffix)
        arm = add_uv("NEON Slim Pearl Arm " + suffix, (side * 0.83, -0.015, 0.91), (0.145, 0.19, 0.58), pearl, "Arm." + suffix, 80, 64)
        arm.rotation_euler[1] = side * -0.07
        add_uv("NEON Gold Wrist Inlay " + suffix, (side * 0.96, -0.025, 0.43), (0.145, 0.20, 0.035), gold, "Hand." + suffix)
        add_uv("NEON Pearl Hand " + suffix, (side * 0.97, -0.02, 0.29), (0.13, 0.16, 0.15), pearl, "Hand." + suffix)
        add_curve("NEON Arm Kazakh Scroll " + suffix, [
            (side * 0.82, -0.198, 1.28), (side * 0.75, -0.202, 1.18),
            (side * 0.86, -0.202, 1.12), (side * 0.91, -0.202, 1.19),
            (side * 0.85, -0.203, 1.25)], 0.020, turquoise, "Arm." + suffix)
        add_curve("NEON Arm Gold Accent " + suffix, [
            (side * 0.78, -0.20, 1.05), (side * 0.88, -0.205, 0.99),
            (side * 0.91, -0.20, 0.91)], 0.009, gold, "Arm." + suffix)

    # Large symmetrical turquoise ornamental medallion on the chest.
    add_curve("NEON Chest Medallion Outer", [
        (-0.36, -0.367, 1.22), (-0.30, -0.392, 1.39), (-0.12, -0.410, 1.48),
        (0, -0.414, 1.52), (0.12, -0.410, 1.48), (0.30, -0.392, 1.39),
        (0.36, -0.367, 1.22), (0.27, -0.385, 1.02), (0, -0.405, 0.83),
        (-0.27, -0.385, 1.02)], 0.034, turquoise, "Torso", True)
    add_curve("NEON Chest Medallion Gold Border", [
        (-0.31, -0.395, 1.22), (-0.25, -0.412, 1.36), (-0.10, -0.425, 1.43),
        (0, -0.428, 1.46), (0.10, -0.425, 1.43), (0.25, -0.412, 1.36),
        (0.31, -0.395, 1.22), (0.23, -0.408, 1.04), (0, -0.425, 0.88),
        (-0.23, -0.408, 1.04)], 0.010, gold, "Torso", True)

    # Kazakh ram-horn inspired scrolls, mirrored around the chest medallion.
    for side, suffix in ((-1, "L"), (1, "R")):
        add_curve("NEON Chest Ram Horn " + suffix, [
            (side * 0.06, -0.438, 1.31), (side * 0.18, -0.438, 1.42),
            (side * 0.29, -0.420, 1.37), (side * 0.30, -0.420, 1.27),
            (side * 0.22, -0.438, 1.23), (side * 0.18, -0.438, 1.30),
            (side * 0.23, -0.438, 1.34)], 0.026, turquoise, "Torso")
        add_curve("NEON Chest Lower Curl " + suffix, [
            (side * 0.06, -0.435, 1.08), (side * 0.17, -0.435, 1.17),
            (side * 0.25, -0.420, 1.11), (side * 0.21, -0.432, 1.03),
            (side * 0.13, -0.438, 1.04)], 0.022, turquoise, "Torso")

    # Central gold/turquoise tulip-like vertical ornament.
    add_curve("NEON Chest Central Ornament", [
        (0, -0.446, 1.48), (-0.07, -0.445, 1.38), (0, -0.45, 1.29),
        (0.07, -0.445, 1.38), (0, -0.446, 1.48),
        (0, -0.45, 1.19), (-0.09, -0.44, 1.12), (0, -0.45, 1.04),
        (0.09, -0.44, 1.12), (0, -0.45, 1.19)], 0.025, turquoise, "Torso")
    add_curve("NEON Chest Gold Centerline", [
        (0, -0.462, 1.43), (0, -0.463, 1.30), (0, -0.462, 1.16),
        (0, -0.46, 1.06)], 0.010, gold, "Torso")

    # Small ornamental flourishes near the upper chest and lower shield edge.
    for side, suffix in ((-1, "L"), (1, "R")):
        add_curve("NEON Upper Chest Flourish " + suffix, [
            (side * 0.39, -0.355, 1.47), (side * 0.48, -0.33, 1.54),
            (side * 0.50, -0.32, 1.46), (side * 0.43, -0.36, 1.40)], 0.018, turquoise, "Torso")
        add_curve("NEON Lower Shield Scroll " + suffix, [
            (side * 0.23, -0.39, 0.65), (side * 0.31, -0.36, 0.57),
            (side * 0.26, -0.37, 0.49), (side * 0.18, -0.39, 0.55)], 0.018, turquoise, "Torso")

    # Back ornament: a large symmetrical turquoise motif, not a blank white shell.
    add_curve("NEON Back Central Ornament", [
        (-0.30, 0.392, 1.35), (-0.16, 0.410, 1.48), (0, 0.414, 1.56),
        (0.16, 0.410, 1.48), (0.30, 0.392, 1.35), (0.16, 0.410, 1.22),
        (0, 0.414, 1.12), (-0.16, 0.410, 1.22)], 0.032, turquoise, "Torso", True)
    add_curve("NEON Back Gold Center", [
        (0, 0.428, 1.50), (0, 0.43, 1.34), (0, 0.428, 1.17)], 0.012, gold, "Torso")

    # Small cyan levitation core under the torso.
    add_uv("NEON Levitation Core", (0, 0.01, 0.12), (0.22, 0.18, 0.055), glow, "Root")

    # Keep the canonical NEON name on the chest in restrained metallic lettering.
    bpy.ops.object.text_add(location=(0, -0.414, 0.72), rotation=(math.radians(90), 0, 0))
    label = bpy.context.object
    label.name = "NEON KZ Chest Mark"
    label.data.body = "NEON"
    label.data.align_x = "CENTER"
    label.data.size = 0.095
    label.data.extrude = 0.001
    label.data.materials.append(gold)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = label
    label.select_set(True)
    bpy.ops.object.convert(target="MESH")
    label = bpy.context.object
    bind(label, "Torso")

    make_animations()
    return pearl, pearl_edge, obsidian, cyan, turquoise, gold, dark, glow

def render_preview(output_path):
    """Render canonical orthographic FRONT / SIDE / BACK / THREE-QUARTER QA sheet."""
    import array
    import tempfile

    bpy.ops.object.select_all(action="DESELECT")
    floor_mat = material("Preview Dark Navy Floor", (0.012, 0.025, 0.055), 0.45, 0.25)
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, -0.04))
    floor = bpy.context.object
    floor.name = "QA Preview Floor"
    floor.data.materials.append(floor_mat)

    target = Vector((0, 0, 1.35))
    bpy.ops.object.camera_add(location=(0, -7, 2.2))
    camera = bpy.context.object
    camera.name = "QA Four View Camera"
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = 3.75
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
    scene.render.resolution_x = 720
    scene.render.resolution_y = 720
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.world.color = (0.012, 0.02, 0.045)
    scene.view_settings.view_transform = "Standard"

    # Camera locations look at the same target. Orthographic scale keeps all
    # four reference views at the same character size for direct comparison.
    views = [
        ("FRONT", (0, -7.0, 2.15)),
        ("SIDE", (7.0, 0, 2.15)),
        ("BACK", (0, 7.0, 2.15)),
        ("THREE_QUARTER", (4.0, -7.0, 2.65)),
    ]
    rendered = []
    base = os.path.splitext(output_path)[0]
    for label, location in views:
        camera.location = location
        camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = base + "_" + label.lower() + ".png"
        bpy.ops.render.render(write_still=True)
        rendered.append(bpy.data.images.load(scene.render.filepath, check_existing=False))

    # Assemble a single 2x2 review sheet without external Python packages.
    tile = 720
    sheet = bpy.data.images.new("NEON Canonical Four View Review", width=tile * 2, height=tile * 2, alpha=True)
    pixels = array.array("f", [0.0]) * (tile * tile * 4 * 4)
    for index, image in enumerate(rendered):
        source = array.array("f", [0.0]) * (tile * tile * 4)
        image.pixels.foreach_get(source)
        x_offset = (index % 2) * tile
        y_offset = (index // 2) * tile
        for row in range(tile):
            src_start = row * tile * 4
            dst_start = ((y_offset + row) * tile * 2 + x_offset) * 4
            pixels[dst_start:dst_start + tile * 4] = source[src_start:src_start + tile * 4]
    sheet.pixels.foreach_set(pixels)
    sheet.filepath_raw = output_path
    sheet.file_format = "PNG"
    sheet.save()
    for image in rendered:
        bpy.data.images.remove(image)
    bpy.data.images.remove(sheet)
    print("NEON_FOUR_VIEW_PREVIEW_OK", output_path)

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
