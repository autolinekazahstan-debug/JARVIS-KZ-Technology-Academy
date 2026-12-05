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

GRAPHITE=mat("Jarvis | graphite composite",(0.035,0.05,0.075),0.62,0.34)
SILVER=mat("Jarvis | brushed titanium",(0.34,0.40,0.47),0.72,0.30)
CYAN=mat("Jarvis | cyan light",(0.015,0.55,0.95),0.18,0.28,2.0)
GOLD=mat("Jarvis | warm gold",(0.72,0.43,0.10),0.58,0.32)
SKIN=mat("Jarvis | face",(0.62,0.39,0.27),0.0,0.62)
HAIR=mat("Jarvis | hair",(0.018,0.014,0.012),0.0,0.82)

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
    # Joint pivots are aligned to the centers of the visible armor segments.
    bone("upper_arm."+side,(0.43*sign,0,1.68),(0.65*sign,0,1.43),"chest")
    bone("forearm."+side,(0.65*sign,0,1.43),(0.76*sign,0,1.22),"upper_arm."+side)
    bone("hand."+side,(0.76*sign,0,1.22),(0.84*sign,0,1.05),"forearm."+side)
    bone("thigh."+side,(0.13*sign,0,0.98),(0.15*sign,0,0.56),"pelvis")
    bone("shin."+side,(0.15*sign,0,0.56),(0.15*sign,0,0.12),"thigh."+side)
    bone("foot."+side,(0.15*sign,0,0.12),(0.15*sign,0.28,0.06),"shin."+side)
bpy.ops.object.mode_set(mode='OBJECT')
arm.show_in_front=True

def part(name, loc, scale, material, bone_name, shape="cube", bevel=0.04):
    if shape=="sphere": bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=32, location=loc)
    elif shape=="cylinder": bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=1, depth=1, location=loc)
    else: bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o=bpy.context.object; o.name=name; o.dimensions=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if shape in ("sphere", "cylinder"):
        for polygon in o.data.polygons:
            polygon.use_smooth=True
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

# Controlled geometry refinement pass. Preserve the approved human-face / exosuit identity.
# Shape the base head mesh into a softer jawline before authoring its morph targets.
part("Torso armor",(0,0,1.55),(0.66,0.34,0.58),GRAPHITE,"chest",bevel=0.105)
part("Chest titanium plate",(0,-0.185,1.60),(0.38,0.045,0.28),SILVER,"chest")
part("Left pectoral armor",(-0.205,-0.19,1.69),(0.20,0.055,0.22),SILVER,"chest")
part("Right pectoral armor",(0.205,-0.19,1.69),(0.20,0.055,0.22),SILVER,"chest")
part("Upper chest collar",(0,-0.17,1.84),(0.46,0.09,0.075),SILVER,"chest")
part("Chest lower armor",(0,-0.18,1.43),(0.42,0.055,0.10),GRAPHITE,"chest")
part("Left clavicle armor",(-0.19,-0.205,1.79),(0.22,0.045,0.075),SILVER,"chest",bevel=0.025)
part("Right clavicle armor",(0.19,-0.205,1.79),(0.22,0.045,0.075),SILVER,"chest",bevel=0.025)
part("Left rib side plate",(-0.285,-0.105,1.53),(0.095,0.20,0.31),SILVER,"chest",bevel=0.035)
part("Right rib side plate",(0.285,-0.105,1.53),(0.095,0.20,0.31),SILVER,"chest",bevel=0.035)
part("Upper sternum light",(0,-0.218,1.755),(0.035,0.018,0.075),CYAN,"chest",bevel=0.008)
part("JARVIS cyan core",(0,-0.25,1.60),(0.10,0.025,0.10),CYAN,"chest","sphere")
part("Gold chest insignia",(0,-0.245,1.42),(0.12,0.025,0.035),GOLD,"chest")
part("Left chest cyan tracer",(-0.25,-0.225,1.58),(0.018,0.014,0.18),CYAN,"chest")
part("Right chest cyan tracer",(0.25,-0.225,1.58),(0.018,0.014,0.18),CYAN,"chest")
part("Abdominal upper segment",(0,-0.17,1.27),(0.36,0.075,0.10),SILVER,"spine")
part("Abdominal lower segment",(0,-0.16,1.16),(0.32,0.07,0.08),GRAPHITE,"pelvis")
part("Neck guard",(0,-0.09,1.86),(0.25,0.10,0.10),GRAPHITE,"neck")
part("Rear neck armor",(0,0.105,1.86),(0.28,0.10,0.12),SILVER,"neck",bevel=0.035)
part("Left neck collar segment",(-0.13,-0.11,1.88),(0.09,0.07,0.09),SILVER,"neck","sphere")
part("Right neck collar segment",(0.13,-0.11,1.88),(0.09,0.07,0.09),SILVER,"neck","sphere")
part("Pelvis armor",(0,0,1.05),(0.48,0.30,0.25),GRAPHITE,"pelvis")
part("Neck",(0,0,1.85),(0.16,0.16,0.18),SILVER,"neck","cylinder")
face=part("Human face",(0,-0.015,2.04),(0.30,0.24,0.34),SKIN,"head","sphere")
# Refine the ellipsoid into a gently tapered human jaw and fuller cheek / forehead silhouette.
for vertex in face.data.vertices:
    z=vertex.co.z
    if z < -0.045:
        vertex.co.x *= 0.78 + 0.18 * max(0.0, (z + 0.17) / 0.125)
    elif z > 0.055:
        vertex.co.x *= 0.94
    vertex.co.y *= 0.94
