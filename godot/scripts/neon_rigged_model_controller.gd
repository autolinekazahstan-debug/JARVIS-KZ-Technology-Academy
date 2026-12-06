extends Node3D
class_name NeonRiggedModelController

## Drives the imported, locally-built NEON glTF rig and its facial blend shapes.

var _animation_player: AnimationPlayer
var _active_clip := ""
var _eye_meshes: Array[MeshInstance3D] = []
var _blink_timer: Timer

func _ready() -> void:
	_animation_player = find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _animation_player == null:
		push_error("NEON rigged GLB is missing its imported AnimationPlayer")
		return
	for candidate in find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := candidate as MeshInstance3D
		if mesh_instance != null and mesh_instance.get_blend_shape_count() > 0:
			_eye_meshes.append(mesh_instance)
	_apply_eye_expression("idle")
	_play_clip("Idle")
	_blink_timer = Timer.new()
	_blink_timer.name = "NEONEyeBlinkTimer"
	_blink_timer.wait_time = 4.8
	_blink_timer.one_shot = false
	add_child(_blink_timer)
	_blink_timer.timeout.connect(_blink_eyes)
	_blink_timer.start()

func set_expression(expression: String) -> void:
	var normalized := expression.to_lower()
	var clip := "Idle"
	match normalized:
		"friendly", "greeting":
			clip = "Greeting"
		"listening":
			clip = "Listening"
		"thinking":
			clip = "Thinking"
		"success":
			clip = "Success"
	_apply_eye_expression(normalized)
	_play_clip(clip)

func _apply_eye_expression(expression: String) -> void:
	var soft_squint := 0.0
	var bright_wide := 0.0
	match expression:
		"friendly", "greeting":
			bright_wide = 0.16
		"listening":
			soft_squint = 0.14
		"thinking":
			soft_squint = 0.30
		"success":
			bright_wide = 0.34
	for eye in _eye_meshes:
		var blink_index := eye.find_blend_shape_by_name("Blink")
		var squint_index := eye.find_blend_shape_by_name("Soft_Squint")
		var wide_index := eye.find_blend_shape_by_name("Bright_Wide")
		if blink_index >= 0:
			eye.set_blend_shape_value(blink_index, 0.0)
		if squint_index >= 0:
			eye.set_blend_shape_value(squint_index, soft_squint)
		if wide_index >= 0:
			eye.set_blend_shape_value(wide_index, bright_wide)

func _blink_eyes() -> void:
	for eye in _eye_meshes:
		var blink_index := eye.find_blend_shape_by_name("Blink")
		if blink_index < 0:
			continue
		var tween := create_tween()
		var setter := Callable(self, "_set_eye_blend_value").bind(eye, blink_index)
		tween.tween_method(setter, 0.0, 1.0, 0.075)
		tween.tween_method(setter, 1.0, 0.0, 0.11)

func _set_eye_blend_value(value: float, eye: MeshInstance3D, index: int) -> void:
	if is_instance_valid(eye):
		eye.set_blend_shape_value(index, value)

func _play_clip(requested: String) -> void:
	if _animation_player == null:
		return
	var resolved := ""
	for candidate in _animation_player.get_animation_list():
		if candidate == requested or candidate.ends_with("/" + requested) or candidate.ends_with("|" + requested):
			resolved = candidate
			break
	if resolved.is_empty():
		push_warning("NEON animation clip is missing: " + requested)
		return
	if _active_clip == resolved and _animation_player.is_playing():
		return
	_active_clip = resolved
	_animation_player.play(resolved, 0.22)
