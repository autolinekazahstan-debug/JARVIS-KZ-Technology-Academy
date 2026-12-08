extends Node3D
class_name EONFreeLookCamera

## Shared first-person camera rig for every thematic world.
## Left-side touch drag moves; right-side drag looks around.
## Desktop: WASD/arrows move, mouse drag looks, Esc releases mouse.

signal focus_requested(target: Node3D)

@export var move_speed := 3.8
@export var look_sensitivity := 0.0032
@export var pitch_limit_degrees := 78.0
@export var room_half_width := 8.1
@export var room_min_z := -7.2
@export var room_max_z := 8.2
@export var eye_height := -0.48
@export var spawn_position_x := 0.0

var _yaw := PI
var _pitch := 0.0
var _look_touch := -1
var _move_touch := -1
var _move_vector := Vector2.ZERO
var _move_touch_start := Vector2.ZERO
var _look_touch_start := Vector2.ZERO
var _move_touch_moved := false
var _look_touch_moved := false
var _camera: Camera3D
var _body_shape := CapsuleShape3D.new()
var _guided_tween: Tween
var _guided_look_tween: Tween
var _dragging_mouse := false
var _touch_start := Vector2.ZERO
var _touch_moved := false

func _ready() -> void:
	name = "NEONFirstPersonCameraRig"
	position = Vector3(spawn_position_x, eye_height, room_min_z + 0.8)
	_camera = Camera3D.new()
	_camera.name = "PlayerViewCamera"
	_camera.current = true
	_camera.fov = 72.0
	_camera.near = 0.06
	_camera.far = 80.0
	add_child(_camera)
	# A camera-height capsule prevents the player view from clipping through authored obstacles.
	_body_shape.radius = 0.20
	_body_shape.height = 1.25
	rotation.y = _yaw
	_camera.rotation.x = _pitch
	set_process(true)
	set_process_unhandled_input(true)

func _process(delta: float) -> void:
	var keyboard := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		keyboard.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		keyboard.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		keyboard.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		keyboard.y -= 1.0
	var movement := _move_vector + keyboard
	if movement.length_squared() > 1.0:
		movement = movement.normalized()
	if movement.length_squared() > 0.0001 and _guided_tween != null and _guided_tween.is_running():
		_guided_tween.kill()
		if _guided_look_tween != null and _guided_look_tween.is_running():
			_guided_look_tween.kill()
	if movement.length_squared() > 0.0001:
		var forward := -global_transform.basis.z.normalized()
		var right := global_transform.basis.x.normalized()
		var travel := (right * movement.x + forward * movement.y) * move_speed * delta
		var candidate := position + Vector3(travel.x, 0.0, travel.z)
		if _can_occupy(candidate):
			position = candidate
		else:
			# Resolve each axis separately so the camera can slide along a wall.
			var x_candidate := position + Vector3(travel.x, 0.0, 0.0)
			if _can_occupy(x_candidate):
				position.x = x_candidate.x
			var z_candidate := position + Vector3(0.0, 0.0, travel.z)
			if _can_occupy(z_candidate):
				position.z = z_candidate.z
	clamp_to_room_bounds()

## Keep the rig inside the authored room envelope, independent of movement or physics.
## This is also used by guided movement and deterministic boundary tests.
func clamp_to_room_bounds() -> void:
	position.x = clampf(position.x, -room_half_width, room_half_width)
	position.z = clampf(position.z, room_min_z, room_max_z)
	position.y = eye_height

