# Blender 4.2+ background script.
# Builds a deliberately simple, editable Jarvis blockout and two test actions.
# This is NOT the approved final character model.
import os

import bpy
from mathutils import Vector

bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.armatures, bpy.data.materials, bpy.data.actions):
    pass

def mat(name, color, metallic=0.0, roughness=0.45, emission=0.0):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1)
    m.use_nodes=True
    p=m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value=(*color,1)
    p.inputs["Metallic"].default_value=metallic
    p.inputs["Roughness"].default_value=roughness
    if emission:
        p.inputs["Emission Color"].default_value=(*color,1)
        p.inputs["Emission Strength"].default_value=emission
    return m

GRAPHITE=mat("Jarvis | graphite composite",(0.035,0.05,0.075),0.72,0.28)
SILVER=mat("Jarvis | brushed titanium",(0.34,0.40,0.47),0.82,0.24)
CYAN=mat("Jarvis | cyan light",(0.015,0.55,0.95),0.25,0.22,2.5)
GOLD=mat("Jarvis | warm gold",(0.72,0.43,0.10),0.7,0.25)
SKIN=mat("Jarvis | face",(0.62,0.39,0.27),0.0,0.52)
HAIR=mat("Jarvis | hair",(0.025,0.018,0.015),0.05,0.6)

arm_data=bpy.data.armatures.new("JARVIS_RIG")
arm=bpy.data.objects.new("JARVIS_RIG",arm_data); bpy.context.collection.objects.link(arm)
bpy.context.view_layer.objects.active=arm; arm.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
bones={}
def bone(name, head, tail, parent=None):
    b=arm_data.edit_bones.new(name); b.head=head; b.tail=tail
    if parent: b.parent=arm_data.edit_bones[parent]
    bones[name]=name
bone("root",(0,0,0),(0,0,0.18))
bone("pelvis",(0,0,0.92),(0,0,1.18),"root")
bone("spine",(0,0,1.18),(0,0,1.48),"pelvis")
bone("chest",(0,0,1.48),(0,0,1.78),"spine")
bone("neck",(0,0,1.78),(0,0,1.91),"chest")
bone("head",(0,0,1.91),(0,0,2.22),"neck")
for side,sign in (("L",1),("R",-1)):
    x=0.28*sign
    bone("upper_arm."+side,(x,0,1.68),(x*1.65,0,1.40),"chest")
    bone("forearm."+side,(x*1.65,0,1.40),(x*1.95,0,1.12),"upper_arm."+side)
    bone("hand."+side,(x*1.95,0,1.12),(x*2.08,0,1.02),"forearm."+side)
    bone("thigh."+side,(0.13*sign,0,0.98),(0.15*sign,0,0.56),"pelvis")
    bone("shin."+side,(0.15*sign,0,0.56),(0.15*sign,0,0.12),"thigh."+side)
    bone("foot."+side,(0.15*sign,0,0.12),(0.15*sign,0.28,0.06),"shin."+side)
bpy.ops.object.mode_set(mode='OBJECT')
arm.show_in_front=True

def part(name, loc, scale, material, bone_name, shape="cube", bevel=0.04):
    if shape=="sphere": bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, location=loc)
    elif shape=="cylinder": bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=1, depth=1, location=loc)
    else: bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o=bpy.context.object; o.name=name; o.dimensions=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if shape=="cube" and bevel:
        mod=o.modifiers.new("Soft armor edges","BEVEL"); mod.width=bevel; mod.segments=3
        o.modifiers.new("Weighted corner normals","WEIGHTED_NORMAL")
    o.data.materials.append(material)
    vg=o.vertex_groups.new(name=bone_name); vg.add(list(range(len(o.data.vertices))),1.0,'REPLACE')
    mod=o.modifiers.new("Jarvis skeleton","ARMATURE"); mod.object=arm
    # glTF expects skinned meshes to be children of their armature object.
    # The armature has identity transforms, so parenting preserves the blockout pose.
    o.parent=arm
    return o

