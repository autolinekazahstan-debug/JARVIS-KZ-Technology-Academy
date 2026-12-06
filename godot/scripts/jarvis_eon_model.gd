extends Node3D
class_name NeonModel

## NEON: separate pearl head and tapered floating torso silhouette.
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
			# Lift, give two small friendly waves, then settle.
			var greeting_t := clampf(_friendly_elapsed / 1.9, 0.0, 1.0)
			var greeting_envelope := sin(greeting_t * PI)
			var wave := 0.82 + 0.18 * cos(greeting_t * TAU * 2.0)
			var greeting_lift := greeting_envelope * wave
			_fins[index].rotation.z = lerpf(idle_angle, 0.92, greeting_lift)
			_fins[index].position.y = -0.10 + greeting_lift * 0.13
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
	var eye_height := 1.0
	match _expression:
		FaceExpression.FRIENDLY:
			eye_height = 1.05
		FaceExpression.LISTENING:
			eye_height = 1.12
		FaceExpression.THINKING:
			eye_height = 0.82
		FaceExpression.SUCCESS:
			eye_height = 1.08
	for index in range(_eyes.size()):
		var eye_pulse := 1.0 + sin(_elapsed * 2.2 + float(index) * 0.25) * 0.035
		var expression_height := eye_height * (0.96 if _expression == FaceExpression.THINKING and index == 1 else 1.0)
		_eyes[index].scale.y = expression_height * eye_pulse * blink_factor
		_eyes[index].scale.x = 0.145 * (1.035 if _expression == FaceExpression.SUCCESS else 1.0)
	if cyan != null:
		var expression_glow := 1.8
		if _expression == FaceExpression.LISTENING:
			expression_glow = 2.1
		elif _expression == FaceExpression.THINKING:
			expression_glow = 1.45
		elif _expression == FaceExpression.SUCCESS:
			expression_glow = 2.4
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
	gold.emission_energy_multiplier = 0.75

	cyan = StandardMaterial3D.new()
	cyan.albedo_color = Color(0.08, 0.78, 1.0)
	cyan.emission_enabled = true
	cyan.emission = Color(0.025, 0.55, 1.0)
	cyan.emission_energy_multiplier = 1.9
	cyan.roughness = 0.14

	dark = StandardMaterial3D.new()
	dark.albedo_color = Color(0.035, 0.065, 0.095)
	dark.metallic = 0.35
	dark.roughness = 0.3

func _build_character() -> void:
	# Canonical NEON silhouette: separate rounded pearl head, black oval face,
	# tapered floating torso and two long pearl greeting petals.
	_add_egg_body()
	_ellipsoid("Pearl rounded head shell", Vector3(0.0, 0.86, -0.015), Vector3(0.70, 0.47, 0.47), pearl)
	_ellipsoid("Obsidian oval face display", Vector3(0.0, 0.875, -0.415), Vector3(0.585, 0.335, 0.074), obsidian)
	_ellipsoid("Obsidian neck pivot", Vector3(0.0, 0.475, -0.015), Vector3(0.235, 0.125, 0.205), obsidian)
	for side in [-1.0, 1.0]:
		_eyes.append(_build_crescent_eye(side))

	for side in [-1.0, 1.0]:
		var fin := _ellipsoid("Pearl greeting petal", Vector3(side * 0.715, -0.145, -0.005), Vector3(0.185, 0.535, 0.11), pearl)
		fin.rotation.z = side * -0.13
		_fins.append(fin)
		_ellipsoid("Gold petal hinge", Vector3(side * 0.565, 0.255, -0.055), Vector3(0.052, 0.082, 0.060), gold)

	# Reference-matched narrow vertical Kazakh ornament inlaid into the front shell.
	# It follows the body curvature and deliberately does NOT spiral around the torso.
	var ribbon_upper := PackedVector3Array()
	var ribbon_lower := PackedVector3Array()
	const RIBBON_STEPS := 72
	for step in range(RIBBON_STEPS + 1):
		var t := float(step) / float(RIBBON_STEPS)
		var y := lerpf(0.34, -0.91, t)
		var x := -0.235 + sin(t * TAU * 2.1) * 0.030
		ribbon_upper.append(_front_shell_point(x - 0.055, y, 0.045))
		ribbon_lower.append(_front_shell_point(x + 0.055, y, 0.045))
	_build_sash_mesh("Kazakh narrow chest ornament inlay", ribbon_upper, ribbon_lower, gold)
	_tube("Kazakh chest ornament fine edge A", ribbon_upper, 0.006, gold)
	_tube("Kazakh chest ornament fine edge B", ribbon_lower, 0.006, gold)

	# Small paired қошқар мүйіз curls are arranged along the inlay, never as oversized moustache shapes.
	for motif_index in range(5):
		var t := (float(motif_index) + 0.5) / 5.0
		var y := lerpf(0.26, -0.78, t)
		var x := -0.235 + sin(t * TAU * 2.1) * 0.030
		var curl_left := PackedVector3Array()
		var curl_right := PackedVector3Array()
		for point_index in range(13):
			var u := float(point_index) / 12.0
			var angle := u * PI * 1.35
			var radius := 0.014 + u * 0.055
			curl_left.append(_front_shell_point(x - 0.018 - cos(angle) * radius, y + sin(angle) * radius, 0.058))
			curl_right.append(_front_shell_point(x + 0.018 + cos(angle) * radius, y + sin(angle) * radius, 0.058))
		_tube("Kazakh Tumarsha stitch %02d L" % motif_index, curl_left, 0.008, gold)
		_tube("Kazakh Tumarsha stitch %02d R" % motif_index, curl_right, 0.008, gold)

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
	_emblem = _ellipsoid("Gold central emblem", Vector3(0, 0.16, -0.435), Vector3(0.082, 0.082, 0.016), gold)
	var sun_disc := _ellipsoid("Kazakh golden sun chest medallion", Vector3(0.0, -0.20, -0.462), Vector3(0.092, 0.092, 0.018), gold)
	for ray_index in range(16):
		var ray_angle := TAU * float(ray_index) / 16.0
		var ray_points := PackedVector3Array([
			Vector3(cos(ray_angle) * 0.095, 0.16 + sin(ray_angle) * 0.095, -0.438),
			Vector3(cos(ray_angle) * 0.135, 0.16 + sin(ray_angle) * 0.135, -0.432)
		])
		_tube("Kazakh sun ray %02d" % ray_index, ray_points, 0.009, gold)
	var mark := Label3D.new()
	mark.name = "NEON KZ mark"
	mark.text = "NEON\nKZ"
	mark.font_size = 20
	mark.pixel_size = 0.0015
	mark.modulate = Color("#d9c18e")
	mark.outline_size = 2
	mark.position = Vector3(0, -0.46, -0.425)
	mark.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	mark.rotation_degrees.y = 180.0 # Keep the chest inscription readable from the camera.
	add_child(mark)

	# Soft underbody light only; propulsion hardware is intentionally absent.
	_levitation_glow = _ellipsoid("Cyan levitation glow", Vector3(0, -1.055, 0.02), Vector3(0.19, 0.025, 0.14), cyan)

