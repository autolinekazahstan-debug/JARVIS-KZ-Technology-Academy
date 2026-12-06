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
	# Landscape TEYES CC3-inspired head unit: real 16:9 hardware proportions,
	# a thin machined bezel, left-side capacitive controls and a modern launcher.
	var chassis := _material(Color("#101820"), Color("#102b40"), 0.12, 0.92)
	var bezel := _material(Color("#293541"), Color("#1b6a91"), 0.16, 0.82)
	var glass := _material(Color("#020914"), Color("#063d69"), 0.42, 0.18)
	var cyan := _material(Color("#21c8ff"), Color("#13aaff"), 2.0, 0.25)
	var white := _material(Color("#e8f5ff"), Color("#8ccfff"), 0.12)
	var muted := _material(Color("#8ea7bd"), Color("#31536e"), 0.08)
	var gold := _material(Color("#e9b86b"), Color("#b77b2e"), 0.42, 0.35)
	var panel := _material(Color("#101f30"), Color("#0b4268"), 0.24, 0.22)

	# CC3 body is a wide, shallow 10-inch class head unit, not a vertical cabinet.
	_box(self, "HeadUnitRearHousing", Vector3(8.55, 5.05, 0.34), Vector3(0.0, 0.0, 1.05), chassis)
	_box(self, "HeadUnitBezel", Vector3(8.42, 4.92, 0.12), Vector3(0.0, 0.0, 0.82), bezel)
	_box(self, "HeadUnitScreen", Vector3(8.12, 4.58, 0.055), Vector3(0.0, 0.0, 0.735), glass)
	_box(self, "HeadUnitScreenGlow", Vector3(8.00, 4.46, 0.012), Vector3(0.0, 0.0, 0.700), _material(Color("#071a2d"), Color("#082e50"), 0.20))

	# Manufacturer marking and the characteristic left control strip.
	_add_screen_label("HeadUnitTeyesBadge", "TEYES  CC3", Vector3(-3.72, 2.39, 0.69), 17, white)
	var power_ring := _torus(self, "HeadUnitPowerRing", 0.075, 0.095, Vector3(-4.16, 0.72, 0.69), cyan)
	power_ring.rotation.x = PI * 0.5
	_sphere(self, "HeadUnitHomeButton", 0.065, Vector3(-4.16, 0.20, 0.69), white)
	_sphere(self, "HeadUnitBackButton", 0.050, Vector3(-4.16, -0.25, 0.69), muted)
	_sphere(self, "HeadUnitVolumeButton", 0.050, Vector3(-4.16, -0.70, 0.69), muted)

	# Status bar.
	_box(self, "HeadUnitStatusBar", Vector3(7.78, 0.30, 0.025), Vector3(0.0, 2.05, 0.675), _material(Color("#0b1d30"), Color("#0b5b88"), 0.38))
	_add_screen_label("HeadUnitClock", "09:41", Vector3(-3.70, 2.05, 0.64), 18, white)
	_add_screen_label("HeadUnitStatus", "4G     Wi-Fi     BT     18°     78%", Vector3(1.25, 2.05, 0.64), 15, muted)

	# Three real dashboard widgets: music, dynamic driving visual and speed.
	_box(self, "HeadUnitMusicCard", Vector3(2.18, 1.38, 0.035), Vector3(-2.82, 0.92, 0.655), panel)
	_sphere(self, "HeadUnitAlbumArt", 0.34, Vector3(-3.52, 0.90, 0.615), _material(Color("#244a77"), Color("#5c4dff"), 0.8))
	_add_screen_label("HeadUnitMusicLabel", "МУЗЫКА", Vector3(-3.18, 1.43, 0.615), 15, cyan)
	_add_screen_label("HeadUnitTrackTitle", "Сейчас играет", Vector3(-3.18, 0.98, 0.615), 16, white)
	_add_screen_label("HeadUnitTrackSubtitle", "Bluetooth • Плеер", Vector3(-3.18, 0.62, 0.615), 12, muted)

	_box(self, "HeadUnitDrivingCard", Vector3(3.20, 1.38, 0.035), Vector3(0.0, 0.92, 0.655), _material(Color("#07172a"), Color("#0b4f91"), 0.52, 0.20))
	_box(self, "HeadUnitRoadHorizon", Vector3(2.92, 0.018, 0.018), Vector3(0.0, 0.55, 0.625), cyan)
	for road_index in range(5):
		var road_line := _box(self, "HeadUnitRoadLight_%d" % road_index, Vector3(0.025, 0.82, 0.018), Vector3(-1.15 + float(road_index) * 0.57, 0.98, 0.62), cyan if road_index % 2 == 0 else gold)
		road_line.rotation.z = -0.28 + float(road_index) * 0.14
	# Small stylised vehicle silhouette inside the driving widget.
	_box(self, "HeadUnitCarBody", Vector3(1.02, 0.22, 0.10), Vector3(0.0, 0.72, 0.57), _material(Color("#172b43"), Color("#178bff"), 0.55, 0.68))
	_box(self, "HeadUnitCarCabin", Vector3(0.58, 0.20, 0.09), Vector3(0.0, 0.91, 0.565), _material(Color("#31516b"), Color("#2a9cff"), 0.55, 0.48))
	for wheel_index in range(2):
		var wheel := _cylinder(self, "HeadUnitCarWheel_%d" % wheel_index, 0.105, 0.08, Vector3(-0.32 + float(wheel_index) * 0.64, 0.61, 0.56), _material(Color("#02060d"), Color("#0b1728"), 0.10, 0.35))
		wheel.rotation.x = PI * 0.5

	_box(self, "HeadUnitSpeedCard", Vector3(2.12, 1.38, 0.035), Vector3(2.72, 0.92, 0.655), panel)
	_add_screen_label("HeadUnitSpeedTitle", "СКОРОСТЬ", Vector3(2.05, 1.43, 0.615), 14, muted)
	_add_screen_label("HeadUnitSpeedValue", "0", Vector3(2.18, 0.88, 0.615), 38, white)
	_add_screen_label("HeadUnitSpeedUnit", "км/ч", Vector3(2.80, 0.86, 0.615), 14, cyan)
	_add_screen_label("HeadUnitTemperature", "18°   •   GPS", Vector3(2.10, 0.48, 0.615), 12, muted)

	# Six touchable launcher apps in one clean horizontal row.
	var actions := [
		{"id":"wifi", "title":"Wi-Fi", "subtitle":"Сеть", "x":-3.12, "tone":cyan},
		{"id":"bluetooth", "title":"Bluetooth", "subtitle":"Телефон", "x":-1.87, "tone":cyan},
		{"id":"navigation", "title":"Карты", "subtitle":"Навигация", "x":-0.62, "tone":gold},
		{"id":"media", "title":"Музыка", "subtitle":"Медиаплеер", "x":0.62, "tone":cyan},
		{"id":"settings", "title":"Настройки", "subtitle":"Система", "x":1.87, "tone":muted},
		{"id":"diagnostics", "title":"Авто", "subtitle":"Диагностика", "x":3.12, "tone":gold}
	]
	for i in range(actions.size()):
		var action: Dictionary = actions[i]
		var x := float(action.x)
		_box(self, "HeadUnitTile_%d" % i, Vector3(1.08, 0.86, 0.045), Vector3(x, -0.48, 0.655), _material(Color("#10263a"), Color("#0b527a"), 0.32, 0.28))
		_box(self, "HeadUnitTileAccent_%d" % i, Vector3(0.76, 0.025, 0.018), Vector3(x, -0.13, 0.625), action.tone)
		_add_screen_label("HeadUnitTileTitle_%d" % i, str(action.title), Vector3(x - 0.45, -0.42, 0.615), 14, white)
		_add_screen_label("HeadUnitTileSubtitle_%d" % i, str(action.subtitle), Vector3(x - 0.45, -0.68, 0.615), 10, muted)
		_add_cockpit_touchpoint(str(action.id), str(action.title), Vector3(x, -0.48, 0.56), action.tone)

	# Persistent now-playing strip and restrained bottom navigation.
	_box(self, "HeadUnitNowPlaying", Vector3(7.72, 0.38, 0.035), Vector3(0.0, -1.42, 0.655), _material(Color("#0d2032"), Color("#0c527c"), 0.24, 0.28))
	_add_screen_label("HeadUnitNowPlayingLabel", "▶   СЕЙЧАС ИГРАЕТ     •     Bluetooth     •     Эквалайзер", Vector3(-3.62, -1.42, 0.615), 13, white)
	_box(self, "HeadUnitPlaybackBar", Vector3(2.15, 0.018, 0.018), Vector3(2.58, -1.42, 0.625), cyan)
	_box(self, "HeadUnitBottomDock", Vector3(7.78, 0.28, 0.025), Vector3(0.0, -1.96, 0.655), _material(Color("#091827"), Color("#0a4164"), 0.25))
	_add_screen_label("HeadUnitDockLabel", "ГЛАВНАЯ       ПРИЛОЖЕНИЯ       ЗВУК       ЭКРАН", Vector3(-1.78, -1.96, 0.62), 12, muted)
	_box(self, "HeadUnitTopTrim", Vector3(7.72, 0.018, 0.018), Vector3(0.0, 2.29, 0.668), _material(Color("#6d879b"), Color("#2c9dcc"), 0.35, 0.9))
	_box(self, "HeadUnitBottomTrim", Vector3(7.72, 0.018, 0.018), Vector3(0.0, -2.30, 0.668), _material(Color("#526b7e"), Color("#1a7099"), 0.25, 0.9))
	_sphere(self, "HeadUnitStatusLed", 0.035, Vector3(3.82, 2.05, 0.645), _material(Color("#69e7ff"), Color("#26caff"), 2.5))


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
	label.font_size = size
	label.pixel_size = 0.0035
	label.position = position
	label.modulate = Color("#eaf6ff")
	label.outline_size = 4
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
	# Clear teaching props for the hub, Alice speaker and universal remote.
	var hub_body := _material(Color("#e7f1f7"), Color("#57cfff"), 0.35, 0.28)
	var hub_glass := _material(Color("#061525"), Color("#20bfff"), 1.35, 0.2)
	_box(self, "SmartHomeHubBody", Vector3(0.78, 0.92, 0.34), Vector3(1.95, 0.45, 0.92), hub_body)
	_box(self, "SmartHomeHubDisplay", Vector3(0.54, 0.42, 0.025), Vector3(1.95, 0.50, 0.735), hub_glass)
	_sphere(self, "SmartHomeHubStatus", 0.055, Vector3(1.95, 0.12, 0.72), _material(Color("#79eaff"), Color("#28cfff"), 2.8))
	_cylinder(self, "AliceSpeakerBody", 0.28, 0.72, Vector3(-2.45, -0.45, 0.82), _material(Color("#dbe6ee"), Color("#56cfff"), 0.3, 0.18))
	_torus(self, "AliceSpeakerHalo", 0.20, 0.235, Vector3(-2.45, -0.45, 0.82), _material(Color("#54dfff"), Color("#27cfff"), 1.6))
	_box(self, "SmartIRRemoteBody", Vector3(0.34, 1.08, 0.16), Vector3(0.85, -1.0, 0.82), _material(Color("#202d3a"), Color("#1c78a5"), 0.35, 0.45))
	for button_index in range(4):
		_sphere(self, "SmartIRRemoteButton_%d" % button_index, 0.055, Vector3(0.85, -0.62 - button_index * 0.20, 0.72), _material(Color("#9fe9ff"), Color("#32bfff"), 1.8))
	for node_index in range(4):
		var node_x := -1.45 + float(node_index) * 0.92
		_sphere(self, "SmartHomeStatusNode_%d" % node_index, 0.075, Vector3(node_x, 1.55, 1.18), _material(Color("#b9edff"), Color("#39cfff"), 2.0))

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
