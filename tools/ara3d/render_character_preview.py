#!/usr/bin/env python3
"""Render neutral studio previews of an imported Ara3D GLB in Blender."""
from __future__ import annotations

import os
import sys
from pathlib import Path

import bpy
from mathutils import Vector


def args_after_separator():
    if "--" not in sys.argv:
        raise RuntimeError("Expected: blender --background --python render_character_preview.py -- model.glb output_dir")
    values = sys.argv[sys.argv.index("--") + 1:]
    if len(values) != 2:
        raise RuntimeError("Expected GLB path and output directory")
    return Path(values[0]).resolve(), Path(values[1]).resolve()


def main():
    model_path, output_dir = args_after_separator()
    if not model_path.is_file():
        raise FileNotFoundError(model_path)
    output_dir.mkdir(parents=True, exist_ok=True)

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(model_path))

    meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    if not meshes:
        raise RuntimeError("Imported GLB contains no mesh objects")

    corners = [obj.matrix_world @ Vector(corner) for obj in meshes for corner in obj.bound_box]
    min_v = Vector((min(v.x for v in corners), min(v.y for v in corners), min(v.z for v in corners)))
    max_v = Vector((max(v.x for v in corners), max(v.y for v in corners), max(v.z for v in corners)))
    center = (min_v + max_v) * 0.5
    height = max(max_v.z - min_v.z, 1.0)
    width = max(max_v.x - min_v.x, 0.5)

    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE_NEXT"
    scene.eevee.taa_render_samples = 16
    scene.render.resolution_x = 900
    scene.render.resolution_y = 900
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.film_transparent = False
    scene.view_settings.view_transform = "AgX"
    scene.render.image_settings.color_mode = "RGBA"

    world = bpy.data.worlds.new("Jarvis neutral studio") if not bpy.data.worlds else bpy.data.worlds[0]
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.055, 0.075, 0.11, 1.0)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.35

    def area_light(name, location, energy, size, color):
        data = bpy.data.lights.new(name, "AREA")
        data.energy = energy
        data.shape = "DISK"
        data.size = size
        data.color = color
        obj = bpy.data.objects.new(name, data)
        scene.collection.objects.link(obj)
        obj.location = location
        obj.rotation_euler = (center - obj.location).to_track_quat("-Z", "Y").to_euler()
        return obj

    area_light("Key softbox", (center.x - height * 0.65, center.y - height, center.z + height * 0.75), 1800, height * 0.8, (0.78, 0.88, 1.0))
    area_light("Fill softbox", (center.x + height * 0.8, center.y - height * 0.55, center.z + height * 0.15), 1100, height * 0.9, (0.45, 0.72, 1.0))
    area_light("Warm rim", (center.x + height * 0.15, center.y + height * 0.65, center.z + height * 0.65), 2100, height * 0.7, (1.0, 0.68, 0.38))

    ground_z = min_v.z - 0.025
    bpy.ops.mesh.primitive_plane_add(size=height * 5, location=(center.x, center.y, ground_z))
    ground = bpy.context.object
    ground.name = "Preview ground"
    ground_mat = bpy.data.materials.new("Matte dark studio floor")
    ground_mat.diffuse_color = (0.025, 0.035, 0.05, 1.0)
    ground_mat.use_nodes = True
    ground_mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.025, 0.035, 0.05, 1.0)
    ground_mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.82
    ground.data.materials.append(ground_mat)

    camera_data = bpy.data.cameras.new("Jarvis preview camera")
    camera = bpy.data.objects.new("Jarvis preview camera", camera_data)
    scene.collection.objects.link(camera)
    scene.camera = camera
    camera_data.type = "ORTHO"
    camera_data.ortho_scale = max(height * 1.28, width * 1.8)
    camera_data.lens = 55

    def render_view(filename, target, offset, ortho_scale):
        camera_data.ortho_scale = ortho_scale
        camera.location = target + Vector(offset) * height
        camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = str(output_dir / filename)
        bpy.ops.render.render(write_still=True)

    render_view("jarvis-front.png", center, (0.0, -3.0, 0.04), max(height * 1.28, width * 1.8))
    render_view("jarvis-three-quarter.png", center, (2.15, -2.55, 0.08), max(height * 1.28, width * 1.8))

    # A dedicated portrait is required to judge identity, skin, eyes, hairline,
    # facial proportions and armor/neck intersections. A full-body frame cannot
    # hide these defects behind a tiny face occupying a few dozen pixels.
    face_target = Vector((center.x, center.y, max_v.z - height * 0.115))
    camera_data.ortho_scale = height * 0.38
    scene.eevee.taa_render_samples = 32
    scene.render.resolution_x = 1200
    scene.render.resolution_y = 1200
    render_view("jarvis-face-closeup.png", face_target, (0.0, -2.8, 0.015), height * 0.38)
    render_view("jarvis-face-three-quarter.png", face_target, (1.0, -2.55, 0.015), height * 0.38)
    print("JARVIS_CHARACTER_PREVIEWS_RENDERED")


if __name__ == "__main__":
    main()
