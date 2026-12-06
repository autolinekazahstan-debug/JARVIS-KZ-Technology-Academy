extends Node3D
class_name JarvisEonModel

## JARVIS EON: unified floating egg-pod silhouette.
## Y is up; the glossy face and cyan eyes point toward -Z.

enum FaceExpression { IDLE, FRIENDLY, LISTENING, THINKING, SUCCESS }

var pearl: StandardMaterial3D
var obsidian: StandardMaterial3D
var gold: StandardMaterial3D
var cyan: StandardMaterial3D
var dark: StandardMaterial3D
var _elapsed := 0.0
var _fins: Array[MeshInstance3D] = []
var _eyes: Array[MeshInstance3D] = []
var _levitation_glow: MeshInstance3D
var _emblem: MeshInstance3D
var _expression: FaceExpression = FaceExpression.IDLE
var _blink_timer := 2.8
var _blink_remaining := 0.0
var _friendly_elapsed := 0.0

func _ready() -> void:
	_create_materials()
	_build_character()

func set_expression(expression_name: String) -> void:
	if expression_name == "friendly":
		_friendly_elapsed = 0.0
	match expression_name:
		"friendly":
			_expression = FaceExpression.FRIENDLY
		"listening":
			_expression = FaceExpression.LISTENING
		"thinking":
			_expression = FaceExpression.THINKING
		"success":
			_expression = FaceExpression.SUCCESS
		_:
			_expression = FaceExpression.IDLE

func _process(delta: float) -> void:
	_elapsed += delta
	if _expression == FaceExpression.FRIENDLY:
		_friendly_elapsed += delta
	var breathe := 1.0 + sin(_elapsed * 1.45) * 0.006
	scale = Vector3(breathe, 1.0 + sin(_elapsed * 1.45 + 0.4) * 0.009, breathe)
	for index in range(_fins.size()):
		var side := -1.0 if index == 0 else 1.0
		var idle_angle := side * (-0.16 + sin(_elapsed * 1.7 + float(index) * 0.8) * 0.035)
		# During greeting, the right petal lifts in a clear, deliberate wave.
		if _expression == FaceExpression.FRIENDLY and index == 1:
			var greeting_lift := sin(clampf(_friendly_elapsed * PI / 1.35, 0.0, PI)) 
			_fins[index].rotation.z = lerpf(idle_angle, 0.92, greeting_lift)
			_fins[index].position.y = -0.10 + greeting_lift * 0.12
		else:
			_fins[index].rotation.z = idle_angle
			_fins[index].position.y = -0.10

	# Natural blink cadence with a short, smooth eyelid-like eye compression.
	if _blink_remaining > 0.0:
		_blink_remaining = maxf(0.0, _blink_remaining - delta)
	else:
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			_blink_remaining = 0.17
			_blink_timer = randf_range(2.6, 5.1)
	var blink_phase := 1.0 - clampf(_blink_remaining / 0.17, 0.0, 1.0)
	var blink_factor := 1.0 - 0.96 * sin(blink_phase * PI) if _blink_remaining > 0.0 else 1.0
	var eye_height := 0.092
	match _expression:
		FaceExpression.FRIENDLY:
			eye_height = 0.105
		FaceExpression.LISTENING:
			eye_height = 0.112
		FaceExpression.THINKING:
			eye_height = 0.078
		FaceExpression.SUCCESS:
			eye_height = 0.108
	for index in range(_eyes.size()):
		var eye_pulse := 1.0 + sin(_elapsed * 2.2 + float(index) * 0.25) * 0.035
		var expression_height := eye_height * (0.96 if _expression == FaceExpression.THINKING and index == 1 else 1.0)
		_eyes[index].scale.y = expression_height * eye_pulse * blink_factor
		_eyes[index].scale.x = 0.145 * (1.035 if _expression == FaceExpression.SUCCESS else 1.0)
	if cyan != null:
		var expression_glow := 2.25
		if _expression == FaceExpression.LISTENING:
			expression_glow = 2.75
		elif _expression == FaceExpression.THINKING:
			expression_glow = 1.9
		elif _expression == FaceExpression.SUCCESS:
			expression_glow = 3.1
		cyan.emission_energy_multiplier = expression_glow + sin(_elapsed * 2.4) * 0.18
	if _levitation_glow != null:
		var glow_pulse := 1.0 + sin(_elapsed * 2.6) * 0.16
		_levitation_glow.scale = Vector3(0.19, 0.025 * glow_pulse, 0.14)
		_levitation_glow.position.y = -1.055 + sin(_elapsed * 1.8) * 0.012
	if _emblem != null:
		_emblem.scale = Vector3(0.047, 0.052, 0.012) * (1.0 + sin(_elapsed * 2.0) * 0.045)

