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
    # NEON refinement pass 2: soften the lower keel and preserve the broad chest.
    # Denser profile with a rounded lower keel. The previous sparse profile
    # produced an overly sharp droplet silhouette after subdivision.
    profiles = [
        # Broader lower shell and a rounded keel: avoid the narrow pointed
        # droplet that made the first render read as a generic toy mascot.
        (0.06, 0.185, 0.145),
        (0.12, 0.265, 0.190),
        (0.22, 0.355, 0.235),
        (0.34, 0.455, 0.285),
        (0.50, 0.555, 0.335),
        (0.70, 0.625, 0.375),
        (0.92, 0.665, 0.400),
        (1.15, 0.675, 0.405),
        (1.34, 0.660, 0.395),
        (1.49, 0.600, 0.360),
        (1.59, 0.480, 0.300),
        (1.66, 0.320, 0.225),
        (1.70, 0.155, 0.125),
        (1.715, 0.045, 0.045),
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

def add_floating_petal(name, side, center, mat, bone):
    """Vertical, softly tapered ceramic side fin, hanging beside the torso."""
    longitudinal_steps = 48
    segments = 64
    vertices = []
    for ring in range(longitudinal_steps):
        s = ring / (longitudinal_steps - 1)
        envelope = max(0.012, math.sin(math.pi * s) ** 0.84)
        radius_x = 0.118 * envelope * (1.10 - 0.18 * s)
        radius_y = 0.078 * envelope
        # The fin hangs vertically; its lower tip angles gently outward from the body.
        z = center[2] + (0.5 - s) * 0.88
        center_x = center[0] + side * 0.045 * (s - 0.5)
        for i in range(segments):
            angle = 2.0 * math.pi * i / segments
            x = center_x + math.cos(angle) * radius_x
            y = center[1] + math.sin(angle) * radius_y
            vertices.append((x, y, z))
    faces = []
    for ring in range(longitudinal_steps - 1):
        for i in range(segments):
            a = ring * segments + i
            b = ring * segments + (i + 1) % segments
            c = (ring + 1) * segments + (i + 1) % segments
            d = (ring + 1) * segments + i
            faces.append((a, b, c, d))
    faces.append(tuple(range(segments - 1, -1, -1)))
    top = (longitudinal_steps - 1) * segments
    faces.append(tuple(top + i for i in range(segments)))
    mesh = bpy.data.meshes.new(name + "Mesh")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(mat)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    for poly in mesh.polygons:
        poly.use_smooth = True
    subdiv = obj.modifiers.new("Silky ceramic vertical fin curvature", "SUBSURF")
    subdiv.levels = 2
    subdiv.render_levels = 2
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
        # Vertical detached side fins: no humanoid shoulders, elbows, wrists or hands.
        ("Petal.L", (-0.80, -0.005, 1.40), (-0.86, -0.005, 0.58), "Root"),
        ("Petal.R", (0.80, -0.005, 1.40), (0.86, -0.005, 0.58), "Root"),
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
        (1, {"Head": zero, "Torso": zero, "Petal.L": (0.0, -0.035, -0.035), "Petal.R": (0.0, 0.035, 0.035)}),
        (30, {"Head": (0.015, 0.0, 0.0), "Torso": (0.0, 0.0, 0.012), "Petal.L": (0.0, -0.02, -0.02), "Petal.R": (0.0, 0.02, 0.02)}),
        (60, {"Head": zero, "Torso": zero, "Petal.L": (0.0, -0.035, -0.035), "Petal.R": (0.0, 0.035, 0.035)}),
    ])
    key_pose("Greeting", [
        (1, {"Head": zero, "Petal.L": zero, "Petal.R": zero}),
        (12, {"Head": (-0.06, 0.0, 0.0), "Petal.R": (0.0, 0.0, -0.20)}),
        (22, {"Petal.R": (0.0, 0.0, 0.20)}),
        (32, {"Petal.R": (0.0, 0.0, -0.20)}),
        (44, {"Head": zero, "Petal.L": zero, "Petal.R": zero}),
    ])
    key_pose("Listening", [
        (1, {"Head": zero, "Petal.L": zero, "Petal.R": zero}),
        (24, {"Head": (0.0, 0.12, 0.04), "Petal.L": (0.0, -0.06, -0.04), "Petal.R": (0.0, 0.06, 0.04)}),
        (48, {"Head": zero, "Petal.L": zero, "Petal.R": zero}),
    ])
    key_pose("Thinking", [
        (1, {"Head": zero, "Petal.L": zero}),
        (18, {"Head": (0.10, 0.0, 0.08), "Petal.L": (0.0, -0.16, -0.12)}),
        (36, {"Head": (0.08, 0.0, 0.04), "Petal.L": (0.0, -0.10, -0.08)}),
        (54, {"Head": zero, "Petal.L": zero}),
    ])
    key_pose("Success", [
        (1, {"Head": zero, "Petal.L": zero, "Petal.R": zero}),
        (12, {"Head": (-0.04, 0.0, 0.0), "Petal.L": (0.0, -0.30, -0.22), "Petal.R": (0.0, 0.30, 0.22)}),
        (24, {"Head": zero, "Petal.L": (0.0, -0.18, -0.12), "Petal.R": (0.0, 0.18, 0.12)}),
        (36, {"Head": zero, "Petal.L": zero, "Petal.R": zero}),
    ])

