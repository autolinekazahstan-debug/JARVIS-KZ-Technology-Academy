extends Node3D
class_name NeonRiggedModelController

## Drives the imported, locally-built NEON glTF rig.
## All geometry, materials, skeleton and animation clips are in neon_character.glb.

var _animation_player: AnimationPlayer
var _active_clip := ""

func _ready() -> void:
	_animation_player = find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _animation_player == null:
		push_error("NEON rigged GLB is missing its imported AnimationPlayer")
		return
	_play_clip("Idle")

func set_expression(expression: String) -> void:
	var clip := "Idle"
	match expression.to_lower():
		"friendly", "greeting":
			clip = "Greeting"
		"listening":
			clip = "Listening"
		"thinking":
			clip = "Thinking"
		"success":
			clip = "Success"
	_play_clip(clip)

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