func _can_occupy(local_position: Vector3) -> bool:
	var world_parent := get_parent() as Node3D
	if world_parent == null:
		return false
	var target_transform := global_transform
	target_transform.origin = world_parent.to_global(local_position)
	var shape_transform := target_transform * Transform3D(Basis(), Vector3(0.0, -0.42, 0.0))
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _body_shape
	query.transform = shape_transform
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.margin = 0.02
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_screen_touch(event)
	elif event is InputEventScreenDrag:
		_handle_screen_drag(event)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_dragging_mouse = event.pressed
			if event.pressed:
				_touch_start = event.position
				_touch_moved = false
			elif not _touch_moved:
				_try_focus(event.position)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and _dragging_mouse:
		_apply_look(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _handle_screen_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if event.position.x < get_viewport().get_visible_rect().size.x * 0.5 and _move_touch == -1:
			_move_touch = event.index
			_move_touch_start = event.position
			_move_touch_moved = false
			_move_vector = Vector2.ZERO
		elif _look_touch == -1:
			_look_touch = event.index
			_look_touch_start = event.position
			_look_touch_moved = false
	else:
		if event.index == _move_touch:
			_move_touch = -1
			_move_vector = Vector2.ZERO
			if not _move_touch_moved:
				_try_focus(event.position)
		elif event.index == _look_touch:
			_look_touch = -1
			if not _look_touch_moved:
				_try_focus(event.position)

func _handle_screen_drag(event: InputEventScreenDrag) -> void:
	if event.index == _move_touch:
		var half := get_viewport().get_visible_rect().size.x * 0.5
		var relative := event.position - _move_touch_start
		_move_vector = Vector2(clampf(relative.x / maxf(70.0, half * 0.34), -1.0, 1.0),
			clampf(-relative.y / 150.0, -1.0, 1.0))
		if relative.length() > 12.0:
			_move_touch_moved = true
	elif event.index == _look_touch:
		_apply_look(event.relative)
		if event.relative.length() > 3.0:
			_look_touch_moved = true

func _apply_look(relative: Vector2) -> void:
	if _guided_look_tween != null and _guided_look_tween.is_running():
		_guided_look_tween.kill()
	_yaw -= relative.x * look_sensitivity
	_pitch = clampf(_pitch - relative.y * look_sensitivity,
		-deg_to_rad(pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))
	rotation.y = _yaw
	_camera.rotation.x = _pitch

func _try_focus(screen_position: Vector2) -> void:
	var origin := _camera.project_ray_origin(screen_position)
	var direction := _camera.project_ray_normal(screen_position)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 35.0)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var collider := hit.get("collider") as Node
	if collider == null:
		return
	var target := collider as Node3D
	var ancestor := collider
	while ancestor != null:
		if ancestor.has_method("set_highlighted") or ancestor.has_signal("selected"):
			target = ancestor as Node3D
			break
		ancestor = ancestor.get_parent()
	if target != null:
		focus_requested.emit(target)

## Smoothly approach a world-space point while keeping the camera inside the room.
func move_to_world_point(target: Vector3, duration := 1.1) -> void:
	var world_parent := get_parent() as Node3D
	if world_parent == null:
		return
	var local_target := world_parent.to_local(target)
	local_target.y = eye_height
	local_target.x = clampf(local_target.x, -room_half_width, room_half_width)
	local_target.z = clampf(local_target.z, room_min_z, room_max_z)
	if _guided_tween != null and _guided_tween.is_running():
		_guided_tween.kill()
	var start_position := position
	_guided_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_guided_tween.tween_method(Callable(self, "_apply_guided_position").bind(start_position, local_target), 0.0, 1.0, maxf(0.1, duration))

func _apply_guided_position(progress: float, start_position: Vector3, target_position: Vector3) -> void:
	var candidate := start_position.lerp(target_position, progress)
	if _can_occupy(candidate):
		position = candidate
	else:
		if _guided_tween != null and _guided_tween.is_running():
			_guided_tween.kill()

## Guide the camera to a safe viewing distance and turn it toward the selected object.
func guide_to_node(target: Node3D, distance := 1.7, duration := 1.1) -> void:
	if not is_instance_valid(target):
		return
	var away := global_position - target.global_position
	away.y = 0.0
	if away.length_squared() < 0.001:
		away = Vector3(0.0, 0.0, -1.0)
	var destination := target.global_position + away.normalized() * maxf(0.9, distance)
	move_to_world_point(destination, duration)

	var look_direction := target.global_position - destination
	if look_direction.length_squared() < 0.0001:
		return
	look_direction = look_direction.normalized()
	var target_yaw := atan2(-look_direction.x, -look_direction.z)
	var horizontal_length := Vector2(look_direction.x, look_direction.z).length()
	var target_pitch := clampf(atan2(look_direction.y, horizontal_length),
		-deg_to_rad(pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))
	if _guided_look_tween != null and _guided_look_tween.is_running():
		_guided_look_tween.kill()
	var start_yaw := _yaw
	var start_pitch := _pitch
	_guided_look_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_guided_look_tween.tween_method(
		Callable(self, "_apply_guided_rotation").bind(start_yaw, target_yaw, start_pitch, target_pitch),
		0.0, 1.0, maxf(0.1, duration)
	)

func _apply_guided_rotation(progress: float, start_yaw: float, target_yaw: float, start_pitch: float, target_pitch: float) -> void:
	_yaw = lerp_angle(start_yaw, target_yaw, progress)
	_pitch = lerpf(start_pitch, target_pitch, progress)
	rotation.y = _yaw
	_camera.rotation.x = _pitch

## Backward-compatible alias used by existing guided lesson callers.
func approach_node(target: Node3D, distance := 1.7, duration := 1.1) -> void:
	guide_to_node(target, distance, duration)