def torso_surface_point(x, z, back=False, offset=0.012):
    """Place ornament geometry just above the curved torso shell."""
    profile = [
        (0.08, 0.105, 0.105), (0.14, 0.155, 0.135),
        (0.23, 0.225, 0.185), (0.36, 0.315, 0.245),
        (0.53, 0.420, 0.300), (0.73, 0.520, 0.345),
        (0.95, 0.605, 0.385), (1.17, 0.660, 0.405),
        (1.35, 0.665, 0.400), (1.49, 0.605, 0.365),
        (1.59, 0.485, 0.305), (1.66, 0.330, 0.235),
        (1.70, 0.165, 0.145), (1.715, 0.065, 0.065)
    ]
    width, depth = profile[-1][1], profile[-1][2]
    for index in range(len(profile) - 1):
        z0, w0, d0 = profile[index]
        z1, w1, d1 = profile[index + 1]
        if z0 <= z <= z1:
            t = (z - z0) / max(0.0001, z1 - z0)
            width = w0 + (w1 - w0) * t
            depth = d0 + (d1 - d0) * t
            break
    ratio = min(0.96, abs(x) / max(0.001, width))
    surface_depth = depth * math.sqrt(max(0.06, 1.0 - ratio * ratio))
    y = surface_depth + offset if back else -surface_depth - offset
    return (x, y, z)

def head_front_point(x, z, offset=0.012):
    normalized = (x / 0.84) ** 2 + ((z - 2.12) / 0.65) ** 2
    depth = 0.57 * math.sqrt(max(0.04, 1.0 - normalized))
    return (x, -depth - offset, z)

