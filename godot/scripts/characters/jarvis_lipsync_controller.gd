extends Node

const VISEME_SHAPES := [
	"viseme_PP", "viseme_FF", "viseme_TH", "viseme_DD",
	"viseme_kk", "viseme_CH", "viseme_SS", "viseme_nn",
	"viseme_RR", "viseme_aa", "viseme_E", "viseme_I",
	"viseme_O", "viseme_U"
]

const VISEME_ALIASES := {
	"SIL": "",
	"A": "viseme_aa",
	"E": "viseme_E",
	"I": "viseme_I",
	"O": "viseme_O",
	"U": "viseme_U",
	"M": "viseme_PP",
	"B": "viseme_PP",
	"P": "viseme_PP",
	"F": "viseme_FF",
	"V": "viseme_FF",
	"TH": "viseme_TH",
	"D": "viseme_DD",
	"T": "viseme_DD",
	"K": "viseme_kk",
	"G": "viseme_kk",
	"CH": "viseme_CH",
	"SH": "viseme_CH",
	"S": "viseme_SS",
	"Z": "viseme_SS",
	"N": "viseme_nn",
	"L": "viseme_nn",
	"R": "viseme_RR"
}

var _mesh_instances: Array[MeshInstance3D] = []

func bind_model(model_root: Node) -> void:
	_mesh_instances.clear()
	_collect_meshes(model_root)
	clear_visemes()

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

func clear_visemes() -> void:
	for shape_name in VISEME_SHAPES:
		_set_shape(shape_name, 0.0)

func set_viseme(viseme: String, weight: float) -> void:
	clear_visemes()
	var key := viseme.to_upper()
	var shape_name := String(VISEME_ALIASES.get(key, viseme if VISEME_SHAPES.has(viseme) else ""))
	if not shape_name.is_empty():
		_set_shape(shape_name, weight)
