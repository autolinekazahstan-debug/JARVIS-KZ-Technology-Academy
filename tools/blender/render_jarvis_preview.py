"""Render disposable front and three-quarter previews of the Jarvis blockout."""
import os
import sys

import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
output_dir = os.path.abspath(args[0] if args else "jarvis-preview")
os.makedirs(output_dir, exist_ok=True)

scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE_NEXT"
scene.render.resolution_x = 1024
scene.render.resolution_y = 1024
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
scene.render.film_transparent = False
scene.render.image_settings.color_depth = "8"
scene.render.filepath = os.path.join(output_dir, "jarvis-preview.png")
scene.render.resolution_percentage = 100
scene.render.engine = "BLENDER_EEVEE_NEXT"
scene.view_settings.view_transform = "AgX"

if scene.world is None:
    scene.world = bpy.data.worlds.new("Jarvis Preview World")
scene.world.use_nodes = True
background = scene.world.node_tree.nodes.get("Background")
background.inputs["Color"].default_value = (0.018, 0.026, 0.042, 1.0)
background.inputs["Strength"].default_value = 0.35

target = Vector((0.0, 0.0, 1.12))

def aim(obj, point):
    obj.rotation_euler = (Vector(point) - obj.location).to_track_quat("-Z", "Y").to_euler()

def add_area(name, location, energy, size, color):
    data = bpy.data.lights.new(name, "AREA")
    data.energy = energy
    data.shape = "DISK"
    data.size = size
    data.color = color
    obj = bpy.data.objects.new(name, data)
    scene.collection.objects.link(obj)
    obj.location = location
    aim(obj, target)
    return obj

add_area("Preview Key", (4.0, -4.5, 5.0), 850, 4.0, (0.72, 0.84, 1.0))
add_area("Preview Fill", (-4.0, -2.5, 2.7), 550, 3.5, (0.35, 0.62, 1.0))
add_area("Preview Rim", (0.0, 3.0, 4.0), 1000, 3.0, (1.0, 0.62, 0.28))

camera_data = bpy.data.cameras.new("Jarvis Preview Camera")
camera_data.type = "ORTHO"
camera_data.ortho_scale = 3.05
camera = bpy.data.objects.new("Jarvis Preview Camera", camera_data)
scene.collection.objects.link(camera)
scene.camera = camera

views = [
    ("jarvis-front.png", (0.0, -7.0, 2.15)),
    ("jarvis-three-quarter.png", (3.8, -6.2, 2.55)),
    ("jarvis-profile.png", (7.0, 0.0, 2.15)),
    ("jarvis-back.png", (0.0, 7.0, 2.15)),
    ("jarvis-back-three-quarter.png", (-3.8, 6.2, 2.55)),
]
for filename, location in views:
    camera.location = location
    aim(camera, target)
    scene.render.filepath = os.path.join(output_dir, filename)
    bpy.ops.render.render(write_still=True)
    assert os.path.isfile(scene.render.filepath), "Preview render was not created: " + filename
    assert os.path.getsize(scene.render.filepath) > 1000, "Preview render is unexpectedly small: " + filename
    print("JARVIS_PREVIEW_RENDERED: " + scene.render.filepath)

print("JARVIS_PREVIEW_RENDERING_PASSED")
