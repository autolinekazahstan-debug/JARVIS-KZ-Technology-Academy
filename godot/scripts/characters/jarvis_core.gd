extends Node3D

signal greeting_finished
signal listening_started
signal speaking_started
signal speaking_finished
signal motion_state_changed(state: String)
signal asset_load_failed(path: String)

const ANIMATION_ALIASES := {
	"idle": ["JARVIS_Idle", "Idle"],
	"greeting": ["JARVIS_Greeting", "Wave"],
	"presenting": ["JARVIS_Point", "Point"],
	"speaking": ["JARVIS_Talk", "Talk"],
	"explaining": ["JARVIS_Talk", "Talk"],
	"reacting": ["JARVIS_Cheer", "Cheer"]
}

@onready var visual_root: Node3D = $VisualRoot
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var face_controller: Node = $FaceController
@onready var lip_sync_controller: Node = $LipSyncController
@onready var audio_player: AudioStreamPlayer = $Audio

var motion_state := "idle"
var look_target := Vector3.ZERO
var breathing_intensity := 0.35
var _animation_player: AnimationPlayer

func _ready() -> void:
	animation_tree.active = false

func load_model(model_path: String) -> bool:
	if not ResourceLoader.exists(model_path):
		asset_load_failed.emit(model_path)
		return false
	var packed_scene := load(model_path) as PackedScene
	if packed_scene == null:
		asset_load_failed.emit(model_path)
		return false
	var model_instance := packed_scene.instantiate()
	visual_root.add_child(model_instance)
	_animation_player = _find_animation_player(model_instance)
	if _animation_player == null:
		model_instance.queue_free()
		asset_load_failed.emit(model_path)
		return false
	_animation_player.animation_finished.connect(_on_animation_finished)
	face_controller.call("bind_model", visual_root)
	lip_sync_controller.call("bind_model", visual_root)
	set_motion_state("greeting")
	return true

func get_animation_player() -> AnimationPlayer:
	return _animation_player

func set_motion_state(state: String) -> void:
	if not ANIMATION_ALIASES.has(state):
		return
	motion_state = state
	motion_state_changed.emit(state)
	var candidates: Array = ANIMATION_ALIASES[state]
	var played := _play_first_available(candidates)
	if not played and state != "idle":
		_play_first_available(ANIMATION_ALIASES["idle"])
	if state == "listening":
		listening_started.emit()
	elif state == "speaking":
		speaking_started.emit()

func _play_first_available(candidates: Array) -> bool:
	if not is_instance_valid(_animation_player):
		return false
	for candidate in candidates:
		var clip := StringName(candidate)
		if _animation_player.has_animation(clip):
			_animation_player.play(clip)
			return true
	return false

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name in [StringName("JARVIS_Greeting"), StringName("Wave")]:
		greeting_finished.emit()
		set_motion_state("idle")
	elif animation_name in [StringName("JARVIS_Point"), StringName("Point")]:
		set_motion_state("idle")
	elif animation_name in [StringName("JARVIS_Talk"), StringName("Talk")]:
		speaking_finished.emit()
		set_motion_state("idle")

func set_expression(expression: String) -> void:
	face_controller.call("set_expression", expression)

func set_blink(weight: float) -> void:
	face_controller.call("set_blink", weight)

func set_viseme(viseme: String, weight: float) -> void:
	lip_sync_controller.call("set_viseme", viseme, weight)

func set_breathing_intensity(value: float) -> void:
	breathing_intensity = clampf(value, 0.0, 1.0)

func set_look_target(target: Vector3) -> void:
	look_target = target

func play_voice(stream: AudioStream) -> void:
	audio_player.stream = stream
	audio_player.play()
	set_motion_state("speaking")

func stop_voice() -> void:
	audio_player.stop()
	lip_sync_controller.call("clear_visemes")
	set_motion_state("idle")