face.data.update()
# Exportable facial morph targets: subtle smile and jaw movement.
face_basis=face.shape_key_add(name="Basis")
face_smile=face.shape_key_add(name="FaceSmile")
face_jaw=face.shape_key_add(name="FaceJawOpen")
for index, vertex in enumerate(face_basis.data):
    x,y,z=vertex.co
    if z < -0.015 and abs(x) > 0.025:
        weight=min(1.0,abs(x)/0.10)
        face_smile.data[index].co.z += 0.012*weight
    if z < -0.02:
        weight=min(1.0,(-z-0.02)/0.10)
        face_jaw.data[index].co.z -= 0.018*weight
part("Jaw and chin",(0,-0.045,1.965),(0.18,0.135,0.085),SKIN,"head","sphere")
part("Left cheek contour",(-0.105,-0.095,2.025),(0.075,0.075,0.075),SKIN,"head","sphere")
part("Right cheek contour",(0.105,-0.095,2.025),(0.075,0.075,0.075),SKIN,"head","sphere")
part("Hair crown",(0,0.015,2.205),(0.31,0.255,0.145),HAIR,"head","sphere")
part("Hair front swept lock",(0.055,-0.116,2.165),(0.17,0.045,0.055),HAIR,"head","sphere")
part("Hair fringe left",(-0.105,-0.105,2.145),(0.105,0.05,0.075),HAIR,"head","sphere")
part("Hair fringe right",(0.155,-0.075,2.16),(0.075,0.05,0.065),HAIR,"head","sphere")
part("Rear hair volume",(0,0.105,2.115),(0.275,0.17,0.19),HAIR,"head","sphere")
# Readable friendly human facial landmarks for the first proportion pass.
for side,sign in (("L",1),("R",-1)):
    part("Ear "+side,(0.145*sign,-0.005,2.045),(0.055,0.075,0.105),SKIN,"head","sphere")
    part("Eye socket "+side,(0.076*sign,-0.122,2.075),(0.052,0.018,0.036),GRAPHITE,"head","sphere")
    part("Eye "+side,(0.076*sign,-0.137,2.075),(0.038,0.012,0.026),SILVER,"head","sphere")
    part("Iris "+side,(0.076*sign,-0.146,2.075),(0.016,0.008,0.018),CYAN,"head","sphere")
    part("Pupil "+side,(0.076*sign,-0.152,2.075),(0.007,0.004,0.010),GRAPHITE,"head","sphere")
    part("Eyebrow "+side,(0.076*sign,-0.132,2.119),(0.064,0.012,0.010),HAIR,"head")
    part("Hair temple "+side,(0.137*sign,-0.018,2.145),(0.045,0.19,0.13),HAIR,"head","sphere")
