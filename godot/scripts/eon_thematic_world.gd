extends Node3D
class_name EONThematicWorld

signal cockpit_action_requested(action_id: String)

const TOPIC_NAMES := [
	"Автомобильные технологии",
	"Умный дом",
	"Смартфоны и прошивки",
	"Телевизоры и Smart TV",
	"Искусственный интеллект",
	"Приложения и цифровые технологии",
	"Медиа и творчество"
]

var topic_index := 0
var world_title := ""

func configure(index: int) -> void:
	topic_index = clampi(index, 0, TOPIC_NAMES.size() - 1)
	world_title = TOPIC_NAMES[topic_index]
	name = "ThematicWorld_%02d" % topic_index
	_build_environment()

func _material(color: Color, glow: Color = Color.BLACK, energy: float = 0.0, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.32
	if energy > 0.0:
		material.emission_enabled = true
		material.emission = glow
		material.emission_energy_multiplier = energy
	return material

func _box(parent: Node3D, node_name: String, size: Vector3, position: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = position
	item.material_override = material
	parent.add_child(item)
	return item

func _sphere(parent: Node3D, node_name: String, radius: float, position: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	item.mesh = mesh
	item.position = position
	item.material_override = material
	parent.add_child(item)
	return item

func _cylinder(parent: Node3D, node_name: String, radius: float, height: float, position: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	item.mesh = mesh
	item.position = position
	item.material_override = material
	parent.add_child(item)
	return item

func _torus(parent: Node3D, node_name: String, inner_radius: float, outer_radius: float, position: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_radius
	mesh.outer_radius = outer_radius
	mesh.rings = 32
	mesh.ring_segments = 12
	item.mesh = mesh
	item.position = position
	item.material_override = material
	parent.add_child(item)
	return item

func _build_environment() -> void:
	var floor_material := _material(Color("#071321"), Color("#063c61"), 0.35, 0.55)
	_box(self, "WorldFloor", Vector3(18.0, 0.18, 18.0), Vector3(0.0, -2.15, 1.0), floor_material)
	var back_material := _material(Color("#071a2c"), Color("#07385a"), 0.25, 0.35)
	_box(self, "WorldBackdrop", Vector3(18.0, 10.0, 0.25), Vector3(0.0, 2.7, 5.4), back_material)
	_add_lighting()
	match topic_index:
		0:
			_build_automotive_world()
		1:
			_build_smart_home_world()
		2:
			_build_phone_world()
		3:
			_build_tv_world()
		4:
			_build_ai_world()
		5:
			_build_apps_world()
		_:
			_build_media_world()
	_add_world_title()

func _add_lighting() -> void:
	var key := OmniLight3D.new()
	key.name = "WorldKeyLight"
	key.position = Vector3(-3.0, 4.5, -1.0)
	key.light_color = Color("#a7dfff")
	key.light_energy = 1.7
	key.omni_range = 12.0
	add_child(key)
	var rim := OmniLight3D.new()
	rim.name = "WorldRimLight"
	rim.position = Vector3(3.2, 1.5, 2.0)
	rim.light_color = Color("#168dff")
	rim.light_energy = 2.0
	rim.omni_range = 10.0
	add_child(rim)

func _build_automotive_world() -> void:
	# Cockpit-first composition: the viewer looks into an open, detailed cabin.
	var body := _material(Color("#111d29"), Color("#092f49"), 0.22, 0.82)
	var leather := _material(Color("#171c23"), Color("#111c28"), 0.08, 0.12)
	var trim := _material(Color("#28323b"), Color("#142c3b"), 0.12, 0.18)
	var glass := _material(Color("#061522"), Color("#0b4268"), 0.35, 0.48)
	var rubber := _material(Color("#05070a"))
	var metal := _material(Color("#8498a8"), Color("#3d9bc8"), 0.18, 0.92)
	var chrome := _material(Color("#b6c7d2"), Color("#68cfff"), 0.28, 0.96)
	var display := _material(Color("#020a14"), Color("#087fca"), 1.15, 0.12)
	var cyan := _material(Color("#38cfff"), Color("#18aaff"), 2.2, 0.35)
	var amber := _material(Color("#f1ad54"), Color("#ff8a26"), 1.0, 0.2)

	# Exterior silhouette and wheels. The open upper cabin remains a cutaway so the cockpit lesson stays visible.
	_box(self, "VehicleLowerBody", Vector3(5.4, 0.62, 2.35), Vector3(0.0, -1.38, 1.05), body)
	_box(self, "VehicleHood", Vector3(1.85, 0.30, 2.22), Vector3(1.78, -0.98, 0.98), body)
	_box(self, "VehicleRearDeck", Vector3(1.05, 0.25, 2.18), Vector3(-2.12, -1.00, 1.00), body)
	_box(self, "VehicleFrontBumper", Vector3(0.22, 0.30, 2.48), Vector3(2.72, -1.43, 1.03), chrome)
	_box(self, "VehicleRearBumper", Vector3(0.20, 0.28, 2.42), Vector3(-2.72, -1.42, 1.03), metal)
	_box(self, "VehicleFrontGrille", Vector3(0.045, 0.30, 0.92), Vector3(2.84, -1.23, 1.03), rubber)
	_box(self, "VehicleGrilleAccent", Vector3(0.055, 0.045, 0.68), Vector3(2.87, -1.18, 1.03), chrome)
	for side in [-1.0, 1.0]:
		_box(self, "VehicleHeadlamp", Vector3(0.10, 0.18, 0.58), Vector3(2.79, -1.10, 1.03 + side * 0.78), cyan)
		_box(self, "VehicleTailLamp", Vector3(0.10, 0.16, 0.48), Vector3(-2.68, -1.12, 1.03 + side * 0.82), amber)
		_box(self, "VehicleSideSill", Vector3(3.7, 0.18, 0.12), Vector3(0.0, -1.42, 1.03 + side * 1.20), metal)
	# A roof arc and glass side panels make the silhouette read as a complete car, not a bare cockpit.
	_box(self, "VehicleRoof", Vector3(2.75, 0.18, 2.12), Vector3(-0.18, 2.22, 1.02), body)
	_box(self, "VehicleRoofGlass", Vector3(2.35, 0.06, 1.62), Vector3(-0.18, 2.12, 1.02), glass)
	for side in [-1.0, 1.0]:
		var side_glass := _box(self, "VehicleSideGlass", Vector3(2.62, 0.88, 0.045), Vector3(-0.15, 1.70, 1.03 + side * 1.02), glass)
		side_glass.rotation_degrees.z = -5.0
		var front_arch := _torus(self, "VehicleWheelArchFront", 0.48, 0.56, Vector3(1.72, -1.30, 1.05 + side * 1.18), metal)
		front_arch.rotation_degrees.z = 90.0
		var rear_arch := _torus(self, "VehicleWheelArchRear", 0.48, 0.56, Vector3(-1.72, -1.30, 1.05 + side * 1.18), metal)
		rear_arch.rotation_degrees.z = 90.0
		_box(self, "VehicleSideMirror", Vector3(0.34, 0.16, 0.18), Vector3(0.72, 1.18, 1.03 + side * 1.24), body)
	for side in [-1.0, 1.0]:
		for axle in [-1.72, 1.72]:
			var wheel := _cylinder(self, "VehicleWheel", 0.49, 0.30, Vector3(axle, -1.30, 1.05 + side * 1.18), rubber)
			wheel.rotation_degrees.z = 90.0
			var hub := _cylinder(self, "WheelHub", 0.22, 0.32, Vector3(axle, -1.30, 1.05 + side * 1.18), metal)
			hub.rotation_degrees.z = 90.0

	# Replace the crude exterior blockout with a detailed CC0 game-ready vehicle.
	# Keep the original meshes hidden as a safe fallback if the GLB cannot be imported.
	var spectral_vehicle_loaded := _add_spectral_vehicle()
	if spectral_vehicle_loaded:
		for child in get_children():
			if child.name.begins_with("Vehicle") or child.name.begins_with("WheelHub"):
				child.visible = false

	# The instructional cockpit and all touchscreen targets remain separate and interactive.
	_box(self, "CabinFloor", Vector3(4.25, 0.16, 2.55), Vector3(0.0, -1.02, 0.42), leather)
	_box(self, "LeftDoorInner", Vector3(0.24, 1.48, 2.25), Vector3(-2.03, -0.18, 0.62), trim)
	_box(self, "RightDoorInner", Vector3(0.24, 1.48, 2.25), Vector3(2.03, -0.18, 0.62), trim)
	_box(self, "WindshieldHeader", Vector3(4.0, 0.20, 0.24), Vector3(0.0, 2.18, 0.98), body)
	_box(self, "LeftWindshieldPillar", Vector3(0.18, 2.35, 0.22), Vector3(-1.92, 1.05, 0.92), metal)
	_box(self, "RightWindshieldPillar", Vector3(0.18, 2.35, 0.22), Vector3(1.92, 1.05, 0.92), metal)
	_box(self, "RearCabinGlass", Vector3(3.55, 1.0, 0.045), Vector3(0.0, 1.45, 1.42), glass)

	# Separate seat cushions, backs, bolsters and headrests.
	for seat_side in [-1.0, 1.0]:
		var sx: float = float(seat_side) * 0.92
		var back := _box(self, "FrontSeatBack", Vector3(1.18, 1.62, 0.46), Vector3(sx, -0.02, 1.38), trim)
		back.rotation_degrees.x = -7.0
		_box(self, "FrontSeatCushion", Vector3(1.22, 0.34, 1.12), Vector3(sx, -0.78, 0.92), leather)
		_box(self, "SeatHeadrest", Vector3(0.72, 0.46, 0.34), Vector3(sx, 1.0, 1.40), leather)
		_box(self, "SeatSideBolster", Vector3(0.16, 1.15, 0.50), Vector3(sx - 0.53, -0.02, 1.32), leather)
		_box(self, "SeatSideBolster", Vector3(0.16, 1.15, 0.50), Vector3(sx + 0.53, -0.02, 1.32), leather)

	# Layered dashboard and instrument cluster.
	_box(self, "DashboardUpper", Vector3(4.15, 0.48, 0.82), Vector3(0.0, 0.76, -0.18), trim)
	_box(self, "DashboardLower", Vector3(3.92, 0.56, 0.70), Vector3(0.0, 0.30, -0.04), body)
	_box(self, "DashboardMetalTrim", Vector3(3.82, 0.055, 0.055), Vector3(0.0, 0.62, -0.56), chrome)
	_box(self, "InstrumentHood", Vector3(1.12, 0.38, 0.55), Vector3(-1.28, 1.02, -0.36), body)
	_box(self, "InstrumentDisplay", Vector3(0.88, 0.28, 0.035), Vector3(-1.28, 1.04, -0.065), display)
	for i in range(3):
		_box(self, "InstrumentGauge_%d" % i, Vector3(0.18, 0.035, 0.018), Vector3(-1.52 + i * 0.24, 1.04, -0.035), cyan)

	# Steering wheel with rim, spokes, hub and illuminated buttons.
	var rim := _torus(self, "SteeringWheelRim", 0.34, 0.43, Vector3(-1.30, 0.12, -0.72), rubber)
	rim.rotation_degrees.x = 90.0
	_sphere(self, "SteeringWheelHub", 0.19, Vector3(-1.30, 0.12, -0.69), body)
	_box(self, "SteeringSpokeTop", Vector3(0.10, 0.30, 0.09), Vector3(-1.30, 0.43, -0.70), metal)
	_box(self, "SteeringSpokeLeft", Vector3(0.31, 0.09, 0.09), Vector3(-1.52, -0.02, -0.70), metal)
	_box(self, "SteeringSpokeRight", Vector3(0.31, 0.09, 0.09), Vector3(-1.08, -0.02, -0.70), metal)
	_sphere(self, "SteeringButtonLeft", 0.055, Vector3(-1.55, 0.02, -0.62), cyan)
	_sphere(self, "SteeringButtonRight", 0.055, Vector3(-1.05, 0.02, -0.62), cyan)

	# Infotainment display with map route, status bar and app shortcuts.
	_box(self, "InfotainmentScreenFrame", Vector3(1.48, 0.98, 0.18), Vector3(0.0, 1.03, -0.63), chrome)
	_box(self, "InfotainmentScreen", Vector3(1.34, 0.82, 0.045), Vector3(0.0, 1.03, -0.51), display)
	_box(self, "ScreenStatusBar", Vector3(1.18, 0.045, 0.018), Vector3(0.0, 1.37, -0.478), cyan)
	_box(self, "ScreenNavigationRoad", Vector3(0.66, 0.035, 0.018), Vector3(-0.20, 0.98, -0.478), cyan)
	_box(self, "ScreenNavigationRoadBranch", Vector3(0.035, 0.30, 0.018), Vector3(0.12, 1.10, -0.478), cyan)
	_sphere(self, "ScreenMapPosition", 0.065, Vector3(-0.20, 0.98, -0.455), amber)
	var screen_actions := [
		{"id": "wifi", "label": "WI-FI", "x": -0.52},
		{"id": "bluetooth", "label": "BT", "x": -0.26},
		{"id": "navigation", "label": "КАРТА", "x": 0.0},
		{"id": "settings", "label": "НАСТР.", "x": 0.26},
		{"id": "media", "label": "МЕДИА", "x": 0.52}
	]
	for i in range(screen_actions.size()):
		var action: Dictionary = screen_actions[i]
		var icon_position := Vector3(float(action.x), 0.70, -0.565)
		_box(self, "ScreenAppIcon_%d" % i, Vector3(0.19, 0.15, 0.025), icon_position, cyan)
		_add_cockpit_touchpoint(str(action.id), str(action.label), icon_position + Vector3(0.0, 0.0, -0.035), chrome)
	_box(self, "ScreenHomeIndicator", Vector3(0.26, 0.018, 0.018), Vector3(0.0, 0.64, -0.475), chrome)

	# Air vents, climate dials and tactile buttons.
	for vx in [-1.05, 1.05]:
		_box(self, "AirVentFrame", Vector3(0.66, 0.28, 0.10), Vector3(vx, 1.05, -0.58), metal)
		for slat in range(4):
			_box(self, "AirVentSlat", Vector3(0.54, 0.025, 0.035), Vector3(vx, 0.96 + slat * 0.06, -0.50), rubber)
		_sphere(self, "ClimateDial", 0.105, Vector3(vx, 0.48, -0.49), chrome)
		_sphere(self, "ClimateDialCenter", 0.045, Vector3(vx, 0.48, -0.385), cyan)
	for i in range(3):
		_sphere(self, "ClimateButton_%d" % i, 0.055, Vector3(-0.30 + i * 0.30, 0.48, -0.49), amber if i == 1 else cyan)

	# Center tunnel, selector, cup holders and pedals.
	_box(self, "CenterTunnel", Vector3(1.05, 0.30, 1.62), Vector3(0.0, -0.72, 0.30), body)
	_box(self, "GearSelectorBase", Vector3(0.52, 0.12, 0.48), Vector3(0.0, -0.49, -0.08), metal)
	var lever := _cylinder(self, "GearSelectorStem", 0.055, 0.42, Vector3(0.0, -0.25, -0.08), chrome)
	lever.rotation_degrees.x = -18.0
	_sphere(self, "GearSelectorKnob", 0.13, Vector3(0.0, -0.04, -0.14), trim)
	for cx in [-0.30, 0.30]:
		_cylinder(self, "CupHolder", 0.13, 0.055, Vector3(cx, -0.52, 0.60), rubber)
	_box(self, "DriverFootwell", Vector3(1.18, 0.12, 0.82), Vector3(-1.30, -0.96, -0.10), rubber)
	_box(self, "BrakePedal", Vector3(0.24, 0.32, 0.08), Vector3(-1.55, -0.66, -0.32), metal)
	_box(self, "AcceleratorPedal", Vector3(0.18, 0.38, 0.08), Vector3(-1.22, -0.64, -0.32), metal)

	# Door handles, ambient light strips, speaker details and status beacons.
	for side in [-1.0, 1.0]:
		_box(self, "DoorHandle", Vector3(0.09, 0.10, 0.42), Vector3(side * 1.88, -0.06, -0.30), chrome)
		_box(self, "DoorAmbientStrip", Vector3(0.035, 0.045, 1.35), Vector3(side * 1.88, 0.38, 0.54), cyan)
		for row in range(5):
			_sphere(self, "DoorSpeakerDot", 0.025, Vector3(side * 1.88, -0.62 + row * 0.11, 0.88), metal)
	_box(self, "WindshieldLowerTrim", Vector3(3.92, 0.10, 0.18), Vector3(0.0, 1.82, 0.72), metal)
	_sphere(self, "BluetoothSignal", 0.09, Vector3(0.48, 1.48, -0.43), cyan)
	_sphere(self, "NavigationSignal", 0.09, Vector3(0.72, 1.48, -0.43), cyan)
	_sphere(self, "SettingsSignal", 0.09, Vector3(0.96, 1.48, -0.43), cyan)


func _add_spectral_vehicle() -> bool:
	var vehicle_scene := load("res://assets/vehicles/spectral-gt-rs/spectral_gt_rs_game_ready.glb") as PackedScene
	if vehicle_scene == null:
		push_warning("Spectral GT RS GLB is unavailable; using the procedural exterior fallback.")
		return false
	var vehicle_instance := vehicle_scene.instantiate()
	if not vehicle_instance is Node3D:
		push_warning("Spectral GT RS GLB root is not Node3D; using the procedural exterior fallback.")
		vehicle_instance.queue_free()
		return false
	var vehicle := vehicle_instance as Node3D
	vehicle.name = "SpectralGT_RS"
	# The model is authored in metres with its nose along +X. The three-quarter pose
	# makes the complete car readable in portrait while leaving the lesson cockpit in front.
	vehicle.position = Vector3(0.0, -1.70, 1.35)
	vehicle.rotation_degrees.y = 35.0
	vehicle.scale = Vector3.ONE
	add_child(vehicle)
	var animation_player := vehicle.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player != null and animation_player.has_animation("Steering_Input_PingPong"):
		var steering_animation := animation_player.get_animation("Steering_Input_PingPong")
		steering_animation.loop_mode = Animation.LOOP_PINGPONG
		animation_player.play("Steering_Input_PingPong")
	return true


func _cockpit_touch_suffix(action_id: String) -> String:
	match action_id.to_lower():
		"wifi":
			return "Wifi"
		"bluetooth":
			return "Bluetooth"
		"navigation":
			return "Navigation"
		"settings":
			return "Settings"
		"media":
			return "Media"
		_:
			return action_id.capitalize()

func _add_cockpit_touchpoint(action_id: String, label_text: String, position: Vector3, material: Material) -> void:
	var marker := Node3D.new()
	marker.name = "CockpitTouch_" + _cockpit_touch_suffix(action_id)
	marker.position = position
	add_child(marker)
	var label := Label3D.new()
	label.name = "TouchLabel"
	label.text = label_text
	label.font_size = 20
	label.pixel_size = 0.0040
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.modulate = Color("#f3fcff")
	marker.add_child(label)
	var halo := MeshInstance3D.new()
	halo.name = "TouchHalo"
	var halo_mesh := TorusMesh.new()
	halo_mesh.inner_radius = 0.105
	halo_mesh.outer_radius = 0.12
	halo_mesh.rings = 20
	halo_mesh.ring_segments = 8
	halo.mesh = halo_mesh
	halo.material_override = material
	halo.rotation_degrees.x = 90.0
	marker.add_child(halo)
	var area := Area3D.new()
	area.name = "TouchArea"
	area.input_ray_pickable = true
	area.collision_layer = 1
	area.collision_mask = 0
	var collision := CollisionShape3D.new()
	collision.name = "TouchCollisionShape"
	var shape := SphereShape3D.new()
	# Keep adjacent five-button targets distinct; the 0.26-unit icon pitch cannot support overlapping 0.17-unit radii.
	shape.radius = 0.10
	collision.shape = shape
	area.add_child(collision)
	area.input_event.connect(_on_cockpit_touch_input.bind(action_id))
	marker.add_child(area)



func show_cockpit_guide(action_id: String, guide_origin: Vector3) -> void:
	var marker := get_node_or_null("CockpitTouch_" + _cockpit_touch_suffix(action_id)) as Node3D
	if marker == null:
		return
	var old_beam := get_node_or_null("GuideBeam")
	if old_beam != null:
		old_beam.queue_free()
	var target := to_local(marker.global_position)
	var origin_local := to_local(guide_origin)
	var direction := target - origin_local
	if direction.length_squared() < 0.0001:
		return
	var beam := MeshInstance3D.new()
	beam.name = "GuideBeam"
	var beam_mesh := CylinderMesh.new()
	beam_mesh.top_radius = 0.012
	beam_mesh.bottom_radius = 0.012
	beam_mesh.height = 1.0
	beam.mesh = beam_mesh
	var beam_material := StandardMaterial3D.new()
	beam_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_material.albedo_color = Color(0.25, 0.82, 1.0, 0.72)
	beam_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_material.emission_enabled = true
	beam_material.emission = Color("#38cfff")
	beam_material.emission_energy_multiplier = 2.8
	beam.material_override = beam_material
	beam.position = (origin_local + target) * 0.5
	beam.basis = Basis(Quaternion(Vector3.UP, direction.normalized()))
	beam.scale = Vector3(1.0, direction.length(), 1.0)
	add_child(beam)
	var fade := create_tween()
	fade.tween_property(beam, "scale", Vector3(0.001, direction.length(), 0.001), 0.65)
	fade.tween_callback(Callable(beam, "queue_free"))

func highlight_cockpit_control(action_id: String) -> void:
	var marker := get_node_or_null("CockpitTouch_" + _cockpit_touch_suffix(action_id)) as Node3D
	if marker == null:
		return
	var pulse := create_tween()
	pulse.tween_property(marker, "scale", Vector3.ONE * 1.28, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.tween_property(marker, "scale", Vector3.ONE, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_cockpit_touch_input(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_index: int, action_id: String) -> void:
	if event is InputEventScreenTouch and event.pressed:
		cockpit_action_requested.emit(action_id)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		cockpit_action_requested.emit(action_id)

func _build_tv_world() -> void:
	var frame := _material(Color("#151f2b"), Color("#12638e"), 0.5, 0.8)
	_box(self, "TelevisionFrame", Vector3(4.6, 2.6, 0.22), Vector3(0.0, 0.35, 0.8), frame)
	_box(self, "TelevisionDisplay", Vector3(4.35, 2.35, 0.06), Vector3(0.0, 0.35, 0.65), _material(Color("#06172c"), Color("#0a74b9"), 1.0))
	_box(self, "TVConsole", Vector3(5.4, 0.45, 0.9), Vector3(0.0, -1.55, 1.2), frame)
	_box(self, "Router", Vector3(0.9, 0.25, 0.55), Vector3(2.5, -1.05, 0.7), _material(Color("#23394a"), Color("#25bfff"), 0.5))

func _build_phone_world() -> void:
	var frame := _material(Color("#182634"), Color("#1487c5"), 0.4, 0.85)
	_box(self, "SmartphoneBody", Vector3(2.0, 3.7, 0.22), Vector3(0.0, 0.0, 0.9), frame)
	_box(self, "SmartphoneDisplay", Vector3(1.78, 3.42, 0.06), Vector3(0.0, 0.0, 0.75), _material(Color("#06182b"), Color("#137bb8"), 1.2))
	_sphere(self, "PhoneCamera", 0.08, Vector3(0.0, 1.65, 0.62), _material(Color("#a8dfff"), Color("#168dff"), 1.2))

func _build_smart_home_world() -> void:
	var wall := _material(Color("#152b3b"), Color("#0c4e72"), 0.3, 0.45)
	_box(self, "SmartHomeWall", Vector3(6.5, 4.2, 0.25), Vector3(0.0, 0.1, 1.6), wall)
	_box(self, "SmartWindow", Vector3(2.1, 1.7, 0.08), Vector3(-1.55, 0.55, 1.42), _material(Color("#061b32"), Color("#27bfff"), 1.5))
	_box(self, "SmartControlPanel", Vector3(1.0, 1.5, 0.15), Vector3(2.0, 0.0, 1.35), _material(Color("#10293a"), Color("#1aaeff"), 0.8))
	for i in range(3):
		_sphere(self, "SmartDevice_%d" % i, 0.18, Vector3(-2.3 + i * 2.3, -1.3, 0.9), _material(Color("#b8dfff"), Color("#27bfff"), 2.0))

func _build_ai_world() -> void:
	var node_material := _material(Color("#6bcfff"), Color("#20aaff"), 2.5)
	var line_material := _material(Color("#1b6b9b"), Color("#087dce"), 1.0)
	var points: Array[Vector3] = []
	for i in range(9):
		var angle := TAU * float(i) / 9.0
		var point := Vector3(cos(angle) * 2.0, sin(angle) * 1.45, 0.8)
		points.append(point)
		_sphere(self, "NeuralNode_%d" % i, 0.17, point, node_material)
	_sphere(self, "NeuralCore", 0.52, Vector3(0.0, 0.0, 0.4), _material(Color("#d5f7ff"), Color("#29bfff"), 4.0))
	for i in range(points.size()):
		var next := (i + 3) % points.size()
		var midpoint := (points[i] + points[next]) * 0.5
		var link := _cylinder(self, "NeuralLink_%d" % i, 0.018, points[i].distance_to(points[next]), midpoint, line_material)
		var link_direction := (points[next] - points[i]).normalized()
		link.quaternion = Quaternion(Vector3.UP, link_direction)

func _build_apps_world() -> void:
	var base := _material(Color("#182e43"), Color("#168dca"), 0.7, 0.5)
	for i in range(5):
		var angle := TAU * float(i) / 5.0
		var position := Vector3(cos(angle) * 1.9, sin(angle) * 1.25, 0.8)
		var tile := _box(self, "ApplicationTile_%d" % i, Vector3(0.85, 0.85, 0.18), position, base)
		tile.rotation.z = angle * 0.12

func _build_media_world() -> void:
	var body := _material(Color("#1a3045"), Color("#0e82bd"), 0.8, 0.6)
	_box(self, "MediaStudioDesk", Vector3(5.2, 0.35, 1.2), Vector3(0.0, -1.3, 1.0), body)
	_box(self, "MediaPreviewScreen", Vector3(3.2, 1.9, 0.18), Vector3(0.0, 0.55, 1.2), body)
	for i in range(4):
		_cylinder(self, "AudioWave_%d" % i, 0.035, 0.8 + i * 0.22, Vector3(-1.1 + i * 0.72, -0.15, 0.65), _material(Color("#6ddfff"), Color("#21bfff"), 2.2))

func _add_world_title() -> void:
	var label := Label3D.new()
	label.name = "WorldTitle"
	label.text = world_title
	label.font_size = 38
	label.pixel_size = 0.004
	label.position = Vector3(0.0, 3.05, 0.0)
	label.modulate = Color("#e7f7ff")
	label.outline_size = 8
	label.outline_modulate = Color("#06314c")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)