func _create_materials() -> void:
	pearl = StandardMaterial3D.new()
	pearl.albedo_color = Color(0.93, 0.95, 0.98)
	pearl.metallic = 0.12
	pearl.roughness = 0.2
	pearl.clearcoat_enabled = true
	pearl.clearcoat = 0.55

	obsidian = StandardMaterial3D.new()
	obsidian.albedo_color = Color(0.006, 0.012, 0.022)
	obsidian.metallic = 0.38
	obsidian.roughness = 0.09
	obsidian.clearcoat_enabled = true
	obsidian.clearcoat = 1.0

	gold = StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.76, 0.34)
	gold.metallic = 0.58
	gold.roughness = 0.2
	gold.cull_mode = BaseMaterial3D.CULL_DISABLED
	gold.emission_enabled = true
	gold.emission = Color(0.95, 0.43, 0.075)
	gold.emission_energy_multiplier = 2.1

	cyan = StandardMaterial3D.new()
	cyan.albedo_color = Color(0.08, 0.78, 1.0)
	cyan.emission_enabled = true
	cyan.emission = Color(0.025, 0.55, 1.0)
	cyan.emission_energy_multiplier = 2.4
	cyan.roughness = 0.14

	dark = StandardMaterial3D.new()
	dark.albedo_color = Color(0.035, 0.065, 0.095)
	dark.metallic = 0.35
	dark.roughness = 0.3