def add_kazakh_ornaments(turquoise, gold):
    """Restore the restrained turquoise-and-gold Kazakh ornament layout."""
    # Chest sun medallion: nested rings, a small central jewel and eight sun rays.
    cx, cz = 0.0, 1.285
    outer = [torso_surface_point(0.142 * math.cos(2.0 * math.pi * i / 24),
                                 cz + 0.142 * math.sin(2.0 * math.pi * i / 24))
             for i in range(24)]
    inner = [torso_surface_point(0.104 * math.cos(2.0 * math.pi * i / 24),
                                 cz + 0.104 * math.sin(2.0 * math.pi * i / 24), offset=0.016)
             for i in range(24)]
    add_curve("NEON Chest Sun Medallion Outer", outer, 0.012, gold, "Torso", True)
    add_curve("NEON Chest Sun Medallion Inner", inner, 0.008, turquoise, "Torso", True)
    star = []
    for i in range(16):
        angle = 2.0 * math.pi * i / 16
        radius = 0.060 if i % 2 == 0 else 0.034
        star.append(torso_surface_point(radius * math.cos(angle), cz + radius * math.sin(angle), offset=0.020))
    add_curve("NEON Chest Sun Medallion Star", star, 0.006, gold, "Torso", True)
    center_point = torso_surface_point(cx, cz, offset=0.025)
    add_uv("NEON Chest Medallion Core", center_point, (0.036, 0.014, 0.036), turquoise, "Torso", 48, 32)

    # Paired ram-horn scrolls follow the actual curved front surface, not a flat decal.
    scroll_xz = [
        (0.47, 1.48), (0.39, 1.43), (0.29, 1.47), (0.22, 1.41),
        (0.27, 1.34), (0.39, 1.35), (0.44, 1.28), (0.35, 1.22),
        (0.25, 1.26), (0.19, 1.20)
    ]
    for side, suffix in ((-1, "L"), (1, "R")):
        scroll = [torso_surface_point(side * x, z, offset=0.018) for x, z in scroll_xz]
        accent = [torso_surface_point(side * (x * 0.91), z - 0.025, offset=0.023) for x, z in scroll_xz[1:]]
        add_curve("NEON Torso Ram Horn Motif " + suffix, scroll, 0.015, turquoise, "Torso")
        add_curve("NEON Torso Gold Filigree " + suffix, accent, 0.006, gold, "Torso")

    # Back medallion and mirrored scrolls make the rear view intentional as well.
    back_ring = [torso_surface_point(0.132 * math.cos(2.0 * math.pi * i / 24),
                                     1.25 + 0.132 * math.sin(2.0 * math.pi * i / 24),
                                     back=True, offset=0.014)
                 for i in range(24)]
    add_curve("NEON Back Sun Medallion", back_ring, 0.010, gold, "Torso", True)
    back_scroll_xz = [(0.43, 1.46), (0.34, 1.40), (0.25, 1.44),
                      (0.19, 1.36), (0.28, 1.29), (0.40, 1.31), (0.44, 1.23)]
    for side, suffix in ((-1, "L"), (1, "R")):
        points = [torso_surface_point(side * x, z, back=True, offset=0.018) for x, z in back_scroll_xz]
        add_curve("NEON Back Ram Horn Motif " + suffix, points, 0.012, turquoise, "Torso")

    # A fine forehead arch and jewel echo the ornament language without crowding the visor.
    forehead_xz = [(-0.24, 2.58), (-0.17, 2.63), (-0.09, 2.66),
                   (0.0, 2.625), (0.09, 2.66), (0.17, 2.63), (0.24, 2.58)]
    forehead = [head_front_point(x, z, 0.016) for x, z in forehead_xz]
    add_curve("NEON Forehead Ornament", forehead, 0.010, gold, "Head")
    forehead_inner = [head_front_point(x * 0.72, z - 0.022, 0.020) for x, z in forehead_xz[1:-1]]
    add_curve("NEON Forehead Turquoise Filigree", forehead_inner, 0.006, turquoise, "Head")
    jewel_point = head_front_point(0.0, 2.655, 0.026)
    add_uv("NEON Forehead Turquoise Jewel", jewel_point, (0.028, 0.012, 0.036), turquoise, "Head", 40, 24)

    # Each detached fin receives its own slim scroll and small medallion.
    for side, suffix, bone in ((-1, "L", "Petal.L"), (1, "R", "Petal.R")):
        center_x, center_y, center_z = side * 0.80, -0.025, 0.99
        fin_points = []
        for s in (0.22, 0.32, 0.42, 0.52, 0.62, 0.72, 0.82):
            envelope = max(0.012, math.sin(math.pi * s) ** 0.84)
            radius_x = 0.118 * envelope * (1.10 - 0.18 * s)
            radius_y = 0.078 * envelope
            z = center_z + (0.5 - s) * 0.88
            fin_center_x = center_x + side * 0.045 * (s - 0.5)
            x = fin_center_x + side * min(0.045, radius_x * 0.36) * math.sin(math.pi * s)
            y = center_y - radius_y * math.sqrt(max(0.08, 1.0 - ((x - fin_center_x) / max(0.001, radius_x)) ** 2)) - 0.012
            fin_points.append((x, y, z))
        add_curve("NEON Floating Petal Ornament " + suffix, fin_points, 0.011, turquoise, bone)
        fin_accent = [(x + side * 0.012, y - 0.006, z - 0.018) for x, y, z in fin_points[1:-1]]
        add_curve("NEON Floating Petal Gold Inlay " + suffix, fin_accent, 0.005, gold, bone)

