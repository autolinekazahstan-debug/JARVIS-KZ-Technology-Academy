extends Node3D
class_name JarvisEonModel

## First native Godot model pass for the approved non-humanoid JARVIS EON silhouette.
## Y is up; the glossy face and cyan eyes point toward -Z.

var pearl: StandardMaterial3D
var obsidian: StandardMaterial3D
var gold: StandardMaterial3D
var cyan: StandardMaterial3D
var dark: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_character()

func _create_materials() -> void:
	pearl = StandardMaterial3D.new()
	pearl.albedo_color = Color(0.91, 0.94, 0.98)
	pearl.metallic = 0.18
	pearl.roughness = 0.23
	pearl.clearcoat_enabled = true
	pearl.clearcoat = 0.35

	obsidian = StandardMaterial3D.new()
	obsidian.albedo_color = Color(0.008, 0.016, 0.027)
	obsidian.metallic = 0.52
	obsidian.roughness = 0.11
	obsidian.clearcoat_enabled = true
	obsidian.clearcoat = 1.0

	gold = StandardMaterial3D.new()
	gold.albedo_color = Color(0.82, 0.53, 0.16)
	gold.metallic = 0.78
	gold.roughness = 0.22

	cyan = StandardMaterial3D.new()
	cyan.albedo_color = Color(0.05, 0.78, 1.0)
	cyan.emission_enabled = true
	cyan.emission = Color(0.025, 0.62, 1.0)
	cyan.emission_energy_multiplier = 2.2
	cyan.metallic = 0.12
	cyan.roughness = 0.16

	dark = StandardMaterial3D.new()
	dark.albedo_color = Color(0.045, 0.075, 0.11)
	dark.metallic = 0.4
	dark.roughness = 0.28

func _build_character() -> void:
	# New direction: an elegant, seamless floating probe silhouette inspired by
	# the broad design language of a classic white sci-fi companion robot.
	# Avoid the previous long torso and oversized wing-like side panels.
	_ellipsoid("Single seamless pearl egg pod", Vector3(0, 0.0, 0.0), Vector3(0.69, 1.02, 0.47), pearl)

	# Softly integrated upper head volume; it overlaps the pod to avoid a neck seam.
	_ellipsoid("Rounded upper head shell", Vector3(0, 0.52, -0.015), Vector3(0.70, 0.54, 0.48), pearl)
	_ellipsoid("Obsidian oval face display", Vector3(0, 0.56, -0.425), Vector3(0.57, 0.345, 0.085), obsidian)

	# Two bright blue horizontal oval eyes with subtle luminous scan lines.
	for side in [-1.0, 1.0]:
		_ellipsoid("Blue luminous eye", Vector3(side * 0.205, 0.57, -0.511), Vector3(0.145, 0.092, 0.018), cyan)
		for line_index in range(3):
			var y := 0.535 + float(line_index) * 0.032
			_tube("Eye scan line", PackedVector3Array([
				Vector3(side * 0.205 - 0.095, y, -0.531),
				Vector3(side * 0.205 + 0.095, y, -0.531)
			]), 0.004, cyan)

	# Small floating side flippers, close to the body and gently tapered.
	for side in [-1.0, 1.0]:
		var arm := _ellipsoid("Floating pearl side flipper", Vector3(side * 0.70, -0.12, 0.015), Vector3(0.16, 0.39, 0.13), pearl)
		arm.rotation.z = side * -0.18
		_ellipsoid("Gold arm pivot", Vector3(side * 0.59, 0.12, -0.025), Vector3(0.075, 0.10, 0.085), gold)

	# Fine Kazakh ornament inlays: paired қошқар мүйіз curls on the upper chest.
	# The gold details are restrained and follow the curvature rather than covering it.
	var chest_left := PackedVector3Array([
		Vector3(-0.30, -0.02, -0.402),
		Vector3(-0.22, 0.02, -0.438),
		Vector3(-0.13, 0.00, -0.451),
		Vector3(-0.10, -0.07, -0.451),
		Vector3(-0.15, -0.12, -0.445),
		Vector3(-0.23, -0.10, -0.423),
		Vector3(-0.24, -0.04, -0.421)
	])
	var chest_right := PackedVector3Array()
	for point in chest_left:
		chest_right.append(Vector3(-point.x, point.y, point.z))
	_tube("Kazakh ram horn chest ornament left", chest_left, 0.012, gold)
	_tube("Kazakh ram horn chest ornament right", chest_right, 0.012, gold)

	# A thin gold collar and small central emblem, not a bulky mechanical neck.
	var collar := PackedVector3Array()
	for index in range(33):
		var angle := TAU * float(index) / 32.0
		collar.append(Vector3(0.32 * cos(angle), 0.28, -0.32 + 0.035 * cos(angle)))
	_tube("Fine gold collar inlay", collar, 0.009, gold)
	_ellipsoid("Gold central emblem", Vector3(0, -0.22, -0.447), Vector3(0.055, 0.055, 0.014), gold)

	var mark := Label3D.new()
	mark.name = "JARVIS KZ mark"
	mark.text = "JARVIS KZ"
	mark.font_size = 22
	mark.pixel_size = 0.0016
	mark.modulate = Color(0.9, 0.67, 0.28)
	mark.outline_size = 2
	mark.position = Vector3(0, -0.43, -0.435)
	add_child(mark)

	# Underbody levitation glow; no wheels, legs or visible propulsion hardware.
	_ellipsoid("Dark hover shadow core", Vector3(0, -0.92, 0.02), Vector3(0.25, 0.055, 0.18), dark)
	_ellipsoid("Cyan hover glow", Vector3(0, -0.985, 0.02), Vector3(0.18, 0.025, 0.13), cyan)

func _ellipsoid(node_name: String, position: Vector3, radii: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 40
	sphere.rings = 24
	instance.mesh = sphere
	instance.scale = radii
	instance.position = position
	instance.material_override = material
	add_child(instance)
	return instance

func _tube(node_name: String, points: PackedVector3Array, radius: float, material: Material) -> void:
	if points.size() < 2:
		return
	var rings: Array[PackedVector3Array] = []
	const SIDES := 8
	for index in range(points.size()):
		var tangent := points[mini(index + 1, points.size() - 1)] - points[maxi(index - 1, 0)]
		if tangent.length_squared() < 0.000001:
			continue
		tangent = tangent.normalized()
		var reference := Vector3.UP
		if absf(reference.dot(tangent)) > 0.9:
			reference = Vector3.RIGHT
		var axis_u := tangent.cross(reference).normalized()
		var axis_v := tangent.cross(axis_u).normalized()
		var ring := PackedVector3Array()
		for side_index in range(SIDES):
			var angle := TAU * float(side_index) / float(SIDES)
			ring.append(points[index] + radius * (cos(angle) * axis_u + sin(angle) * axis_v))
		rings.append(ring)
	if rings.size() < 2:
		return
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring_index in range(rings.size() - 1):
		for side_index in range(SIDES):
			var next_side := (side_index + 1) % SIDES
			var a := rings[ring_index][side_index]
			var b := rings[ring_index][next_side]
			var c := rings[ring_index + 1][next_side]
			var d := rings[ring_index + 1][side_index]
			surface.add_vertex(a)
			surface.add_vertex(b)
			surface.add_vertex(c)
			surface.add_vertex(a)
			surface.add_vertex(c)
			surface.add_vertex(d)
	surface.index()
	surface.generate_normals()
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = surface.commit()
	instance.material_override = material
	add_child(instance)