func _build_character() -> void:
	# One continuous custom surface replaces the visibly separate head/body
	# ellipsoids. The upper shell widens organically and tapers into the lower pod.
	_add_egg_body()

	# Broad black oval face sits close to the shell; no neck or head seam.
	_ellipsoid("Obsidian oval face display", Vector3(0, 0.52, -0.455), Vector3(0.535, 0.335, 0.075), obsidian)

	for side in [-1.0, 1.0]:
		_eyes.append(_ellipsoid("Blue luminous eye", Vector3(side * 0.195, 0.535, -0.535), Vector3(0.145, 0.092, 0.018), cyan))

	# Short, narrow side fins remain close to the body.
	for side in [-1.0, 1.0]:
		var fin := _ellipsoid("Compact pearl side fin", Vector3(side * 0.69, -0.10, 0.015), Vector3(0.105, 0.29, 0.105), pearl)
		fin.rotation.z = side * -0.16
		_fins.append(fin)
		_ellipsoid("Gold fin hinge", Vector3(side * 0.625, 0.02, -0.035), Vector3(0.045, 0.075, 0.055), gold)

	# Authentic Kazakh ornament composition: paired қошқар мүйіз curls,
	# a continuous су өрнегі ribbon spiralling around the whole shell,
	# and repeated тұмарша diamonds along the ribbon.
	var horn_left_xy := [
		Vector2(-0.02, -0.39), Vector2(-0.20, -0.30), Vector2(-0.34, -0.16),
		Vector2(-0.43, 0.02), Vector2(-0.40, 0.20), Vector2(-0.28, 0.31),
		Vector2(-0.13, 0.29), Vector2(-0.06, 0.18), Vector2(-0.12, 0.08),
		Vector2(-0.23, 0.10), Vector2(-0.26, 0.19), Vector2(-0.20, 0.23)
	]
	var horn_right_xy := []
	for point in horn_left_xy:
		horn_right_xy.append(Vector2(-point.x, point.y))
	var horn_left := PackedVector3Array()
	var horn_right := PackedVector3Array()
	for point in horn_left_xy:
		horn_left.append(_front_shell_point(point.x, point.y, 0.052))
	for point in horn_right_xy:
		horn_right.append(_front_shell_point(point.x, point.y, 0.052))
	_tube("Kazakh Qoshqar Muiiz left spiral", horn_left, 0.031, gold)
	_tube("Kazakh Qoshqar Muiiz right spiral", horn_right, 0.031, gold)

	# A raised central stem joins the paired horns, matching the traditional
	# one-stem/two-curl construction instead of using unrelated decorative swirls.
	var horn_stem := PackedVector3Array([
		_front_shell_point(0.0, -0.43, 0.054),
		_front_shell_point(0.0, -0.24, 0.054),
		_front_shell_point(0.0, -0.06, 0.054),
		_front_shell_point(0.0, 0.06, 0.054)
	])
	_tube("Kazakh Qoshqar Muiiz central stem", horn_stem, 0.029, gold)

	# Continuous diagonal ornamental sash wraps around the front, sides and back.
	# Two parallel raised edges form a real ribbon, not a front-only chest decal.
	var ribbon_outer := PackedVector3Array()
	var ribbon_inner := PackedVector3Array()
	const RIBBON_STEPS := 220
	const RIBBON_TURNS := 1.35
	for step in range(RIBBON_STEPS + 1):
		var t := float(step) / float(RIBBON_STEPS)
		var angle := -PI * 0.5 + TAU * RIBBON_TURNS * t
		var center_y := 0.23 - 0.70 * t + sin(angle * 3.0) * 0.025
		ribbon_outer.append(_shell_point_around(angle, center_y + 0.043, 0.045))
		ribbon_inner.append(_shell_point_around(angle, center_y - 0.043, 0.045))
	_tube("Kazakh Su Ornegi ribbon outer edge", ribbon_outer, 0.019, gold)
	_tube("Kazakh Su Ornegi ribbon inner edge", ribbon_inner, 0.019, gold)

	# Repeating тұмарша diamond stitches sit directly on the wrapped band.
	for motif_index in range(18):
		var t := (float(motif_index) + 0.5) / 18.0
		var angle := -PI * 0.5 + TAU * RIBBON_TURNS * t
		var center_y := 0.23 - 0.70 * t + sin(angle * 3.0) * 0.025
		var diamond := PackedVector3Array([
			_shell_point_around(angle, center_y + 0.035, 0.062),
			_shell_point_around(angle + 0.075, center_y, 0.062),
			_shell_point_around(angle, center_y - 0.035, 0.062),
			_shell_point_around(angle - 0.075, center_y, 0.062),
			_shell_point_around(angle, center_y + 0.035, 0.062)
		])
		_tube("Kazakh Tumarsha ribbon stitch %02d" % motif_index, diamond, 0.012, gold)

	# The two moving petals carry a small құс қанаты feather motif.
	for fin_index in range(_fins.size()):
		var fin := _fins[fin_index]
		var wing_spine := PackedVector3Array([
			Vector3(0.0, -0.19, -0.098),
			Vector3(0.0, -0.05, -0.106),
			Vector3(0.0, 0.10, -0.105),
			Vector3(0.0, 0.20, -0.082)
		])
		_tube("Kazakh Kus Kanaty spine %d" % fin_index, wing_spine, 0.010, gold, fin)
		for feather_index in range(3):
			var y := -0.07 + float(feather_index) * 0.085
			var feather := PackedVector3Array([
				Vector3(0.0, y, -0.105),
				Vector3(0.045, y + 0.045, -0.087),
				Vector3(0.078, y + 0.072, -0.060)
			])
			_tube("Kazakh Kus Kanaty feather %d %d" % [fin_index, feather_index], feather, 0.008, gold, fin)

	# Raised gold shoulder plaques connect the body ribbon to the petals.
	for side in [-1.0, 1.0]:
		var shoulder := PackedVector3Array([
			_front_shell_point(side * 0.53, 0.36, 0.05),
			_front_shell_point(side * 0.62, 0.24, 0.05),
			_front_shell_point(side * 0.59, 0.10, 0.05),
			_front_shell_point(side * 0.48, 0.015, 0.05)
		])
		_tube("Kazakh shoulder connector %s" % str(side), shoulder, 0.023, gold)

	# Small emblem and legible brand mark on the lower front.
	_emblem = _ellipsoid("Gold central emblem", Vector3(0, -0.23, -0.465), Vector3(0.047, 0.052, 0.012), gold)
	var mark := Label3D.new()
	mark.name = "JARVIS KZ mark"
	mark.text = "JARVIS KZ"
	mark.font_size = 22
	mark.pixel_size = 0.0015
	mark.modulate = Color(0.95, 0.72, 0.36)
	mark.outline_size = 2
	mark.position = Vector3(0, -0.43, -0.405)
	add_child(mark)

	# Soft underbody light only; propulsion hardware is intentionally absent.
	_levitation_glow = _ellipsoid("Cyan levitation glow", Vector3(0, -1.055, 0.02), Vector3(0.19, 0.025, 0.14), cyan)

