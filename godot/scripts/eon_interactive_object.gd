extends Node3D
class_name EONInteractiveObject

signal selected(object_id: String)

@export var object_id := ""
@export var display_name := ""
@export var highlight_node_name := ""
@export_range(0.6, 4.0, 0.1) var focus_distance := 1.7
@export_range(0.12, 1.5, 0.02) var hit_radius := 0.38

var _interaction_area: Area3D
var _highlight_material: StandardMaterial3D
var _highlight_target: Node3D

func _ready() -> void:
	name = "Hotspot_" + object_id
	_highlight_material = StandardMaterial3D.new()
	_highlight_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_highlight_material.albedo_color = Color(0.12, 0.72, 1.0, 0.18)
	_highlight_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_highlight_material.emission_enabled = true
	_highlight_material.emission = Color("#38cfff")
	_highlight_material.emission_energy_multiplier = 0.8

	var parent_node := get_parent() as Node3D
	if parent_node != null:
		if highlight_node_name.is_empty():
			_highlight_target = parent_node
		else:
			_highlight_target = parent_node.get_node_or_null(highlight_node_name) as Node3D
	_interaction_area = Area3D.new()
	_interaction_area.name = "InteractionArea"
	_interaction_area.input_ray_pickable = true
	_interaction_area.collision_layer = 1
	_interaction_area.collision_mask = 0
	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape"
	var sphere := SphereShape3D.new()
	sphere.radius = hit_radius
	collision.shape = sphere
	_interaction_area.add_child(collision)
	_interaction_area.input_event.connect(_on_interaction_input)
	add_child(_interaction_area)

func set_highlighted(enabled: bool) -> void:
	var target := _highlight_target if is_instance_valid(_highlight_target) else self
	if target is MeshInstance3D:
		(target as MeshInstance3D).material_overlay = _highlight_material if enabled else null
	for candidate in target.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := candidate as MeshInstance3D
		if mesh_instance != null:
			mesh_instance.material_overlay = _highlight_material if enabled else null

func get_focus_distance() -> float:
	return focus_distance

func _on_interaction_input(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_index: int) -> void:
	if event is InputEventScreenTouch and event.pressed:
		selected.emit(object_id)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		selected.emit(object_id)
