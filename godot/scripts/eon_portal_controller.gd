extends Node3D
class_name EONPortalController

signal state_changed(state_name: String)
signal transition_finished
signal return_finished

enum PortalState { IDLE, OPENING, APPROACHING, TRANSIT, ARRIVING, RETURNING }

var state: PortalState = PortalState.IDLE
var active_portal: Node3D

func _set_state(next_state: PortalState) -> void:
	state = next_state
	state_changed.emit(PortalState.keys()[state])

func create_portal(parent: Node, world_position: Vector3) -> Node3D:
	if is_instance_valid(active_portal):
		active_portal.queue_free()
	var portal := Node3D.new()
	portal.name = "EONEnergyPortal"
	portal.position = world_position
	portal.scale = Vector3.ONE * 0.08
	parent.add_child(portal)

	var ring := MeshInstance3D.new()
	ring.name = "PortalRim"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.82
	torus.outer_radius = 0.91
	torus.rings = 64
	torus.ring_segments = 12
	ring.mesh = torus
	ring.rotation.x = deg_to_rad(90.0)
	var rim_material := StandardMaterial3D.new()
	rim_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rim_material.albedo_color = Color("#76eaff")
	rim_material.emission_enabled = true
	rim_material.emission = Color("#20bfff")
	rim_material.emission_energy_multiplier = 3.0
	ring.material_override = rim_material
	portal.add_child(ring)

	var inner := MeshInstance3D.new()
	inner.name = "PortalDepth"
	var sphere := SphereMesh.new()
	sphere.radius = 0.78
	sphere.height = 1.56
	sphere.radial_segments = 48
	sphere.rings = 32
	inner.mesh = sphere
	inner.scale = Vector3(1.0, 1.0, 0.12)
	var inner_material := ShaderMaterial.new()
	inner_material.shader = Shader.new()
	inner_material.shader.code = """
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float swirl = sin(atan(p.y, p.x) * 5.0 + radius * 18.0 - TIME * 2.4);
	float bands = 0.5 + 0.5 * sin(radius * 34.0 - TIME * 3.0 + swirl);
	float edge = smoothstep(1.0, 0.18, radius);
	vec3 deep = vec3(0.015, 0.07, 0.18);
	vec3 energy = vec3(0.04, 0.48, 0.82);
	ALBEDO = mix(deep, energy, bands * 0.48 + swirl * 0.08);
	EMISSION = energy * edge * (0.5 + bands * 1.1);
	ALPHA = edge * 0.92;
}
"""
	inner.material_override = inner_material
	portal.add_child(inner)

	for i in range(2):
		var orbit := MeshInstance3D.new()
		orbit.name = "PortalOrbit_%d" % i
		var orbit_mesh := TorusMesh.new()
		orbit_mesh.inner_radius = 1.02 + float(i) * 0.12
		orbit_mesh.outer_radius = 1.045 + float(i) * 0.12
		orbit.mesh = orbit_mesh
		orbit.rotation = Vector3(deg_to_rad(90.0), deg_to_rad(24.0 + i * 62.0), 0.0)
		orbit.material_override = rim_material
		portal.add_child(orbit)

	active_portal = portal
	return portal

func transition_to_world(camera: Camera3D, character: Node3D, portal: Node3D, world: Node3D, destination: Vector3, fade_overlay: ColorRect) -> void:
	if state != PortalState.IDLE or not is_instance_valid(portal):
		return
	_set_state(PortalState.OPENING)
	var open_tween := create_tween().set_parallel(true)
	open_tween.tween_property(portal, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	open_tween.tween_property(camera, "fov", 43.0, 0.9)
	await open_tween.finished

	_set_state(PortalState.APPROACHING)
	var approach := create_tween().set_parallel(true)
	approach.tween_property(character, "position", portal.position, 1.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(character, "scale", Vector3.ONE * 0.34, 1.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	approach.tween_property(character, "rotation:y", character.rotation.y + TAU * 0.22, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(camera, "position", portal.position + Vector3(0.0, 0.0, -2.2), 1.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await approach.finished

	_set_state(PortalState.TRANSIT)
	var transit := create_tween().set_parallel(true)
	transit.tween_property(portal, "scale", Vector3.ONE * 5.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	transit.tween_property(camera, "fov", 72.0, 0.65)
	transit.tween_property(camera, "position", portal.position + Vector3(0.0, 0.0, 2.35), 0.65)
	transit.tween_property(character, "position", portal.position + Vector3(0.0, 0.0, 1.35), 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	transit.tween_property(character, "scale", Vector3.ONE * 0.055, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	transit.tween_property(fade_overlay, "color:a", 1.0, 0.38)
	await transit.finished

	if is_instance_valid(world):
		world.visible = true
	_set_state(PortalState.ARRIVING)
	character.position = destination
	character.rotation = Vector3.ZERO
	character.scale = Vector3.ONE * 1.35
	camera.position = Vector3(0.0, 0.12, -8.2)
	camera.fov = 38.0
	if is_instance_valid(portal):
		portal.queue_free()
	active_portal = null
	var arrival := create_tween()
	arrival.tween_property(fade_overlay, "color:a", 0.0, 0.62)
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
	camera.position = Vector3(0.0, 0.12, -8.2)
	camera.fov = 38.0
	var close := create_tween().set_parallel(true)
	close.tween_property(return_portal, "scale", Vector3.ONE * 0.01, 0.45)
	close.tween_property(fade_overlay, "color:a", 0.0, 0.62)
	await close.finished
	return_portal.queue_free()
	active_portal = null
	_set_state(PortalState.IDLE)
	return_finished.emit()