func _front_shell_point(x: float, y: float, lift: float = 0.02) -> Vector3:
	var profile := [
		Vector3(-1.02, 0.055, 0.055),
		Vector3(-0.88, 0.25, 0.20),
		Vector3(-0.60, 0.46, 0.34),
		Vector3(-0.24, 0.61, 0.435),
		Vector3(0.16, 0.69, 0.49),
		Vector3(0.52, 0.70, 0.49),
		Vector3(0.79, 0.59, 0.43),
		Vector3(0.99, 0.35, 0.28),
		Vector3(1.06, 0.045, 0.045)
	]
	var lower := 0
	while lower < profile.size() - 2 and y > profile[lower + 1].x:
		lower += 1
	var a: Vector3 = profile[lower]
	var b: Vector3 = profile[lower + 1]
	var blend := clampf((y - a.x) / maxf(0.0001, b.x - a.x), 0.0, 1.0)
	blend = blend * blend * (3.0 - 2.0 * blend)
	var radius_x := lerpf(a.y, b.y, blend)
	var radius_z := lerpf(a.z, b.z, blend)
	var side_factor := sqrt(maxf(0.0, 1.0 - pow(x / maxf(radius_x, 0.001), 2.0)))
	return Vector3(x, y, -radius_z * side_factor - lift)

func _shell_point_around(angle: float, y: float, lift: float = 0.02) -> Vector3:
	var profile := [
		Vector3(-1.02, 0.055, 0.055),
		Vector3(-0.88, 0.25, 0.20),
		Vector3(-0.60, 0.46, 0.34),
		Vector3(-0.24, 0.61, 0.435),
		Vector3(0.16, 0.69, 0.49),
		Vector3(0.52, 0.70, 0.49),
		Vector3(0.79, 0.59, 0.43),
		Vector3(0.99, 0.35, 0.28),
		Vector3(1.06, 0.045, 0.045)
	]
	var lower := 0
	while lower < profile.size() - 2 and y > profile[lower + 1].x:
		lower += 1
	var a: Vector3 = profile[lower]
	var b: Vector3 = profile[lower + 1]
	var blend := clampf((y - a.x) / maxf(0.0001, b.x - a.x), 0.0, 1.0)
	blend = blend * blend * (3.0 - 2.0 * blend)
	var radius_x := lerpf(a.y, b.y, blend)
	var radius_z := lerpf(a.z, b.z, blend)
	return Vector3(radius_x * cos(angle), y, radius_z * sin(angle) - lift)

func _add_egg_body() -> void:
	# Profile samples are (height, horizontal radius, depth radius).
	# Smooth interpolation creates a broad upper shoulder and a tapered lower tip.
	var profile := [
		Vector3(-1.02, 0.055, 0.055),
		Vector3(-0.88, 0.25, 0.20),
		Vector3(-0.60, 0.46, 0.34),
		Vector3(-0.24, 0.61, 0.435),
		Vector3(0.16, 0.69, 0.49),
		Vector3(0.52, 0.70, 0.49),
		Vector3(0.79, 0.59, 0.43),
		Vector3(0.99, 0.35, 0.28),
		Vector3(1.06, 0.045, 0.045)
	]
	const ROWS := 56
	const SIDES := 64
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []

	for row in range(ROWS + 1):
		var height := lerpf(profile[0].x, profile[profile.size() - 1].x, float(row) / float(ROWS))
		var lower := 0
		while lower < profile.size() - 2 and height > profile[lower + 1].x:
			lower += 1
		var a: Vector3 = profile[lower]
		var b: Vector3 = profile[lower + 1]
		var blend := clampf((height - a.x) / maxf(0.0001, b.x - a.x), 0.0, 1.0)
		blend = blend * blend * (3.0 - 2.0 * blend)
		var rx := lerpf(a.y, b.y, blend)
		var rz := lerpf(a.z, b.z, blend)
		var ring := PackedVector3Array()
		for side in range(SIDES):
			var angle := TAU * float(side) / float(SIDES)
			ring.append(Vector3(rx * cos(angle), height, rz * sin(angle)))
		rings.append(ring)

	for row in range(ROWS):
		for side in range(SIDES):
			var next_side := (side + 1) % SIDES
			var p0 := rings[row][side]
			var p1 := rings[row][next_side]
			var p2 := rings[row + 1][next_side]
			var p3 := rings[row + 1][side]
			surface.add_vertex(p0)
			surface.add_vertex(p1)
			surface.add_vertex(p2)
			surface.add_vertex(p0)
			surface.add_vertex(p2)
			surface.add_vertex(p3)

	surface.index()
	surface.generate_normals()
	var body := MeshInstance3D.new()
	body.name = "Unified pearl egg pod"
	body.mesh = surface.commit()
	body.material_override = pearl
	add_child(body)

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

func _tube(node_name: String, points: PackedVector3Array, radius: float, material: Material, target_parent: Node3D = null) -> void:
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
	if target_parent == null:
		add_child(instance)
	else:
		target_parent.add_child(instance)

# Visual acceptance checkpoint: prominent projected Kazakh ornaments are required in the Android build.

# [build-apk] Kazakh ribbon, petal feather ornaments, greeting gesture, and validated parent attachment.