# Human face remains exposed; all forms are provisional blockout geometry.
part("Torso armor",(0,0,1.55),(0.66,0.34,0.58),GRAPHITE,"chest")
part("Chest titanium plate",(0,-0.185,1.60),(0.38,0.045,0.28),SILVER,"chest")
part("JARVIS cyan core",(0,-0.22,1.60),(0.10,0.025,0.10),CYAN,"chest","sphere")
part("Gold chest insignia",(0,-0.225,1.42),(0.12,0.025,0.035),GOLD,"chest")
part("Pelvis armor",(0,0,1.05),(0.48,0.30,0.25),GRAPHITE,"pelvis")
part("Neck",(0,0,1.85),(0.16,0.16,0.18),SILVER,"neck","cylinder")
part("Human face",(0,-0.015,2.04),(0.28,0.24,0.32),SKIN,"head","sphere")
part("Hair",(0,0.015,2.19),(0.29,0.25,0.12),HAIR,"head","sphere")
# Readable friendly human facial landmarks for the first proportion pass.
for side,sign in (("L",1),("R",-1)):
    part("Ear "+side,(0.145*sign,-0.005,2.045),(0.055,0.075,0.105),SKIN,"head","sphere")
    part("Eye socket "+side,(0.071*sign,-0.128,2.075),(0.052,0.026,0.038),GRAPHITE,"head","sphere")
    part("Eye "+side,(0.071*sign,-0.148,2.075),(0.034,0.014,0.026),SILVER,"head","sphere")
    part("Iris "+side,(0.071*sign,-0.158,2.075),(0.016,0.009,0.018),CYAN,"head","sphere")
    part("Eyebrow "+side,(0.071*sign,-0.139,2.119),(0.064,0.018,0.014),HAIR,"head")
    part("Hair temple "+side,(0.137*sign,-0.018,2.145),(0.045,0.19,0.13),HAIR,"head","sphere")
part("Nose bridge",(0,-0.139,2.035),(0.045,0.045,0.075),SKIN,"head","sphere")
part("Nose tip",(0,-0.159,2.012),(0.052,0.038,0.035),SKIN,"head","sphere")
part("Mouth",(0,-0.137,1.982),(0.082,0.018,0.018),GRAPHITE,"head")
for side,sign in (("L",1),("R",-1)):
    x=0.43*sign
    part("Shoulder "+side,(x,0,1.68),(0.27,0.34,0.25),SILVER,"upper_arm."+side,"sphere")
    part("Upper arm "+side,(0.55*sign,0,1.43),(0.19,0.20,0.39),GRAPHITE,"upper_arm."+side)
    part("Elbow "+side,(0.70*sign,0,1.39),(0.20,0.22,0.16),GOLD,"forearm."+side,"sphere")
    part("Forearm "+side,(0.76*sign,0,1.22),(0.18,0.20,0.34),SILVER,"forearm."+side)
    part("Hand "+side,(0.84*sign,0,1.05),(0.16,0.15,0.18),GRAPHITE,"hand."+side,"sphere")
    part("Thigh "+side,(0.14*sign,0,0.78),(0.22,0.25,0.40),GRAPHITE,"thigh."+side)
    part("Knee "+side,(0.15*sign,-0.02,0.55),(0.23,0.27,0.16),SILVER,"shin."+side,"sphere")
    part("Shin "+side,(0.15*sign,0,0.32),(0.19,0.22,0.38),GRAPHITE,"shin."+side)
    part("Boot "+side,(0.15*sign,0.12,0.09),(0.22,0.38,0.16),SILVER,"foot."+side)
    part("Cyan arm strip "+side,(0.76*sign,-0.108,1.23),(0.035,0.018,0.23),CYAN,"forearm."+side)

# Create simple bone animation clips for pipeline validation.
def key_action(name, frames):
    arm.animation_data_create()
    arm.animation_data.action=bpy.data.actions.new(name)
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active=arm
    bpy.ops.object.mode_set(mode='POSE')
    for frame, pose in frames:
        bpy.context.scene.frame_set(frame)
        for bone_name, rot in pose.items():
            pb=arm.pose.bones[bone_name]; pb.rotation_mode='XYZ'; pb.rotation_euler=rot
            pb.keyframe_insert(data_path="rotation_euler",frame=frame,group=bone_name)
    bpy.ops.object.mode_set(mode='OBJECT')
    action=arm.animation_data.action
    action.use_fake_user=True
    return action

key_action("JARVIS_Idle",[(1,{"chest":(0,0,0)}),(24,{"chest":(0.012,0,0)}),(48,{"chest":(0,0,0)})])
key_action("JARVIS_Greeting",[(1,{"upper_arm.L":(0,0,0),"forearm.L":(0,0,0)}),(12,{"upper_arm.L":(-0.15,0,0.85),"forearm.L":(0,0,0.45)}),(24,{"upper_arm.L":(-0.15,0,0.85),"forearm.L":(0,0,0.95)}),(36,{"upper_arm.L":(-0.15,0,0.85),"forearm.L":(0,0,0.35)}),(48,{"upper_arm.L":(0,0,0),"forearm.L":(0,0,0)})])

# Keep the armature active and save a native editable scene.
bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active=arm
bpy.context.scene.frame_start=1; bpy.context.scene.frame_end=48
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath("jarvis_blockout.blend"))
# Export the editable blockout with both named actions for Godot import testing.
bpy.ops.export_scene.gltf(filepath=os.path.abspath("jarvis_blockout.glb"), export_format="GLB", export_animations=True, export_animation_mode="ACTIONS")
print("JARVIS_BLOCKOUT_CREATED: editable scene, provisional rig, idle and greeting actions, GLB export")
