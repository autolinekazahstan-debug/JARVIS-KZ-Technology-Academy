extends Node3D
class_name JarvisCharacterController

## Runtime controller for the approved JARVIS EON model.
## Assign the approved GLB scene to model_scene in the Inspector when the asset is ready.
## The controller deliberately does not generate substitute geometry.

enum State {
	IDLE,
	GREETING,
	LISTENING,
	THINKING,
	SUCCESS
}

signal state_changed(new_state: State)

@export var model_scene: PackedScene
@export_range(0.0, 0.15, 0.005) var hover_amplitude := 0.035
@export_range(0.1, 3.0, 0.05) var hover_speed := 1.25
@export_range(0.0, 0.2, 0.005) var idle_yaw_amplitude := 0.055

@onready var visual_root: Node3D = $VisualRoot

var current_state: State = State.IDLE
var _elapsed := 0.0
var _state_elapsed := 0.0
var _state_duration := -1.0
var _rest_position := Vector3.ZERO
var _gesture_phase := 0.0

func _ready() -> void:
	_rest_position = visual_root.position
	if model_scene != null:
		var model := model_scene.instantiate()
		if model is Node3D:
			visual_root.add_child(model)
		else:
			push_error("JARVIS model scene root must be Node3D.")
			model.queue_free()
	else:
		push_warning("JARVIS EON model is not assigned yet. No substitute character geometry will be shown.")
	_apply_model_expression()

func _apply_model_expression() -> void:
	var model := visual_root.get_node_or_null("JarvisEONModel")
	if model == null or not model.has_method("set_expression"):
		return
	match current_state:
		State.GREETING:
			model.call("set_expression", "friendly")
		State.LISTENING:
			model.call("set_expression", "listening")
		State.THINKING:
			model.call("set_expression", "thinking")
		State.SUCCESS:
			model.call("set_expression", "success")
		_:
			model.call("set_expression", "idle")

func _process(delta: float) -> void:
	_elapsed += delta
	if _state_duration >= 0.0:
		_state_elapsed += delta
		if _state_elapsed >= _state_duration:
			set_state(State.IDLE)

	var hover := sin(_elapsed * hover_speed) * hover_amplitude
	var drift := sin(_elapsed * 0.38) * 0.018
	visual_root.position = _rest_position + Vector3( drift, hover, 0.0)
	var target_yaw := sin(_elapsed * 0.52) * idle_yaw_amplitude + _state_yaw()
	var target_pitch := _state_pitch()
	var target_roll := _state_roll()
	visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, minf(delta * 2.8, 1.0))
	visual_root.rotation.x = lerpf(visual_root.rotation.x, target_pitch, minf(delta * 3.2, 1.0))
	visual_root.rotation.z = lerpf(visual_root.rotation.z, target_roll, minf(delta * 3.0, 1.0))

func set_state(next_state: State, duration: float = -1.0) -> void:
	if current_state == next_state and duration < 0.0:
		return
	current_state = next_state
	_state_elapsed = 0.0
	_state_duration = duration
	_apply_model_expression()
	state_changed.emit(current_state)

func greet() -> void:
	set_state(State.GREETING, 1.35)

func set_listening(enabled: bool) -> void:
	set_state(State.LISTENING if enabled else State.IDLE)

func think() -> void:
	set_state(State.THINKING, 1.8)

func celebrate_success() -> void:
	set_state(State.SUCCESS, 1.1)

func _state_yaw() -> float:
	match current_state:
		State.GREETING:
			return sin(_state_elapsed * 4.2) * 0.13
		State.LISTENING:
			return sin(_elapsed * 1.4) * 0.035
		State.THINKING:
			return sin(_state_elapsed * 2.0) * 0.11
		State.SUCCESS:
			return sin(_state_elapsed * 5.0) * 0.16
		_:
			return 0.0

func _state_roll() -> float:
	match current_state:
		State.GREETING:
			return sin(_state_elapsed * 4.2) * 0.045
		State.THINKING:
			return 0.035
		State.SUCCESS:
			return sin(_state_elapsed * 5.0) * 0.055
		_:
			return 0.0

func _state_pitch() -> float:
	match current_state:
		State.GREETING:
			return -0.09
		State.LISTENING:
			return 0.035
		State.THINKING:
			return -0.025
		State.SUCCESS:
			return -0.06
		_:
			return 0.0