part("Nose bridge",(0,-0.139,2.035),(0.045,0.045,0.075),SKIN,"head","sphere")
part("Nose tip",(0,-0.159,2.012),(0.046,0.035,0.032),SKIN,"head","sphere")
part("Left nostril",(-0.022,-0.171,2.002),(0.012,0.008,0.008),SKIN,"head","sphere")
part("Right nostril",(0.022,-0.171,2.002),(0.012,0.008,0.008),SKIN,"head","sphere")
mouth=part("Mouth",(0,-0.153,1.985),(0.085,0.014,0.012),GRAPHITE,"head")
mouth_basis=mouth.shape_key_add(name="Basis")
mouth_open=mouth.shape_key_add(name="MouthOpen")
mouth_smile=mouth.shape_key_add(name="MouthSmile")
for index, vertex in enumerate(mouth_basis.data):
    x,y,z=vertex.co
    if z < 0:
        mouth_open.data[index].co.z -= 0.025
    if abs(x) > 0.02:
        mouth_smile.data[index].co.z += 0.010
part("Smile left corner",(-0.047,-0.151,1.99),(0.018,0.012,0.014),SKIN,"head","sphere")
part("Smile right corner",(0.047,-0.151,1.99),(0.018,0.012,0.014),SKIN,"head","sphere")
part("Upper lip",(0,-0.158,1.994),(0.048,0.009,0.009),SKIN,"head","sphere")
part("Lower lip",(0,-0.158,1.976),(0.043,0.009,0.009),SKIN,"head","sphere")
for side,sign in (("L",1),("R",-1)):
    x=0.43*sign
    part("Shoulder "+side,(x,0,1.68),(0.24,0.29,0.21),SILVER,"upper_arm."+side,"sphere")
    part("Shoulder outer armor "+side,(0.47*sign,-0.04,1.70),(0.20,0.22,0.15),GRAPHITE,"upper_arm."+side,"sphere")
    part("Shoulder cyan marker "+side,(0.47*sign,-0.166,1.70),(0.11,0.018,0.025),CYAN,"upper_arm."+side)
    part("Upper arm "+side,(0.55*sign,0,1.43),(0.19,0.20,0.39),GRAPHITE,"upper_arm."+side)
    part("Elbow "+side,(0.65*sign,0,1.43),(0.15,0.17,0.15),GOLD,"forearm."+side,"sphere")
    part("Elbow pivot cap "+side,(0.65*sign,-0.095,1.43),(0.075,0.035,0.075),SILVER,"forearm."+side,"sphere")
    part("Forearm "+side,(0.76*sign,0,1.22),(0.18,0.20,0.34),SILVER,"forearm."+side)
    part("Forearm graphite inset "+side,(0.76*sign,-0.105,1.22),(0.095,0.025,0.25),GRAPHITE,"forearm."+side)
    part("Forearm upper cuff "+side,(0.76*sign,-0.012,1.36),(0.205,0.22,0.075),GRAPHITE,"forearm."+side,"sphere")
    part("Forearm wrist cuff "+side,(0.81*sign,-0.012,1.085),(0.19,0.21,0.065),GOLD,"hand."+side,"sphere")
    part("Hand "+side,(0.84*sign,0,1.05),(0.16,0.15,0.18),GRAPHITE,"hand."+side,"sphere")
    part("Thigh "+side,(0.14*sign,0,0.78),(0.22,0.25,0.40),GRAPHITE,"thigh."+side)
    part("Hip pivot cover "+side,(0.14*sign,-0.145,0.98),(0.12,0.035,0.12),SILVER,"thigh."+side,"sphere")
    part("Knee "+side,(0.15*sign,-0.02,0.56),(0.23,0.27,0.16),SILVER,"shin."+side,"sphere")
    part("Knee pivot core "+side,(0.15*sign,-0.155,0.56),(0.105,0.035,0.105),GOLD,"shin."+side,"sphere")
    part("Knee cyan inset "+side,(0.15*sign,-0.159,0.56),(0.075,0.018,0.025),CYAN,"shin."+side)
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
# Bilateral articulation regression clips: shoulder, elbow, wrist, hip, knee and ankle.
# These clips prove that each exported joint rotates in Godot on both sides.
JOINT_TESTS = [
    ("Shoulder", "upper_arm", "z", 0.45),
    ("Elbow", "forearm", "z", 0.65),
    ("Wrist", "hand", "z", 0.32),
    ("Hip", "thigh", "x", 0.32),
    ("Knee", "shin", "x", 0.48),
    ("Ankle", "foot", "x", 0.30),
]
for joint_label, bone_prefix, axis, angle in JOINT_TESTS:
    for side in ("L", "R"):
        rotation = [0.0, 0.0, 0.0]
        rotation["xyz".index(axis)] = angle
        neutral = (0.0, 0.0, 0.0)
        pose = tuple(rotation)
        key_action("JARVIS_" + joint_label + "_" + side + "_Bend_Test", [
            (1, {bone_prefix + "." + side: neutral}),
            (12, {bone_prefix + "." + side: pose}),
            (24, {bone_prefix + "." + side: neutral}),
        ])