def build_character():
    global rig, model_objects
    model_objects = []
    pearl = material("NEON White Ceramic Shell", (0.94, 0.97, 1.0), 0.025, 0.23, coat=0.48)
    pearl_edge = material("NEON Ice Pearl Edge", (0.64, 0.84, 0.88), 0.12, 0.25, coat=0.42)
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

    # Two vertical detached pearl fins hang beside the torso with a clear air gap.
    add_floating_petal("NEON Floating Pearl Petal L", -1, (-0.80, -0.025, 0.99), pearl, "Petal.L")
    add_floating_petal("NEON Floating Pearl Petal R", 1, (0.80, -0.025, 0.99), pearl, "Petal.R")

    # Rounded EVE-like head and deep black oval visor.
    add_uv("NEON Rounded Pearl Head", (0, 0, 2.12), (0.84, 0.57, 0.65), pearl, "Head", 128, 96)
    add_uv("NEON Black Oval Face Visor", (0, -0.505, 2.12), (0.70, 0.105, 0.435), obsidian, "Head", 128, 96)

    # Two bright, horizontally oval cyan eyes, each with a subtle inner highlight.
    for side, suffix in ((-1, "L"), (1, "R")):
        x = side * 0.285
        eye = add_uv("NEON Cyan Eye " + suffix, (x, -0.610, 2.14), (0.155, 0.043, 0.112), cyan, "Head", 96, 64)
        # Exportable facial morph targets for future animation, one set per eye.
        basis = eye.shape_key_add(name="Basis")
        blink = eye.shape_key_add(name="Blink")
        squint = eye.shape_key_add(name="Soft_Squint")
        wide = eye.shape_key_add(name="Bright_Wide")
        for index in range(len(eye.data.vertices)):
            base = basis.data[index].co.copy()
            blink.data[index].co = (base.x, base.y, base.z * 0.045)
            squint.data[index].co = (base.x * 1.02, base.y, base.z * 0.52)
            wide.data[index].co = (base.x * 1.03, base.y, base.z * 1.20)
        add_uv("NEON Eye Inner Glow " + suffix, (x, -0.647, 2.14), (0.102, 0.014, 0.070), cyan, "Head", 64, 48)

    # Temporary Pure White pass: keep the canonical ornament functions/materials available,
    # but do not instantiate decorative geometry until the separately approved ornament pass.

    # Small cyan levitation core under the torso.
    add_uv("NEON Levitation Core", (0, 0.01, 0.12), (0.22, 0.18, 0.055), glow, "Root")

    # No chest lettering in the temporary plain-white character pass.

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
        ("Key Softbox", (3, -4, 6), 520, 5.0, (1.0, 1.0, 1.0)),
        ("Cool Rim", (-4, 1, 4), 620, 4.0, (0.55, 0.72, 1.0)),
        ("Neutral Fill", (4, 2, 2.5), 320, 3.0, (1.0, 1.0, 1.0)),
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
        scene.eevee.taa_render_samples = 160
        if hasattr(scene.eevee, "use_gtao"):
            scene.eevee.use_gtao = True
            scene.eevee.gtao_distance = 1.4
            scene.eevee.gtao_factor = 1.2
        if hasattr(scene.eevee, "use_soft_shadows"):
            scene.eevee.use_soft_shadows = True
    scene.render.resolution_x = 1200
    scene.render.resolution_y = 1200
    scene.render.resolution_percentage = 100
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.color_depth = "8"
    scene.render.film_transparent = False
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.world.color = (0.012, 0.02, 0.045)
    view_transforms = scene.view_settings.bl_rna.properties["view_transform"].enum_items.keys()
    scene.view_settings.view_transform = "AgX" if "AgX" in view_transforms else "Standard"
    scene.view_settings.exposure = -0.15
    # Blender 3.0 (Ubuntu package) exposes no named contrast looks.
    # Select a look only when that exact enum is available in this Blender build.
    available_looks = {item.identifier for item in scene.view_settings.bl_rna.properties["look"].enum_items}
    if "Medium High Contrast" in available_looks:
        scene.view_settings.look = "Medium High Contrast"
    elif "Medium High Contrast" not in available_looks and "None" in available_looks:
        scene.view_settings.look = "None"
    scene.view_settings.exposure = -0.35
    scene.view_settings.gamma = 1.0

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
    tile = 1200
    sheet = bpy.data.images.new("NEON Canonical Four View Review", width=tile * 2, height=tile * 2, alpha=True)
    pixels = array.array("f", [0.0]) * (tile * tile * 4 * 4)
    for index, image in enumerate(rendered):
        source = array.array("f", [0.0]) * (tile * tile * 4)
        image.pixels.foreach_get(source)
        x_offset = (index % 2) * tile
        # Blender stores image pixels bottom-up. Reverse tile rows so the
        # exported review sheet reads FRONT / SIDE on top, BACK / 3-4 below.
        y_offset = (1 - (index // 2)) * tile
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
