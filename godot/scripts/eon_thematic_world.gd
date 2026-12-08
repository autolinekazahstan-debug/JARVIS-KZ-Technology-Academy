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

func _add_first_person_camera() -> void:
	# Every thematic world receives the same mobile-friendly first-person camera.
	# It replaces the static intro camera only after the portal has entered the world.
	var camera_script := load("res://scripts/eon_free_look_camera.gd") as Script
	if camera_script == null:
		push_error("Не удалось загрузить общую камеру свободного перемещения NEON")
		return
	var camera_rig := Node3D.new()
	camera_rig.set_script(camera_script)
	camera_rig.name = "NEONFirstPersonCameraRig"
	add_child(camera_rig)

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

func _add_camera_box_obstacle(node_name: String, size: Vector3, position: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape"
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body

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
			_build_automotive_lab_architecture()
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
	# Generic universal 9-inch Android head unit based on public front/side/rear references.
	# Original project geometry; not branded as TEYES or another specific vendor.
	set_meta("device_model", "Universal 9-inch Android head unit")
	set_meta("device_asset_status", "verified_redistributable_asset")
	set_meta("device_asset_source", "original_project_model_cc0_1_0")
	set_meta("nominal_face_width_mm", 228)
	set_meta("nominal_face_height_mm", 130)
	set_meta("display_diagonal_in", 9.0)
	set_meta("display_resolution", "1920x1080")

	var chassis := _material(Color("#080d14"), Color("#111d2c"), 0.24, 0.9)
	var bezel := _material(Color("#121c29"), Color("#1b4968"), 0.2, 0.82)
	var glass := _material(Color("#020713"), Color("#061c35"), 0.62, 0.14)
	var cyan := _material(Color("#21c8ff"), Color("#13aaff"), 2.1, 0.25)
	var white := _material(Color("#e8f5ff"), Color("#8ccfff"), 0.18)
	var muted := _material(Color("#8ea7bd"), Color("#31536e"), 0.10)
	var gold := _material(Color("#e9b86b"), Color("#b77b2e"), 0.55, 0.35)

	# Import the original CC0 universal 9-inch unit: landscape glass, slim bezel,
	# short 1-DIN chassis, mounting ears, rear cooling ribs and connector bank.
	var head_unit_scene := load("res://assets/models/android_head_unit_9inch.glb") as PackedScene
	if head_unit_scene == null:
		push_error("Universal 9-inch Android head-unit GLB failed to import")
	else:
		var imported_head_unit := head_unit_scene.instantiate() as Node3D
		imported_head_unit.name = "Android_9inch_ImportedModel"
		imported_head_unit.position = Vector3(0.0, 0.0, 0.865)
		imported_head_unit.scale = Vector3.ONE * 20.0
		add_child(imported_head_unit)
	# Hidden measurement proxy: visible glass is part of the imported GLB.
	var screen_proxy := MeshInstance3D.new()
	screen_proxy.name = "HeadUnitScreen"
	var screen_proxy_mesh := BoxMesh.new()
	screen_proxy_mesh.size = Vector3(4.0, 2.25, 0.001)
	screen_proxy.mesh = screen_proxy_mesh
	screen_proxy.position = Vector3(0.0, 0.0, 0.735)
	screen_proxy.visible = false
	add_child(screen_proxy)

	# Six compact circular controls sit UNDER the landscape display, not off its left edge.
	# The whole head-unit assembly is scaled to fit a portrait phone viewport.
	_box(self, "HeadUnitBottomControlRail", Vector3(3.92, 0.36, 0.026), Vector3(0.0, -1.54, 0.674), _material(Color("#07111f"), Color("#092e4b"), 0.55))
	var rail_actions := [
		{"id":"wifi", "title":"Wi-Fi", "tone":cyan},
		{"id":"bluetooth", "title":"Bluetooth", "tone":cyan},
		{"id":"navigation", "title":"Навигация", "tone":gold},
		{"id":"settings", "title":"Настройки", "tone":muted},
		{"id":"media", "title":"Медиа", "tone":cyan},
		{"id":"diagnostics", "title":"Диагностика", "tone":gold}
	]
	for i in range(rail_actions.size()):
		var action: Dictionary = rail_actions[i]
		var x := -1.58 + float(i) * 0.632
		var icon_position := Vector3(x, -1.49, 0.642)
		_sphere(self, "HeadUnitRailIcon_" + str(action.id), 0.095, icon_position, action.tone)
		_add_cockpit_touchpoint(str(action.id), str(action.title), Vector3(x, -1.49, 0.57), action.tone)

	# Status row, with restrained contrast and enough room for readable labels.
	_box(self, "HeadUnitStatusBar", Vector3(3.45, 0.20, 0.025), Vector3(0.18, 1.08, 0.674), _material(Color("#0b1d30"), Color("#0b5b88"), 0.55))
	_add_screen_label("HeadUnitWelcomeTitle", "ANDROID 9\"", Vector3(-1.43, 1.08, 0.642), 18, white)
	_add_screen_label("HeadUnitStatus", "4G   Wi-Fi   BT", Vector3(0.78, 1.08, 0.642), 12, muted)
	_sphere(self, "HeadUnitStatusLed", 0.035, Vector3(1.78, 1.08, 0.64), _material(Color("#69e7ff"), Color("#26caff"), 2.8))

	# Split-screen layout inspired by the real Android head-unit launcher: media on the left,
	# driving information on the right, and app shortcuts along the lower edge.
	_box(self, "HeadUnitWelcomeCard", Vector3(1.62, 0.88, 0.035), Vector3(-0.70, 0.34, 0.655), _material(Color("#102b43"), Color("#0b6091"), 0.62, 0.28))
	_add_screen_label("HeadUnitWelcomeSubtitle", "СЕЙЧАС ИГРАЕТ", Vector3(-1.42, 0.62, 0.62), 12, muted)
	_add_screen_label("HeadUnitTrackTitle", "Мультимедиа", Vector3(-1.42, 0.31, 0.62), 19, white)
	_add_screen_label("HeadUnitTrackSubtitle", "Bluetooth  •  Плеер", Vector3(-1.42, 0.02, 0.62), 11, muted)
	_sphere(self, "HeadUnitAlbumArt", 0.20, Vector3(-0.12, 0.34, 0.61), _material(Color("#1b8fc3"), Color("#27caff"), 1.8))

	_box(self, "HeadUnitDrivingCard", Vector3(1.55, 0.88, 0.035), Vector3(1.02, 0.34, 0.655), _material(Color("#07182a"), Color("#124b78"), 0.48, 0.3))
	_add_screen_label("HeadUnitSpeedValue", "100", Vector3(0.50, 0.42, 0.62), 34, white)
	_add_screen_label("HeadUnitSpeedUnit", "км/ч", Vector3(1.27, 0.42, 0.62), 13, muted)
	_add_screen_label("HeadUnitDrivingStatus", "МАРШРУТ   •   GPS", Vector3(0.53, 0.06, 0.62), 11, cyan)

	var app_shortcuts := [
		{"title":"Карты", "x":-1.08, "tone":gold},
		{"title":"Музыка", "x":-0.38, "tone":cyan},
		{"title":"Радио", "x":0.32, "tone":cyan},
		{"title":"Видео", "x":1.02, "tone":gold},
		{"title":"Приложения", "x":1.68, "tone":muted}
	]
	for i in range(app_shortcuts.size()):
		var shortcut: Dictionary = app_shortcuts[i]
		var x := float(shortcut.x)
		_box(self, "HeadUnitTile_%d" % i, Vector3(0.58, 0.42, 0.026), Vector3(x, -0.53, 0.655), _material(Color("#10263a"), Color("#0b527a"), 0.42, 0.25))
		_sphere(self, "HeadUnitTileIcon_%d" % i, 0.085, Vector3(x, -0.48, 0.625), shortcut.tone)
		_add_screen_label("HeadUnitTileTitle_%d" % i, str(shortcut.title), Vector3(x - 0.23, -0.77, 0.615), 10, white)

	# Now-playing strip and a restrained moving equalizer, matching the actual wide layout.
	_box(self, "HeadUnitNowPlaying", Vector3(3.42, 0.30, 0.035), Vector3(0.18, -0.91, 0.655), _material(Color("#14283a"), Color("#0c527c"), 0.42, 0.25))
	_box(self, "HeadUnitBottomDock", Vector3(3.42, 0.09, 0.025), Vector3(0.18, -1.16, 0.655), _material(Color("#091726"), Color("#0a4164"), 0.35))
	_add_screen_label("HeadUnitDockLabel", "МЕДИА   •   ЗВУК   •   НАСТРОЙКИ", Vector3(-1.42, -0.91, 0.615), 11, muted)
	_add_screen_label("HeadUnitNowPlayingTitle", "Воспроизведение", Vector3(0.18, -0.91, 0.615), 11, white)
	for i in range(9):
		var bar_height := 0.06 + float((i * 7) % 5) * 0.018
		_box(self, "HeadUnitEqualizer_%02d" % i, Vector3(0.035, bar_height, 0.018), Vector3(1.22 + float(i) * 0.075, -0.91, 0.625), cyan)

	_box(self, "HeadUnitTopTrim", Vector3(4.30, 0.025, 0.018), Vector3(0.0, 1.275, 0.668), _material(Color("#6d879b"), Color("#2c9dcc"), 0.55, 0.9))
	_box(self, "HeadUnitBottomTrim", Vector3(4.30, 0.022, 0.018), Vector3(0.0, -1.275, 0.668), _material(Color("#526b7e"), Color("#1a7099"), 0.35, 0.9))

func _process(_delta: float) -> void:
	var time := float(Time.get_ticks_msec()) / 1000.0
	var led := get_node_or_null("HeadUnitStatusLed") as MeshInstance3D
	if led != null:
		var led_material := led.material_override as StandardMaterial3D
		if led_material != null:
			led_material.emission_energy_multiplier = 1.8 + 1.0 * (0.5 + 0.5 * sin(time * 2.0))
	for i in range(9):
		var bar := get_node_or_null("HeadUnitEqualizer_%02d" % i) as MeshInstance3D
		if bar == null:
			continue
		var pulse := 0.5 + 0.5 * sin(time * 3.2 + float(i) * 0.78)
		var height := 0.08 + pulse * 0.18
		bar.scale.y = height / maxf(0.001, (bar.mesh as BoxMesh).size.y)

func _add_screen_label(node_name: String, value: String, position: Vector3, size: int, material: Material) -> void:
	var label := Label3D.new()
	label.name = node_name
	label.text = value
	label.font_size = maxi(size, 22)
	label.pixel_size = 0.0055
	label.position = position
	label.modulate = Color("#eaf6ff")
	label.outline_size = 5
	label.outline_modulate = Color("#061321")
	label.no_depth_test = true
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)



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
		"diagnostics":
			return "Diagnostics"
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
	label.font_size = 18
	label.pixel_size = 0.0048
	label.position = Vector3(0.0, -0.19, 0.0)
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
	# Product-inspired, original 3D representations based on public Yandex device photos:
	# the low round YNDX-0006 remote and the fabric-covered Station Mini 3 speaker.
	# Geometry is recreated in-project; no retailer photo is stretched over a primitive.
	var wall := _material(Color("#1a1025"), Color("#542b78"), 0.24, 0.38)
	var pearl := _material(Color("#f1eaf7"), Color("#c8a5f5"), 0.12, 0.16)
	var fabric := _material(Color("#37303f"), Color("#241a31"), 0.06, 0.0)
	fabric.roughness = 0.92
	var black_glass := _material(Color("#090710"), Color("#3c2455"), 0.20, 0.28)
	var purple := _material(Color("#b77af5"), Color("#a66bea"), 1.75, 0.12)
	var cyan := _material(Color("#e0c9ff"), Color("#bd8cff"), 1.55, 0.08)
	var alice_pink := _material(Color("#f2a1d4"), Color("#e56fbd"), 1.35, 0.08)
	var dark := _material(Color("#15101d"), Color("#4b2867"), 0.16, 0.68)
	_box(self, "SmartHomeWall", Vector3(6.2, 4.0, 0.25), Vector3(0.0, 0.15, 1.65), wall)
	_box(self, "SmartHomeDisplayPanel", Vector3(4.9, 2.7, 0.07), Vector3(0.0, 0.05, 1.46), _material(Color("#21142f"), Color("#643b88"), 0.32, 0.24))
	_box(self, "SmartHomeShelf", Vector3(5.0, 0.12, 0.85), Vector3(0.0, -1.34, 0.95), dark)

	# Alice-inspired plum/lilac ambience for this world only. Keep bloom restrained
	# so the fabric, glass and ceramic surfaces remain readable on mobile.
	var alice_key := OmniLight3D.new()
	alice_key.name = "AlicePurpleKeyLight"
	alice_key.position = Vector3(-2.4, 2.0, -0.8)
	alice_key.light_color = Color("#a875e8")
	alice_key.light_energy = 0.72
	alice_key.omni_range = 7.0
	add_child(alice_key)
	var alice_fill := OmniLight3D.new()
	alice_fill.name = "AliceRoseFillLight"
	alice_fill.position = Vector3(2.4, 0.4, -0.2)
	alice_fill.light_color = Color("#e88bc9")
	alice_fill.light_energy = 0.38
	alice_fill.omni_range = 5.5
	add_child(alice_fill)
	_box(self, "AliceAccentHeader", Vector3(4.35, 0.035, 0.025), Vector3(0.0, 1.30, 1.36), _material(Color("#b78af0"), Color("#9c62dc"), 0.8, 0.28))
	_box(self, "AliceAccentLower", Vector3(4.35, 0.022, 0.025), Vector3(0.0, -1.23, 1.36), alice_pink)

	# Compact smart-home hub at the left: softly rounded enclosure, screen and status LED.
	_box(self, "SmartHomeHubBody", Vector3(0.68, 0.88, 0.30), Vector3(-1.82, -0.45, 0.82), pearl)
	_box(self, "SmartHomeHubDisplay", Vector3(0.48, 0.38, 0.025), Vector3(-1.82, -0.38, 0.655), black_glass)
	_add_screen_label("SmartHomeHubDisplayText", "ДОМ", Vector3(-2.02, -0.43, 0.625), 15, cyan)
	_sphere(self, "SmartHomeHubStatus", 0.045, Vector3(-1.82, -0.78, 0.64), cyan)

	# Yandex Station Mini 3: squat acoustic-fabric cylinder, dark top and purple Alice ring.
	var speaker_center := Vector3(0.0, -0.67, 0.88)
	_cylinder(self, "AliceSpeakerFabricBody", 0.43, 0.56, speaker_center, fabric)
	_cylinder(self, "AliceSpeakerTop", 0.435, 0.045, speaker_center + Vector3(0.0, 0.30, 0.0), black_glass)
	_torus(self, "AliceSpeakerTopRing", 0.075, 0.105, speaker_center + Vector3(0.0, 0.326, 0.0), purple)
	_sphere(self, "AliceSpeakerTopAction", 0.025, speaker_center + Vector3(-0.28, 0.327, 0.0), pearl)
	_sphere(self, "AliceSpeakerTopPlus", 0.025, speaker_center + Vector3(0.28, 0.327, 0.0), pearl)
	var clock := Label3D.new()
	clock.name = "AliceSpeakerLEDClock"
	clock.text = "12:35"
	clock.font_size = 34
	clock.pixel_size = 0.0032
	clock.position = speaker_center + Vector3(-0.30, -0.03, -0.435)
	clock.modulate = Color("#eaf7ff")
	clock.outline_size = 4
	clock.outline_modulate = Color("#18202a")
	clock.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	clock.no_depth_test = true
	add_child(clock)

	# Yandex Smart Remote YNDX-0006: a low, round black puck, not a TV handset.
	var remote_center := Vector3(1.82, -0.86, 0.92)
	_cylinder(self, "YandexSmartRemoteBase", 0.39, 0.16, remote_center, dark)
	var dome := _sphere(self, "YandexSmartRemoteGlossyTop", 0.36, remote_center + Vector3(0.0, 0.07, 0.0), black_glass)
	dome.scale = Vector3(1.0, 0.28, 1.0)
	_torus(self, "YandexSmartRemoteSeam", 0.355, 0.375, remote_center + Vector3(0.0, 0.005, 0.0), _material(Color("#34404d"), Color("#24364a"), 0.18, 0.65))
	_sphere(self, "YandexSmartRemoteStatus", 0.022, remote_center + Vector3(0.0, 0.172, -0.12), cyan)

	# Small recognizable connection indicators above the devices.
	for i in range(4):
		var node_x := -1.35 + float(i) * 0.90
		_sphere(self, "SmartHomeStatusNode_%d" % i, 0.045, Vector3(node_x, 1.30, 1.18), cyan)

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


