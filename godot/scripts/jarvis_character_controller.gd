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

func _process(delta: float) -> void:
	_elapsed += delta
	if _state_duration >= 0.0:
		_state_elapsed += delta
		if _state_elapsed >= _state_duration:
			set_state(State.IDLE)

	var hover := sin(_elapsed * hover_speed) * hover_amplitude
	visual_root.position = _rest_position + Vector3.UP * hover
	visual_root.rotation.y = sin(_elapsed * 0.52) * idle_yaw_amplitude
	var target_pitch := _state_pitch()
	visual_root.rotation.x = lerpf(visual_root.rotation.x, target_pitch, minf(delta * 4.0, 1.0))

func set_state(next_state: State, duration: float = -1.0) -> void:
	if current_state == next_state and duration < 0.0:
		return
	current_state = next_state
	_state_elapsed = 0.0
	_state_duration = duration
	state_changed.emit(current_state)

func greet() -> void:
	set_state(State.GREETING, 1.35)

func set_listening(enabled: bool) -> void:
	set_state(State.LISTENING if enabled else State.IDLE)

func think() -> void:
	set_state(State.THINKING, 1.8)

func celebrate_success() -> void:
	set_state(State.SUCCESS, 1.1)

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
