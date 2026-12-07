extends Node3D
class_name EONPortalController

signal state_changed(state_name: String)
signal transition_finished
signal return_finished

enum PortalState { IDLE, OPENING, APPROACHING, TRANSIT, ARRIVING, RETURNING }

var state: PortalState = PortalState.IDLE
var active_portal: Node3D
var _portal_rim_material: StandardMaterial3D
var _portal_arc_material: StandardMaterial3D
var _portal_core_light: OmniLight3D
var _portal_spin_angle := 0.0
var _portal_spin_speed := 0.0

func _process(delta: float) -> void:
	if not is_instance_valid(active_portal):
		return
	var t := float(Time.get_ticks_msec()) / 1000.0
	_portal_spin_angle += _portal_spin_speed * delta
	active_portal.rotation.z = sin(t * 0.42) * 0.018 + _portal_spin_angle
	var pulse := 0.5 + 0.5 * sin(t * 2.35)
	if _portal_rim_material != null:
		_portal_rim_material.emission_energy_multiplier = 3.0 + 1.05 * pulse
	if _portal_arc_material != null:
		_portal_arc_material.emission_energy_multiplier = 4.2 + 1.1 * (0.5 + 0.5 * sin(t * 5.4 + 0.7))
	if _portal_core_light != null:
		_portal_core_light.light_energy = 1.0 + 0.55 * pulse

func _set_state(next_state: PortalState) -> void:
	state = next_state
	state_changed.emit(PortalState.keys()[state])

func _add_arc_segment(parent: Node3D, node_name: String, start: Vector3, finish: Vector3, radius: float, material: Material) -> void:
	var delta := finish - start
	if delta.length_squared() < 0.00001:
		return
	var segment := MeshInstance3D.new()
	segment.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.58
	mesh.bottom_radius = radius
	mesh.height = delta.length()
	mesh.radial_segments = 6
	segment.mesh = mesh
	segment.position = (start + finish) * 0.5
	segment.quaternion = Quaternion(Vector3.UP, delta.normalized())
	segment.material_override = material
	parent.add_child(segment)

func _build_electric_filaments(portal: Node3D, arc_material: StandardMaterial3D) -> void:
	# Jagged, branching plasma traces replace the old stack of decorative orbit rings.
	for arc_index in range(14):
		var angle := TAU * float(arc_index) / 14.0
		var previous := Vector3(cos(angle) * 0.79, sin(angle) * 0.79, 0.035)
		var branch_seed := float(arc_index) * 1.731
		for step in range(1, 6):
			var progress := float(step) / 5.0
			var jitter := sin(branch_seed + float(step) * 2.17) * 0.085
			var a := angle + jitter
			var radius := 0.79 + progress * (0.34 + 0.07 * sin(branch_seed + float(step)))
			var next := Vector3(cos(a) * radius, sin(a) * radius, 0.035 + 0.018 * sin(branch_seed + float(step) * 1.4))
			_add_arc_segment(portal, "PlasmaArc_%02d_%02d" % [arc_index, step], previous, next, 0.014 if step < 5 else 0.009, arc_material)
			previous = next
		if arc_index % 2 == 0:
			var branch_start := Vector3(cos(angle) * 0.96, sin(angle) * 0.96, 0.06)
			var branch_end_angle := angle + sin(branch_seed) * 0.28
			var branch_end := Vector3(cos(branch_end_angle) * 1.19, sin(branch_end_angle) * 1.19, 0.06)
			_add_arc_segment(portal, "PlasmaBranch_%02d" % arc_index, branch_start, branch_end, 0.008, arc_material)

