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
	# Main elongated body and broad oval head.
	_ellipsoid("Elongated pearl body", Vector3(0, -0.43, 0.015), Vector3(0.42, 0.65, 0.33), pearl)
	_ellipsoid("Large oval pearl head", Vector3(0, 0.57, 0.0), Vector3(0.72, 0.56, 0.47), pearl)
	_ellipsoid("Glossy black face panel", Vector3(0, 0.57, -0.405), Vector3(0.625, 0.385, 0.105), obsidian)

	# Two cyan crescent eyes, not round dots.
	for side in [-1.0, 1.0]:
		var eye_points := PackedVector3Array()
		for index in range(25):
			var t := lerpf(-1.12, 1.12, float(index) / 24.0)
			eye_points.append(Vector3(side * 0.245 + 0.115 * sin(t), 0.59 + 0.125 * cos(t), -0.514))
		_tube("Cyan crescent eye", eye_points, 0.026, cyan)

	# White swept side fins are structural side panels, not arms.
	for side in [-1.0, 1.0]:
		var fin := _ellipsoid("Long swept pearl side fin", Vector3(side * 0.91, -0.29, 0.015), Vector3(0.77, 0.135, 0.145), pearl)
		fin.rotation.z = side * -0.055
		_ellipsoid("Gold fin hinge", Vector3(side * 0.39, -0.20, -0.055), Vector3(0.065, 0.105, 0.075), gold)

		# Kazakh ram-horn inspired gold ornament on each side panel.
		var ornament := PackedVector3Array()
		for index in range(37):
			var t := float(index) / 36.0 * TAU * 1.35
			var radius := 0.018 + 0.014 * float(index) / 36.0
			ornament.append(Vector3(side * (0.82 + radius * cos(t)), -0.27 + radius * 2.1 * sin(t), -0.145))
		_tube("Gold ram-horn ornament", ornament, 0.012, gold)
		var inlay := PackedVector3Array([
			Vector3(side * 0.52, -0.18, -0.12),
			Vector3(side * 0.76, -0.16, -0.13),
			Vector3(side * 1.04, -0.13, -0.115),
			Vector3(side * 1.28, -0.105, -0.085)
		])
		_tube("Gold side inlay", inlay, 0.009, gold)

	# Neck collar and lower hover propulsion.
	_ellipsoid("Gold neck accent", Vector3(0, 0.015, 0.0), Vector3(0.29, 0.105, 0.27), gold)
	_ellipsoid("Dark hover core", Vector3(0, -0.96, 0.015), Vector3(0.255, 0.12, 0.22), dark)
	_ellipsoid("Cyan hover emitter", Vector3(0, -1.055, 0.015), Vector3(0.17, 0.035, 0.15), cyan)

	# Small gold chest ornament and JARVIS KZ mark.
	var chest_arc := PackedVector3Array()
	for index in range(25):
		var t := PI * float(index) / 24.0
		chest_arc.append(Vector3(0.12 * cos(t), -0.19 + 0.065 * sin(t), -0.315))
	_tube("Gold chest emblem", chest_arc, 0.012, gold)
	_tube("Gold chest left curl", PackedVector3Array([Vector3(-0.12, -0.19, -0.316), Vector3(-0.17, -0.16, -0.316), Vector3(-0.17, -0.11, -0.316), Vector3(-0.12, -0.085, -0.316)]), 0.01, gold)
	_tube("Gold chest right curl", PackedVector3Array([Vector3(0.12, -0.19, -0.316), Vector3(0.17, -0.16, -0.316), Vector3(0.17, -0.11, -0.316), Vector3(0.12, -0.085, -0.316)]), 0.01, gold)

	var mark := Label3D.new()
	mark.name = "JARVIS KZ mark"
	mark.text = "JARVIS KZ"
	mark.font_size = 28
	mark.pixel_size = 0.0018
	mark.modulate = Color(0.9, 0.67, 0.28)
	mark.outline_size = 3
	mark.position = Vector3(0, -0.49, -0.326)
	add_child(mark)

	# Thin floating halo, separated from the body.
	var halo := MeshInstance3D.new()
	halo.name = "Gold hover halo"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.285
	torus.outer_radius = 0.315
	torus.rings = 48
	torus.ring_segments = 12
	halo.mesh = torus
	halo.material_override = gold
	halo.position = Vector3(0, -1.19, 0.02)
	add_child(halo)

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