func _build_crescent_eye(side: float) -> MeshInstance3D:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SEGMENTS := 28
	for i in range(SEGMENTS):
		var t0 := float(i) / float(SEGMENTS)
		var t1 := float(i + 1) / float(SEGMENTS)
		var x0 := lerpf(-0.155, 0.155, t0)
		var x1 := lerpf(-0.155, 0.155, t1)
		var curve0 := sin(PI * t0)
		var curve1 := sin(PI * t1)
		var upper0 := Vector3(x0, curve0 * 0.105, 0.0)
		var upper1 := Vector3(x1, curve1 * 0.105, 0.0)
		var lower0 := Vector3(x0, curve0 * 0.105 - curve0 * 0.058 - 0.002, 0.0)
		var lower1 := Vector3(x1, curve1 * 0.105 - curve1 * 0.058 - 0.002, 0.0)
		surface.add_vertex(upper0)
		surface.add_vertex(lower1)
		surface.add_vertex(lower0)
		surface.add_vertex(upper0)
		surface.add_vertex(upper1)
		surface.add_vertex(lower1)
	surface.generate_normals()
	var eye := MeshInstance3D.new()
	eye.name = "Blue luminous crescent eye"
	eye.mesh = surface.commit()
	eye.position = Vector3(side * 0.215, 0.885, -0.495)
	eye.material_override = cyan
	eye.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(eye)
	return eye

func _front_shell_point(x: float, y: float, lift: float = 0.02) -> Vector3:
	var profile := [
		Vector3(-1.02, 0.050, 0.050),
		Vector3(-0.88, 0.225, 0.18),
		Vector3(-0.60, 0.395, 0.30),
		Vector3(-0.24, 0.525, 0.365),
		Vector3(0.12, 0.55, 0.38),
		Vector3(0.34, 0.495, 0.345),
		Vector3(0.48, 0.36, 0.27)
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

func _build_sash_mesh(node_name: String, upper: PackedVector3Array, lower: PackedVector3Array, material: Material) -> void:
	if upper.size() != lower.size() or upper.size() < 2:
		return
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in range(upper.size() - 1):
		var a := upper[index]
		var b := lower[index]
		var c := lower[index + 1]
		var d := upper[index + 1]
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

func _shell_point_around(angle: float, y: float, lift: float = 0.02) -> Vector3:
	var profile := [
		Vector3(-1.02, 0.055, 0.055),
		Vector3(-0.88, 0.25, 0.20),
		Vector3(-0.60, 0.44, 0.33),
		Vector3(-0.24, 0.58, 0.40),
		Vector3(0.12, 0.61, 0.42),
		Vector3(0.34, 0.55, 0.38),
		Vector3(0.48, 0.40, 0.30)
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
		Vector3(-0.60, 0.44, 0.33),
		Vector3(-0.24, 0.58, 0.40),
		Vector3(0.12, 0.61, 0.42),
		Vector3(0.34, 0.55, 0.38),
		Vector3(0.48, 0.40, 0.30)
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