func create_portal(parent: Node, world_position: Vector3) -> Node3D:
	if is_instance_valid(active_portal):
		active_portal.queue_free()
	var portal := Node3D.new()
	portal.name = "EONEnergyPortal"
	portal.position = world_position
	portal.scale = Vector3.ONE * 0.08
	parent.add_child(portal)

	# One precision titanium aperture, not a pile of concentric hoops.
	var rim := MeshInstance3D.new()
	rim.name = "PortalRim"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.82
	torus.outer_radius = 0.885
	torus.rings = 80
	torus.ring_segments = 16
	rim.mesh = torus
	rim.rotation.x = deg_to_rad(90.0)
	_portal_rim_material = StandardMaterial3D.new()
	_portal_rim_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_portal_rim_material.albedo_color = Color("#9befff")
	_portal_rim_material.emission_enabled = true
	_portal_rim_material.emission = Color("#20bfff")
	_portal_rim_material.emission_energy_multiplier = 4.0
	rim.material_override = _portal_rim_material
	portal.add_child(rim)

	var inner := MeshInstance3D.new()
	inner.name = "PortalDepth"
	var sphere := SphereMesh.new()
	sphere.radius = 0.79
	sphere.height = 1.58
	sphere.radial_segments = 64
	sphere.rings = 40
	inner.mesh = sphere
	inner.scale = Vector3(1.0, 1.0, 0.12)
	var inner_material := ShaderMaterial.new()
	inner_material.shader = Shader.new()
	inner_material.shader.code = """
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise2d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float angle = atan(p.y, p.x);
	float turbulence = noise2d(p * 8.0 + vec2(TIME * 0.32, -TIME * 0.21));
	float swirl = sin(angle * 7.0 + radius * 19.0 - TIME * 2.6 + turbulence * 4.0);
	float fracture = pow(max(0.0, sin(angle * 17.0 + turbulence * 8.0 + TIME * 1.8)), 15.0);
	float current = 0.5 + 0.5 * sin(radius * 30.0 - TIME * 3.7 + swirl * 1.4);
	float edge = 1.0 - smoothstep(0.76, 1.0, radius);
	float core = exp(-radius * 5.4);
	vec3 abyss = vec3(0.002, 0.009, 0.025);
	vec3 cobalt = vec3(0.012, 0.11, 0.30);
	vec3 plasma = vec3(0.025, 0.46, 0.78);
	vec3 white_hot = vec3(0.52, 0.88, 1.0);
	vec3 color = mix(abyss, cobalt, current * 0.62 + turbulence * 0.22);
	color = mix(color, plasma, fracture * 0.72 + current * 0.18);
	color += white_hot * (fracture * 0.65 + core * 0.32);
	color += vec3(0.025, 0.20, 0.38) * (1.0 - smoothstep(0.66, 0.90, radius));
	ALBEDO = color;
	EMISSION = color * (0.8 + fracture * 2.6 + core * 1.2) * edge;
	ALPHA = edge * 0.96;
}
"""
	inner.material_override = inner_material
	portal.add_child(inner)

	var arc_material := StandardMaterial3D.new()
	arc_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	arc_material.albedo_color = Color("#a9f3ff")
	arc_material.emission_enabled = true
	arc_material.emission = Color("#20bfff")
	arc_material.emission_energy_multiplier = 4.6
	_portal_arc_material = arc_material
	_build_electric_filaments(portal, arc_material)

	# The aperture illuminates nearby geometry, making the portal feel embedded
	# in the 3D scene instead of looking like a flat glowing sticker.
	_portal_core_light = OmniLight3D.new()
	_portal_core_light.name = "PortalPlasmaBounceLight"
	_portal_core_light.position = Vector3(0.0, 0.0, 0.32)
	_portal_core_light.light_color = Color("#28bfff")
	_portal_core_light.light_energy = 1.0
	_portal_core_light.omni_range = 4.2
	_portal_core_light.shadow_enabled = false
	portal.add_child(_portal_core_light)

	active_portal = portal
	return portal

