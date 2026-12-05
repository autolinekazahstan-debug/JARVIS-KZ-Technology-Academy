#!/usr/bin/env python3
"""Create a non-destructive, body-conforming Jarvis armor candidate in Blender.

This is a procedural art-direction prototype, not final concept approval. It
imports a generated human GLB, projects fitted plate patches onto the torso and
limbs, assigns each plate to the nearest deform bone, and exports a separate
GLB so the untouched Ara3D source is preserved.
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import bpy
import bmesh
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree


def arguments():
    if "--" not in sys.argv:
        raise RuntimeError("Expected: blender --background --python build_jarvis_armor.py -- input.glb output.glb")
    args = sys.argv[sys.argv.index("--") + 1:]
    if len(args) != 2:
        raise RuntimeError("Expected input GLB and output GLB")
    return Path(args[0]).resolve(), Path(args[1]).resolve()


def make_material(name, base, metallic, roughness, emission=None):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*base, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*base, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emission:
        socket = bsdf.inputs.get("Emission Color") or bsdf.inputs.get("Emission")
        if socket:
            socket.default_value = (*emission, 1.0)
        strength = bsdf.inputs.get("Emission Strength")
        if strength:
            strength.default_value = 1.8
    return mat


def bone_segment_distance(point, head, tail):
    axis = tail - head
    length_sq = axis.length_squared
    if length_sq < 1e-10:
        return (point - head).length
    t = max(0.0, min(1.0, (point - head).dot(axis) / length_sq))
    return (point - (head + axis * t)).length


def closest_bone(point, armature, hints):
    bones = [b for b in armature.data.bones if b.use_deform]
    if not bones:
        bones = list(armature.data.bones)
    preferred = [b for b in bones if any(h in b.name.lower() for h in hints)]
    pool = preferred or bones
    best = min(pool, key=lambda b: bone_segment_distance(
        point, armature.matrix_world @ b.head_local, armature.matrix_world @ b.tail_local
    ))
    return best.name


def add_plate(name, center, rx, rz, material, hints, body_bvh, body_center, armature, front_sign=-1.0):
    # A dense elliptical patch is projected onto the nearest body surface.
    # This avoids floating primitive cubes and follows the actual generated anatomy.
    verts, faces = [], []
    # Keep the fitted shells smooth enough for review while avoiding thousands of
    # expensive BVH nearest-surface queries per panel on hosted CPU runners.
    rings, segments = 6, 24
    center = Vector(center)
    world_center = center.copy()

    def project(x, z):
        probe = Vector((x, center.y, z))
        nearest = body_bvh.find_nearest(probe)
        if nearest is None:
            surface = probe
            normal = Vector((0.0, front_sign, 0.0))
        else:
            surface, normal, _, _ = nearest
            if front_sign < 0 and normal.y > 0:
                normal.negate()
            elif front_sign > 0 and normal.y < 0:
                normal.negate()
        return tuple(surface + normal.normalized() * 0.012)

    verts.append(project(center.x, center.z))
    for ring in range(1, rings + 1):
        radius = ring / rings
        for seg in range(segments):
            angle = (2.0 * math.pi * seg) / segments
            x = center.x + math.cos(angle) * rx * radius
            z = center.z + math.sin(angle) * rz * radius
            verts.append(project(x, z))

    # Fan from a single center vertex, then concentric quad rings.
    for seg in range(segments):
        faces.append((0, 1 + seg, 1 + (seg + 1) % segments))
    for ring in range(rings - 1):
        inner = 1 + ring * segments
        outer = inner + segments
        for seg in range(segments):
            a = inner + seg
            b = inner + (seg + 1) % segments
            c = outer + (seg + 1) % segments
            d = outer + seg
            faces.append((a, d, c, b))

    # The projected surface points are in world space. A skinned mesh must
    # store vertices in armature-local rest space; otherwise the armature
    # modifier applies a second transform and the plates drift away from the
    # body (most visibly on pelvis and legs).
    if armature:
        world_to_armature = armature.matrix_world.inverted_safe()
        verts = [tuple(world_to_armature @ Vector(vertex)) for vertex in verts]

    mesh = bpy.data.meshes.new(name + " fitted shell")
    mesh.from_pydata(verts, [], faces)
    mesh.materials.append(material)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)

    # Give each plate a real edge and a subtle bevel, rather than a flat sticker.
    solid = obj.modifiers.new("Armor shell thickness", "SOLIDIFY")
    solid.thickness = 0.018
    solid.offset = 0.0
    bevel = obj.modifiers.new("Machined plate edges", "BEVEL")
    bevel.width = 0.008
    bevel.segments = 3
    normal_mod = obj.modifiers.new("Weighted corner normals", "WEIGHTED_NORMAL")

    if armature:
        group = obj.vertex_groups.new(name=closest_bone(world_center, armature, hints))
        group.add(list(range(len(verts))), 1.0, "REPLACE")
        obj.parent = armature
        obj.matrix_parent_inverse = Matrix.Identity(4)
        obj.location = (0.0, 0.0, 0.0)
        obj.rotation_euler = (0.0, 0.0, 0.0)
        obj.scale = (1.0, 1.0, 1.0)
        mod = obj.modifiers.new("Jarvis skeletal attachment", "ARMATURE")
        mod.object = armature
    obj["jarvis_artifact_role"] = "procedural_fitted_armor_candidate"
    obj["visual_approval"] = "pending"
    return obj


def main():
    source, destination = arguments()
    if not source.is_file():
        raise FileNotFoundError(source)
    destination.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(source))

    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        raise RuntimeError("Input GLB has no mesh objects")
    armatures = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]
    armature = armatures[0] if armatures else None

    # Blender 4.2 exposes BVHTree.FromObject/FromBMesh, not FromObjects.
    # Merge evaluated mesh geometry into one temporary world-space BMesh so
    # nearest-surface projection works across all body/clothing mesh objects.
    depsgraph = bpy.context.evaluated_depsgraph_get()
    body_bm = bmesh.new()
    try:
        for obj in meshes:
            evaluated = obj.evaluated_get(depsgraph)
            evaluated_mesh = evaluated.to_mesh()
            try:
                # BMesh appends the imported vertices. Index the appended range
                # directly instead of rebuilding/scanning a set of every prior vertex
                # for each mesh (which becomes quadratic on dense character exports).
                first_new_vertex = len(body_bm.verts)
                body_bm.from_mesh(evaluated_mesh)
                body_bm.verts.ensure_lookup_table()
                matrix = evaluated.matrix_world
                for index in range(first_new_vertex, len(body_bm.verts)):
                    body_bm.verts[index].co = matrix @ body_bm.verts[index].co
            finally:
                evaluated.to_mesh_clear()
        body_bm.verts.ensure_lookup_table()
        body_bm.faces.ensure_lookup_table()
        if not body_bm.faces:
            raise RuntimeError("Evaluated body meshes contain no faces")
        bvh = BVHTree.FromBMesh(body_bm, epsilon=0.0005)
    finally:
        body_bm.free()
    if bvh is None:
        raise RuntimeError("Could not build combined world-space body surface BVH")

    corners = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
    low = Vector((min(v.x for v in corners), min(v.y for v in corners), min(v.z for v in corners)))
    high = Vector((max(v.x for v in corners), max(v.y for v in corners), max(v.z for v in corners)))
    height = high.z - low.z
    width = high.x - low.x
    depth = high.y - low.y
    if height < 1.0 or width < 0.2:
        raise RuntimeError(f"Unexpected human bounds: height={height}, width={width}")
    center = (low + high) * 0.5
    front_y = low.y - max(depth * 0.08, 0.04)
    back_y = high.y + max(depth * 0.08, 0.04)

    graphite = make_material("Jarvis | ceramic graphite", (0.018, 0.027, 0.040), 0.82, 0.27)
    titanium = make_material("Jarvis | brushed titanium", (0.24, 0.30, 0.36), 0.88, 0.23)
    gold = make_material("Jarvis | champagne gold", (0.52, 0.34, 0.12), 0.86, 0.24)
    cyan = make_material("Jarvis | cyan light channel", (0.015, 0.22, 0.29), 0.48, 0.22, (0.02, 0.65, 0.9))

    # Locations are normalized to the generated character bounds. All panels
    # are separate, editable meshes and remain a candidate layer over the base.
    def z(frac): return low.z + height * frac
    def x(frac): return center.x + width * frac
    plate_specs = [
        ("JARVIS_CHEST_CORE", (center.x, front_y, z(0.675)), width*0.205, height*0.090, titanium, ("spine", "chest", "upperarm")),
        ("JARVIS_LEFT_PECTORAL", (x(-0.115), front_y, z(0.700)), width*0.105, height*0.055, graphite, ("chest", "spine")),
        ("JARVIS_RIGHT_PECTORAL", (x(0.115), front_y, z(0.700)), width*0.105, height*0.055, graphite, ("chest", "spine")),
        ("JARVIS_ABDOMEN", (center.x, front_y, z(0.585)), width*0.145, height*0.070, graphite, ("spine", "abdomen")),
        ("JARVIS_PELVIS", (center.x, front_y, z(0.485)), width*0.175, height*0.050, titanium, ("pelvis", "spine")),
        ("JARVIS_LEFT_SHOULDER", (x(-0.285), front_y, z(0.785)), width*0.105, height*0.050, graphite, ("shoulder", "upperarm")),
        ("JARVIS_RIGHT_SHOULDER", (x(0.285), front_y, z(0.785)), width*0.105, height*0.050, graphite, ("shoulder", "upperarm")),
        ("JARVIS_LEFT_FOREARM", (x(-0.365), front_y, z(0.565)), width*0.060, height*0.070, titanium, ("forearm", "lowerarm")),
        ("JARVIS_RIGHT_FOREARM", (x(0.365), front_y, z(0.565)), width*0.060, height*0.070, titanium, ("forearm", "lowerarm")),
        ("JARVIS_LEFT_THIGH", (x(-0.105), front_y, z(0.365)), width*0.070, height*0.080, graphite, ("thigh", "upperleg")),
        ("JARVIS_RIGHT_THIGH", (x(0.105), front_y, z(0.365)), width*0.070, height*0.080, graphite, ("thigh", "upperleg")),
        ("JARVIS_LEFT_KNEE", (x(-0.105), front_y, z(0.245)), width*0.070, height*0.042, titanium, ("knee", "lowerleg")),
        ("JARVIS_RIGHT_KNEE", (x(0.105), front_y, z(0.245)), width*0.070, height*0.042, titanium, ("knee", "lowerleg")),
        ("JARVIS_LEFT_SHIN", (x(-0.105), front_y, z(0.145)), width*0.060, height*0.070, graphite, ("shin", "lowerleg")),
        ("JARVIS_RIGHT_SHIN", (x(0.105), front_y, z(0.145)), width*0.060, height*0.070, graphite, ("shin", "lowerleg")),
    ]
    created = []
    for spec in plate_specs:
        created.append(add_plate(spec[0], spec[1], spec[2], spec[3], spec[4], spec[5], bvh, center, armature, front_sign=-1.0))

    # Narrow cyan inlays and gold fasteners are intentionally restrained.
    add_plate("JARVIS_CYAN_CHEST_INLAY", (center.x, front_y - 0.01, z(0.675)), width*0.018, height*0.062, cyan, ("spine", "chest"), bvh, center, armature, front_sign=-1.0)
    add_plate("JARVIS_GOLD_STERNUM_TRIM", (center.x, front_y - 0.012, z(0.675)), width*0.006, height*0.072, gold, ("spine", "chest"), bvh, center, armature, front_sign=-1.0)

    # Preserve source meshes and armature; export both original and armor layers.
    bpy.ops.object.select_all(action="DESELECT")
    for obj in bpy.context.scene.objects:
        if obj.type in {"MESH", "ARMATURE"}:
            obj.select_set(True)
    bpy.context.view_layer.objects.active = armature or meshes[0]
    bpy.ops.export_scene.gltf(
        filepath=str(destination),
        export_format="GLB",
        use_selection=True,
        export_animations=True,
        export_skins=True,
        export_morph=True,
        export_materials="EXPORT",
    )
    print(f"JARVIS_ARMOR_CANDIDATE_EXPORTED panels={len(created)+2} output={destination}")


if __name__ == "__main__":
    main()
