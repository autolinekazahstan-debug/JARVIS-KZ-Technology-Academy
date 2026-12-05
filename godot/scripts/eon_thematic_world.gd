extends Node3D
class_name EONThematicWorld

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
	var body := _material(Color("#172b3b"), Color("#0b5e8d"), 0.55, 0.78)
	var glass := _material(Color("#071522"), Color("#168dca"), 0.8, 0.3)
	var rubber := _material(Color("#05080d"), Color.BLACK, 0.0, 0.0)
	var metal := _material(Color("#8799a8"), Color("#3d9bc8"), 0.22, 0.9)
	_box(self, "VehicleLowerBody", Vector3(5.2, 0.72, 2.15), Vector3(0.0, -0.95, 1.0), body)
	_box(self, "VehicleCabin", Vector3(3.0, 1.15, 1.82), Vector3(0.0, -0.12, 1.1), glass)
	for side in [-1.0, 1.0]:
		for axle in [-1.65, 1.65]:
			var wheel := _cylinder(self, "VehicleWheel", 0.53, 0.28, Vector3(axle, -1.15, 0.0 + side * 1.12), rubber)
			wheel.rotation_degrees.z = 90.0
			var hub := _cylinder(self, "WheelHub", 0.23, 0.3, Vector3(axle, -1.15, 0.0 + side * 1.12), metal)
			hub.rotation_degrees.z = 90.0
	_box(self, "Dashboard", Vector3(3.7, 0.42, 0.72), Vector3(0.0, 0.62, -0.12), body)
	_box(self, "InfotainmentScreenFrame", Vector3(1.45, 0.9, 0.12), Vector3(0.0, 1.18, -0.48), metal)
	_box(self, "InfotainmentScreen", Vector3(1.27, 0.72, 0.05), Vector3(0.0, 1.18, -0.39), _material(Color("#04101d"), Color("#16bfff"), 2.1))
	_sphere(self, "BluetoothSignal", 0.12, Vector3(-0.44, 1.2, -0.32), _material(Color("#55dfff"), Color("#2ccfff"), 3.0))
	_sphere(self, "NavigationSignal", 0.12, Vector3(0.0, 1.2, -0.32), _material(Color("#55dfff"), Color("#2ccfff"), 3.0))
	_sphere(self, "SettingsSignal", 0.12, Vector3(0.44, 1.2, -0.32), _material(Color("#55dfff"), Color("#2ccfff"), 3.0))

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
		link.look_at(points[next], Vector3.UP)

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