func transition_to_world(camera: Camera3D, character: Node3D, portal: Node3D, world: Node3D, destination: Vector3, fade_overlay: ColorRect) -> void:
	if state != PortalState.IDLE or not is_instance_valid(portal):
		return
	_set_state(PortalState.OPENING)
	fade_overlay.color.a = 0.0
	_portal_spin_angle = 0.0
	_portal_spin_speed = 0.0
	if _portal_core_light != null:
		_portal_core_light.light_energy = 2.0
	if _portal_rim_material != null:
		_portal_rim_material.emission_energy_multiplier = 6.0
	var open_tween := create_tween().set_parallel(true)
	open_tween.tween_property(portal, "scale", Vector3.ONE * 1.08, 0.95).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	open_tween.tween_property(camera, "fov", 46.0, 0.95).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await open_tween.finished

	_set_state(PortalState.APPROACHING)
	var approach := create_tween().set_parallel(true)
	approach.tween_property(character, "position", portal.position, 1.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(character, "scale", Vector3.ONE * 0.38, 1.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	approach.tween_property(character, "rotation:y", character.rotation.y + TAU * 0.28, 1.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(camera, "position", portal.position + Vector3(0.0, 0.0, -2.05), 1.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await approach.finished

	_set_state(PortalState.TRANSIT)
	# The aperture becomes a full-frame event horizon while NEON is drawn through it.
	# Spin is accumulated in _process so the idle wobble cannot overwrite the cinematic.
	_portal_spin_speed = 3.4
	if _portal_core_light != null:
		_portal_core_light.light_energy = 3.2
	if _portal_rim_material != null:
		_portal_rim_material.emission_energy_multiplier = 9.0
	var transit := create_tween().set_parallel(true)
	transit.tween_property(portal, "scale", Vector3.ONE * 6.4, 0.92).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	transit.tween_property(camera, "fov", 78.0, 0.92).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	transit.tween_property(camera, "position", portal.position + Vector3(0.0, 0.0, 0.72), 0.92).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	transit.tween_property(character, "position", portal.position + Vector3(0.0, 0.0, 0.42), 0.92).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	transit.tween_property(character, "scale", Vector3.ONE * 0.035, 0.92).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	transit.tween_property(fade_overlay, "color:a", 1.0, 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await transit.finished

	if is_instance_valid(world):
		world.visible = true
	_set_state(PortalState.ARRIVING)
	character.position = destination
	character.rotation = Vector3.ZERO
	character.scale = Vector3.ONE * 1.35
	camera.position = Vector3(0.0, -0.53, -8.2)
	camera.fov = 38.0
	var target_world_scale := world.scale if is_instance_valid(world) else Vector3.ONE
	if is_instance_valid(world):
		world.scale = target_world_scale * 0.94
	if is_instance_valid(portal):
		portal.queue_free()
	active_portal = null
	_portal_rim_material = null
	_portal_arc_material = null
	_portal_core_light = null
	_portal_spin_speed = 0.0
	var arrival := create_tween().set_parallel(true)
	arrival.tween_property(fade_overlay, "color:a", 0.0, 0.88).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if is_instance_valid(world):
		arrival.tween_property(world, "scale", target_world_scale, 0.88).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await arrival.finished
	_set_state(PortalState.IDLE)
	transition_finished.emit()

func return_to_academy(camera: Camera3D, character: Node3D, world: Node3D, academy_position: Vector3, fade_overlay: ColorRect) -> void:
	if state != PortalState.IDLE:
		return
	_set_state(PortalState.RETURNING)
	var return_portal := create_portal(get_parent(), Vector3(0.0, 0.0, -2.4))
	var opening := create_tween()
	opening.tween_property(return_portal, "scale", Vector3.ONE, 0.45)
	await opening.finished
	var travel := create_tween().set_parallel(true)
	travel.tween_property(character, "position", return_portal.position, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	travel.tween_property(camera, "position", return_portal.position + Vector3(0.0, 0.0, 0.7), 0.85)
	travel.tween_property(fade_overlay, "color:a", 1.0, 0.48)
	await travel.finished
	if is_instance_valid(world):
		world.queue_free()
	character.position = academy_position
	character.scale = Vector3.ONE * 1.35
	camera.position = Vector3(0.0, -0.53, -8.2)
	camera.fov = 38.0
	var close := create_tween().set_parallel(true)
	close.tween_property(return_portal, "scale", Vector3.ONE * 0.01, 0.45)
	close.tween_property(fade_overlay, "color:a", 0.0, 0.62)
	await close.finished
	return_portal.queue_free()
	active_portal = null
	_portal_rim_material = null
	_portal_arc_material = null
	_portal_core_light = null
	_set_state(PortalState.IDLE)
	return_finished.emit()
