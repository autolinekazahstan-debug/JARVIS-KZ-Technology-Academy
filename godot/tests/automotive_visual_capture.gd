extends SceneTree

## Captures real Godot renders of the automotive room after entering it through
## the same portal path used by the app. This is a visual-review aid, not a
## substitute for checking the APK on a physical Android device.

const MAIN_SCENE := "res://scenes/main.tscn"

func _initialize() -> void:
	call_deferred("_run_capture")

func _run_capture() -> void:
	var packed := load(MAIN_SCENE) as PackedScene
	if packed == null:
		push_error("Visual capture: main scene could not be loaded")
		quit(1)
		return

	var app := packed.instantiate() as Control
	if app == null:
		push_error("Visual capture: main scene did not instantiate as Control")
		quit(1)
		return
	root.add_child(app)
	await process_frame

	if not app.has_method("_skip_intro") or not app.has_method("_open_track"):
		push_error("Visual capture: expected intro and portal entry methods are missing")
		quit(1)
		return

	app.call("_skip_intro")
	await process_frame
	if str(app.get("current_screen")) != "universe":
		push_error("Visual capture: academy universe did not open after skipping intro")
		quit(1)
		return

	app.call("_open_track", 0)
	var waited_frames := 0
	while str(app.get("current_screen")) == "portal" and waited_frames < 600:
		await process_frame
		waited_frames += 1
	if str(app.get("current_screen")) != "world":
		push_error("Visual capture: automotive portal did not reach the world state")
		quit(1)
		return

	var world := app.get("active_world") as Node3D
	var viewport := app.get("world_viewport") as SubViewport
	if world == null or viewport == null:
		push_error("Visual capture: active automotive world or SubViewport is missing")
		quit(1)
		return

	var rig := world.get_node_or_null("NEONFirstPersonCameraRig") as Node3D
	var camera := rig.get_node_or_null("PlayerViewCamera") as Camera3D if rig != null else null
	if rig == null or camera == null:
		push_error("Visual capture: active first-person camera rig is missing")
		quit(1)
		return

	var args := OS.get_cmdline_user_args()
	var output_dir := args[0] if not args.is_empty() else OS.get_user_data_dir().path_join("automotive-visual-review")
	var mkdir_error := DirAccess.make_dir_recursive_absolute(output_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("Visual capture: could not create output directory: " + output_dir)
		quit(1)
		return

	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	camera.make_current()

	# Entry-wide view: central vehicle and the architectural depth of the room.
	var ok := await _capture_pose(viewport, rig, camera, output_dir, "automotive-room-overview.png", Vector3(0.0, -0.48, -6.4), PI)
	if not ok:
		quit(1)
		return

	# Side station: the Android head-unit demonstration and its six touch targets.
	ok = await _capture_pose(viewport, rig, camera, output_dir, "android-head-unit-station.png", Vector3(5.0, -0.48, -6.4), PI)
	if not ok:
		quit(1)
		return

	# Audio bay: the four-channel amplifier and its five learning hotspots.
	ok = await _capture_pose(viewport, rig, camera, output_dir, "four-channel-amplifier-zone.png", Vector3(-5.0, -0.48, 2.2), PI)
	if not ok:
		quit(1)
		return

	print("AUTOMOTIVE_VISUAL_CAPTURE_OK viewport=%s output=%s" % [viewport.size, output_dir])
	quit(0)

func _capture_pose(viewport: SubViewport, rig: Node3D, camera: Camera3D, output_dir: String, filename: String, pose: Vector3, yaw: float) -> bool:
	rig.position = pose
	rig.set("_yaw", yaw)
	rig.set("_pitch", 0.0)
	rig.rotation = Vector3(0.0, yaw, 0.0)
	camera.rotation = Vector3.ZERO
	camera.make_current()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw

	var image := viewport.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Visual capture: rendered SubViewport image is empty for " + filename)
		return false
	if image.get_width() < 640 or image.get_height() < 960:
		push_error("Visual capture: unexpected viewport resolution %s for %s" % [image.get_size(), filename])
		return false
	var destination := output_dir.path_join(filename)
	var save_error := image.save_png(destination)
	if save_error != OK:
		push_error("Visual capture: failed to save %s (error %d)" % [destination, save_error])
		return false
	print("AUTOMOTIVE_VISUAL_CAPTURE_FILE %s %s" % [destination, image.get_size()])
	return true