func _build_automotive_lab_architecture() -> void:
	# Automotive laboratory vertical slice: architectural shell, layered service bays,
	# floor inlays, overhead structure and detailed equipment islands.
	var wall := _material(Color("#101d2b"), Color("#102e45"), 0.12, 0.58)
	var wall_panel := _material(Color("#182b3c"), Color("#153e59"), 0.18, 0.62)
	var graphite := _material(Color("#050a11"), Color("#101c2b"), 0.08, 0.88)
	var brushed := _material(Color("#71889a"), Color("#244d68"), 0.16, 0.82)
	var glass := _material(Color(0.035, 0.13, 0.20, 0.32), Color("#0b6c9c"), 0.30, 0.22)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	var cyan := _material(Color("#36cfff"), Color("#12aaff"), 2.0, 0.28)
	var amber := _material(Color("#ffbd68"), Color("#ff8a32"), 1.2, 0.18)
	var floor_inlay := _material(Color("#153b53"), Color("#087eb4"), 1.05, 0.55)

	# Enclosing shell. The open front remains the entrance, while the side wings
	# and rear wall create a real room volume around the existing automotive station.
	_box(self, "LabLeftStructuralWall", Vector3(0.34, 7.0, 17.0), Vector3(-8.85, 1.35, 0.7), wall)
	_box(self, "LabRightStructuralWall", Vector3(0.34, 7.0, 17.0), Vector3(8.85, 1.35, 0.7), wall)
	_box(self, "LabRearStructuralWall", Vector3(18.0, 7.0, 0.34), Vector3(0.0, 1.35, 8.95), wall)
	_add_camera_box_obstacle("CameraObstacle_LeftWall", Vector3(0.44, 7.0, 17.0), Vector3(-8.85, 1.35, 0.7))
	_add_camera_box_obstacle("CameraObstacle_RightWall", Vector3(0.44, 7.0, 17.0), Vector3(8.85, 1.35, 0.7))
	_add_camera_box_obstacle("CameraObstacle_RearWall", Vector3(18.0, 7.0, 0.44), Vector3(0.0, 1.35, 8.95))
	_box(self, "LabCeilingMain", Vector3(18.0, 0.30, 18.0), Vector3(0.0, 4.92, 0.8), graphite)
	_box(self, "LabRearHeader", Vector3(15.8, 0.48, 0.34), Vector3(0.0, 4.18, 8.68), brushed)

	# Deep wall recesses and vertical structural piers break the room into bays.
	for side: float in [-1.0, 1.0]:
		for i in range(4):
			var z := -5.6 + float(i) * 3.45
			var x := side * 8.62
			_box(self, "LabWallPier_%s_%02d" % [str(side), i], Vector3(0.30, 5.6, 0.34), Vector3(x, 1.10, z), brushed)
			_box(self, "LabWallRecess_%s_%02d" % [str(side), i], Vector3(0.08, 2.75, 2.30), Vector3(side * 8.42, 1.62, z + 1.15), wall_panel)
			_box(self, "LabRecessLight_%s_%02d" % [str(side), i], Vector3(0.035, 2.35, 0.035), Vector3(side * 8.35, 1.62, z + 1.15), cyan)

	# Ceiling trusses, suspended luminaires and recessed service tracks.
	for i in range(6):
		var z := -6.2 + float(i) * 2.8
		_box(self, "LabCeilingRib_%02d" % i, Vector3(17.2, 0.16, 0.20), Vector3(0.0, 4.67, z), brushed)
		_box(self, "LabCeilingLight_%02d" % i, Vector3(5.8, 0.035, 0.12), Vector3(0.0, 4.54, z + 0.38), cyan)
	for side: float in [-1.0, 1.0]:
		_box(self, "LabCeilingRail_%s" % str(side), Vector3(0.12, 0.12, 16.0), Vector3(side * 6.5, 4.55, 0.8), amber)

	# Polished floor zoning: perimeter lanes, central inspection lane and bay markers.
	_box(self, "LabCentralInspectionLane", Vector3(3.7, 0.018, 14.8), Vector3(0.0, -2.045, 0.75), floor_inlay)
	for side: float in [-1.0, 1.0]:
		_box(self, "LabPerimeterLane_%s" % str(side), Vector3(0.10, 0.025, 15.8), Vector3(side * 7.35, -2.035, 0.75), cyan)
		for i in range(5):
			var z := -5.7 + float(i) * 3.0
			_box(self, "LabFloorBayMark_%s_%02d" % [str(side), i], Vector3(1.8, 0.025, 0.045), Vector3(side * 5.5, -2.025, z), amber)

	# Two diagnostic islands use layered housings, glass displays, control rails,
	# ventilation slots and indicator lamps rather than a single placeholder cube.
	for side: float in [-1.0, 1.0]:
		var x := side * 5.25
		var suffix := "Left" if side < 0.0 else "Right"
		_box(self, "DiagnosticIsland_%s_Base" % suffix, Vector3(2.0, 1.18, 1.05), Vector3(x, -1.48, 1.9), graphite)
		_add_camera_box_obstacle("CameraObstacle_Diagnostic_%s" % suffix, Vector3(2.0, 1.18, 1.05), Vector3(x, -1.48, 1.9))
		_box(self, "DiagnosticIsland_%s_Fascia" % suffix, Vector3(1.86, 0.82, 0.06), Vector3(x, -1.45, 1.34), wall_panel)
		_box(self, "DiagnosticIsland_%s_DisplayHousing" % suffix, Vector3(1.76, 1.12, 0.16), Vector3(x, -0.32, 2.08), brushed)
		_box(self, "DiagnosticIsland_%s_DisplayGlass" % suffix, Vector3(1.60, 0.92, 0.035), Vector3(x, -0.30, 1.98), glass)
		_box(self, "DiagnosticIsland_%s_ScreenGlow" % suffix, Vector3(1.46, 0.025, 0.02), Vector3(x, 0.03, 1.955), cyan)
		for j in range(5):
			_box(self, "DiagnosticIsland_%s_Vent_%02d" % [suffix, j], Vector3(0.12, 0.025, 0.012), Vector3(x - 0.55 + float(j) * 0.27, -1.65, 1.29), brushed)
		for j in range(3):
			_sphere(self, "DiagnosticIsland_%s_Status_%02d" % [suffix, j], 0.045, Vector3(x - 0.42 + float(j) * 0.42, -0.91, 1.28), cyan if j == 0 else amber)
		_box(self, "DiagnosticIsland_%s_Foot" % suffix, Vector3(1.35, 0.16, 0.74), Vector3(x, -2.02, 1.9), brushed)

	_build_diagnostic_station_details(graphite, wall_panel, brushed, glass, cyan, amber)

	# Rear glass partition reveals a secondary engineering bay beyond the main room.
	_box(self, "RearBayGlassPartition", Vector3(10.8, 3.25, 0.08), Vector3(0.0, 0.35, 7.55), glass)
	for i in range(6):
		_box(self, "RearBayGlassMullion_%02d" % i, Vector3(0.055, 3.2, 0.12), Vector3(-5.0 + float(i) * 2.0, 0.35, 7.48), brushed)
	_box(self, "RearBayHeader", Vector3(11.0, 0.18, 0.20), Vector3(0.0, 2.05, 7.45), cyan)
	_box(self, "RearBayWorkbench", Vector3(7.8, 0.16, 1.0), Vector3(0.0, -1.25, 8.10), graphite)
	_add_camera_box_obstacle("CameraObstacle_RearBayWorkbench", Vector3(7.8, 0.22, 1.0), Vector3(0.0, -1.25, 8.10))
	for i in range(4):
		var x := -2.7 + float(i) * 1.8
		_box(self, "RearBayEquipment_%02d" % i, Vector3(1.25, 1.45, 0.72), Vector3(x, -0.40, 8.10), wall_panel)
		_add_camera_box_obstacle("CameraObstacle_RearEquipment_%02d" % i, Vector3(1.25, 1.45, 0.72), Vector3(x, -0.40, 8.10))
		_box(self, "RearBayEquipmentDisplay_%02d" % i, Vector3(1.04, 0.72, 0.035), Vector3(x, -0.22, 7.71), glass)
		_box(self, "RearBayEquipmentAccent_%02d" % i, Vector3(0.82, 0.025, 0.02), Vector3(x, 0.08, 7.68), cyan)

	# Entrance portal frame and layered light reveal, visible from the approach.
	for side: float in [-1.0, 1.0]:
		var portal_side := "Left" if side < 0.0 else "Right"
		_box(self, "EntrancePortalPillar_%s" % portal_side, Vector3(0.42, 5.4, 0.58), Vector3(side * 4.65, 0.52, -4.65), brushed)
		_box(self, "EntrancePortalInnerGlow_%s" % portal_side, Vector3(0.045, 4.9, 0.06), Vector3(side * 4.40, 0.52, -4.32), cyan)
	_box(self, "EntrancePortalHeader", Vector3(10.8, 0.38, 0.62), Vector3(0.0, 3.05, -4.65), graphite)
	_box(self, "EntrancePortalHeaderLight", Vector3(9.8, 0.035, 0.08), Vector3(0.0, 2.83, -4.32), amber)

	# Architectural lighting is intentionally split into broad soft pools.
	var ceiling_key := OmniLight3D.new()
	ceiling_key.name = "LabCeilingKey"
	ceiling_key.position = Vector3(0.0, 3.8, 0.0)
	ceiling_key.light_color = Color("#a8dfff")
	ceiling_key.light_energy = 1.25
	ceiling_key.omni_range = 17.0
	add_child(ceiling_key)
	var rear_fill := OmniLight3D.new()
	rear_fill.name = "LabRearFill"
	rear_fill.position = Vector3(0.0, 1.8, 6.5)
	rear_fill.light_color = Color("#167eb5")
	rear_fill.light_energy = 1.05
	rear_fill.omni_range = 11.0
	add_child(rear_fill)
	for side: float in [-1.0, 1.0]:
		var bay_light := OmniLight3D.new()
		bay_light.name = "LabBayLight_%s" % str(side)
		bay_light.position = Vector3(side * 5.0, 2.5, 1.5)
		bay_light.light_color = Color("#3ccfff")
		bay_light.light_energy = 0.8
		bay_light.omni_range = 6.0
		add_child(bay_light)

	set_meta("automotive_lab_vertical_slice", "architectural_shell_v1")
	set_meta("architectural_depth_layers", 5)
	set_meta("visual_status", "needs_godot_render_capture_and_device_review")


