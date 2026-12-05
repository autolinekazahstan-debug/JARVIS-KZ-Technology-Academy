extends Node

const EXPRESSION_SHAPES := [
	"browDownLeft", "browDownRight", "browInnerUp",
	"browOuterUpLeft", "browOuterUpRight",
	"eyeWideLeft", "eyeWideRight", "eyeSquintLeft", "eyeSquintRight",
	"mouthSmile", "mouthFrown", "mouthPucker", "mouthPress",
	"mouthStretch", "noseSneerLeft", "noseSneerRight", "mouthUpperUp"
]

var _mesh_instances: Array[MeshInstance3D] = []

func bind_model(model_root: Node) -> void:
	_mesh_instances.clear()
	_collect_meshes(model_root)
	set_expression("neutral")
	set_blink(0.0)

func _collect_meshes(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null and mesh_instance.mesh.get_blend_shape_count() > 0:
			_mesh_instances.append(mesh_instance)
	for child in node.get_children():
		_collect_meshes(child)

func _set_shape(shape_name: String, weight: float) -> void:
	for mesh_instance in _mesh_instances:
		var mesh := mesh_instance.mesh
		if mesh == null:
			continue
		for index in range(mesh.get_blend_shape_count()):
			if String(mesh.get_blend_shape_name(index)) == shape_name:
				mesh_instance.set_blend_shape_value(index, clampf(weight, 0.0, 1.0))

func set_expression(expression: String) -> void:
	for shape_name in EXPRESSION_SHAPES:
		_set_shape(shape_name, 0.0)
	var values: Dictionary = {}
	match expression:
		"happy":
			values = {"mouthSmile": 0.42, "browInnerUp": 0.10}
		"curiosity":
			values = {"browInnerUp": 0.38, "eyeWideLeft": 0.12, "eyeWideRight": 0.12}
		"concern":
			values = {"mouthFrown": 0.22, "browDownLeft": 0.18, "browDownRight": 0.18}
		"focus":
			values = {"eyeSquintLeft": 0.10, "eyeSquintRight": 0.10, "mouthPress": 0.08}
	for shape_name in values:
		_set_shape(String(shape_name), float(values[shape_name]))

func set_blink(weight: float) -> void:
	_set_shape("eyeBlinkLeft", weight)
	_set_shape("eyeBlinkRight", weight)