# Shape-key animation lives on each mesh's own Key datablock.
# Give face and mouth distinct actions: Blender cannot share one active action
# across two independent Key datablocks without the later assignment replacing
# the earlier one.
def key_shape_action(key_data, name, frames):
    key_data.animation_data_create()
    action=bpy.data.actions.new(name)
    key_data.animation_data.action=action
    for frame, values in frames:
        bpy.context.scene.frame_set(frame)
        for key_name, value in values.items():
            key_block=key_data.key_blocks[key_name]
            key_block.value=value
            key_block.keyframe_insert(data_path="value",frame=frame,group="Facial expression")
    action.use_fake_user=True
    # glTF's ACTIONS mode exports active actions and NLA-stashed actions.
    # A Key datablock is not an Object, so merely assigning its active Action
    # does not make that facial clip discoverable by the exporter. Stash every
    # shape-key Action on its own NLA track, then clear the active slot.
    track=key_data.animation_data.nla_tracks.new()
    track.name=name
    strip=track.strips.new(name, int(action.frame_range[0]), action)
    strip.name=name
    strip.blend_type='REPLACE'
    strip.influence=1.0
    key_data.animation_data.action=None
    return action

face_keys=face.data.shape_keys
mouth_keys=mouth.data.shape_keys
key_shape_action(face_keys,"JARVIS_Face_Neutral",[
    (1,{"FaceSmile":0.0,"FaceJawOpen":0.0}),
    (12,{"FaceSmile":0.01,"FaceJawOpen":0.0}),
    (24,{"FaceSmile":0.0,"FaceJawOpen":0.0}),
])
key_shape_action(face_keys,"JARVIS_Face_Smile",[
    (1,{"FaceSmile":0.0}),
    (12,{"FaceSmile":0.8}),
    (24,{"FaceSmile":0.0}),
])
key_shape_action(face_keys,"JARVIS_Face_SpeechOpen",[
    (1,{"FaceJawOpen":0.0}),
    (8,{"FaceJawOpen":0.85}),
    (16,{"FaceJawOpen":0.0}),
])
key_shape_action(mouth_keys,"JARVIS_Mouth_Neutral",[
    (1,{"MouthSmile":0.0,"MouthOpen":0.0}),
    (12,{"MouthSmile":0.01,"MouthOpen":0.0}),
    (24,{"MouthSmile":0.0,"MouthOpen":0.0}),
])
key_shape_action(mouth_keys,"JARVIS_Mouth_Smile",[
    (1,{"MouthSmile":0.0}),
    (12,{"MouthSmile":0.75}),
    (24,{"MouthSmile":0.0}),
])
key_shape_action(mouth_keys,"JARVIS_Mouth_SpeechOpen",[
    (1,{"MouthOpen":0.0}),
    (8,{"MouthOpen":1.0}),
    (16,{"MouthOpen":0.0}),
])

# Keep the armature active and save a native editable scene.
bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active=arm
bpy.context.scene.frame_start=1; bpy.context.scene.frame_end=48
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath("jarvis_blockout.blend"))
# Export the editable blockout with both named actions for Godot import testing.
bpy.ops.export_scene.gltf(filepath=os.path.abspath("jarvis_blockout.glb"), export_format="GLB", export_animations=True, export_animation_mode="ACTIONS")
print("JARVIS_BLOCKOUT_CREATED: editable scene, provisional rig, idle and greeting actions, GLB export")