func _cylinder_between(parent: Node3D, node_name: String, start: Vector3, finish: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var delta := finish - start
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.92
	mesh.bottom_radius = radius
	mesh.height = delta.length()
	mesh.radial_segments = 12
	item.mesh = mesh
	item.position = (start + finish) * 0.5
	item.quaternion = Quaternion(Vector3.UP, delta.normalized())
	item.material_override = material
	parent.add_child(item)
	return item

func _build_diagnostic_station_details(graphite: Material, wall_panel: Material, brushed: Material, glass: Material, cyan: Material, amber: Material) -> void:
	# Fine-grain hardware makes each station read as service equipment, not a monolithic prop.
	var screen_dark := _material(Color("#03101c"), Color("#062c49"), 0.32, 0.18)
	var screen_blue := _material(Color("#0b4264"), Color("#087fc0"), 1.15, 0.12)
	var rubber := _material(Color("#111820"), Color("#080d13"), 0.02, 0.05)
	var steel := _material(Color("#9aabba"), Color("#41627a"), 0.14, 0.88)
	var green := _material(Color("#66f0bb"), Color("#22d995"), 2.0, 0.12)

	for side: float in [-1.0, 1.0]:
		var x := side * 5.25
		var suffix := "Left" if side < 0.0 else "Right"
		# A real display face with diagnostic information hierarchy and graph traces.
		_box(self, "Diagnostic_%s_ScreenInset" % suffix, Vector3(1.48, 0.78, 0.018), Vector3(x, -0.30, 1.952), screen_dark)
		_box(self, "Diagnostic_%s_ScreenHeader" % suffix, Vector3(1.34, 0.055, 0.012), Vector3(x, 0.015, 1.936), screen_blue)
		for row in range(3):
			var row_y := -0.10 - float(row) * 0.17
			_box(self, "Diagnostic_%s_DataLine_%02d" % [suffix, row], Vector3(0.48, 0.025, 0.012), Vector3(x - 0.39, row_y, 1.932), steel if row == 1 else screen_blue)
			_box(self, "Diagnostic_%s_DataValue_%02d" % [suffix, row], Vector3(0.22, 0.025, 0.012), Vector3(x + 0.47, row_y, 1.932), green if row == 0 else amber)
		for point in range(5):
			var px := x - 0.55 + float(point) * 0.105
			var py := -0.56 + sin(float(point) * 1.15 + side) * 0.075
			_sphere(self, "Diagnostic_%s_GraphPoint_%02d" % [suffix, point], 0.022, Vector3(px, py, 1.925), cyan)
			if point > 0:
				var prev_x := x - 0.55 + float(point - 1) * 0.105
				var prev_y := -0.56 + sin(float(point - 1) * 1.15 + side) * 0.075
				_cylinder_between(self, "Diagnostic_%s_GraphTrace_%02d" % [suffix, point], Vector3(prev_x, prev_y, 1.925), Vector3(px, py, 1.925), 0.012, cyan)

		# Physical controls: knurled selector dials, guarded buttons and labelled ports.
		for dial in range(2):
			var dx := x - 0.53 + float(dial) * 0.28
			var dial_base := _cylinder(self, "Diagnostic_%s_DialBase_%d" % [suffix, dial], 0.105, 0.075, Vector3(dx, -1.08, 1.245), graphite)
			dial_base.rotation_degrees.x = 90.0
			var dial_face := _cylinder(self, "Diagnostic_%s_DialFace_%d" % [suffix, dial], 0.073, 0.085, Vector3(dx, -1.08, 1.195), steel)
			dial_face.rotation_degrees.x = 90.0
			_box(self, "Diagnostic_%s_DialIndex_%d" % [suffix, dial], Vector3(0.018, 0.045, 0.014), Vector3(dx, -1.08, 1.145), amber)
		for button in range(3):
			var bx := x + 0.18 + float(button) * 0.22
			_cylinder(self, "Diagnostic_%s_FunctionButton_%d" % [suffix, button], 0.052, 0.055, Vector3(bx, -1.08, 1.22), green if button == 0 else cyan)
		for port in range(4):
			var px := x - 0.48 + float(port) * 0.30
			_cylinder(self, "Diagnostic_%s_ConnectorSocket_%d" % [suffix, port], 0.052, 0.035, Vector3(px, -1.72, 1.265), rubber)
			_sphere(self, "Diagnostic_%s_ConnectorPin_%d" % [suffix, port], 0.018, Vector3(px, -1.72, 1.242), steel)

		# Separate lower drawer faces and metal pulls break up the base silhouette.
		for drawer in range(2):
			var drawer_y := -1.43 - float(drawer) * 0.25
			_box(self, "Diagnostic_%s_Drawer_%d" % [suffix, drawer], Vector3(1.58, 0.19, 0.025), Vector3(x, drawer_y, 1.345), wall_panel)
			_cylinder_between(self, "Diagnostic_%s_DrawerPull_%d" % [suffix, drawer], Vector3(x - 0.16, drawer_y, 1.315), Vector3(x + 0.16, drawer_y, 1.315), 0.018, steel)

		# A short service lead visibly exits each unit and drops toward the floor.
		var cable_points := [
			Vector3(x + side * 0.66, -1.70, 1.27),
			Vector3(x + side * 0.82, -1.82, 1.22),
			Vector3(x + side * 0.90, -2.00, 1.12),
			Vector3(x + side * 0.92, -2.03, 0.82),
			Vector3(x + side * 0.78, -2.03, 0.62)
		]
		for segment in range(cable_points.size() - 1):
			_cylinder_between(self, "Diagnostic_%s_Cable_%02d" % [suffix, segment], cable_points[segment], cable_points[segment + 1], 0.026, rubber)

	# A compact rolling oscilloscope cart adds a foreground/midground silhouette.
	var cart_x := -2.55
	var cart_z := 3.05
	_box(self, "OscilloscopeCartLowerShelf", Vector3(1.05, 0.10, 0.72), Vector3(cart_x, -1.78, cart_z), graphite)
	_box(self, "OscilloscopeCartUpperShelf", Vector3(1.05, 0.10, 0.72), Vector3(cart_x, -0.78, cart_z), brushed)
	for side: float in [-1.0, 1.0]:
		for depth: float in [-1.0, 1.0]:
			var leg_x := cart_x + side * 0.43
			var leg_z := cart_z + depth * 0.27
			_cylinder_between(self, "OscilloscopeCartLeg_%s_%s" % [str(side), str(depth)], Vector3(leg_x, -1.78, leg_z), Vector3(leg_x, -0.83, leg_z), 0.035, steel)
			var wheel := _cylinder(self, "OscilloscopeCartWheel_%s_%s" % [str(side), str(depth)], 0.105, 0.075, Vector3(leg_x, -1.98, leg_z), rubber)
			wheel.rotation_degrees.z = 90.0
	_box(self, "OscilloscopeCartInstrument", Vector3(0.82, 0.62, 0.48), Vector3(cart_x, -0.40, cart_z), graphite)
	_box(self, "OscilloscopeCartDisplay", Vector3(0.68, 0.43, 0.025), Vector3(cart_x, -0.37, cart_z - 0.25), screen_dark)
	for trace in range(3):
		_box(self, "OscilloscopeTrace_%d" % trace, Vector3(0.52, 0.018, 0.012), Vector3(cart_x, -0.27 - float(trace) * 0.10, cart_z - 0.27), cyan if trace == 0 else screen_blue)
	_cylinder_between(self, "OscilloscopeProbeLead", Vector3(cart_x + 0.38, -0.58, cart_z - 0.15), Vector3(cart_x + 0.72, -1.18, cart_z - 0.30), 0.018, rubber)

