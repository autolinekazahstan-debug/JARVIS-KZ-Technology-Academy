extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var progress_path := ProjectSettings.globalize_path("user://progress.cfg")
	if FileAccess.file_exists("user://progress.cfg"):
		var remove_error := DirAccess.remove_absolute(progress_path)
		assert(remove_error == OK, "Could not reset test progress file")

	var packed_scene: PackedScene = load("res://scenes/main.tscn")
	if packed_scene == null:
		push_error("Main scene could not be loaded; aborting smoke test.")
		quit(1)
		return
	var app: Control = packed_scene.instantiate()
	root.add_child(app)

	# Inspect the synchronous first-frame state before the deferred intro tween begins.
	assert(app.get("current_screen") == "intro", "First launch must begin with the cinematic introduction")
	assert(app.get("character") != null, "3D JARVIS EON character is missing")
	var viewport := app.get_node("ImmersiveWorld/EONWorldViewport")
	assert(viewport is SubViewport, "Real 3D SubViewport is missing")
	var star_count := 0
	for child in viewport.get_children():
		if child is MeshInstance3D and str(child.name).begins_with("DistantStar_"):
			star_count += 1
			assert(absf(child.position.x) <= 2.15 and absf(child.position.y) <= 3.8, "Cosmos star must remain inside the portrait camera composition")
	assert(star_count >= 150, "The opening must contain a visible deep-space star field")
	assert(app.get("opening_darkness") != null, "Opening darkness overlay is missing")
	assert(app.get("opening_darkness").color.a == 1.0, "First frame must be fully dark")
	await process_frame
	await process_frame
	assert(app.get("caption") != null, "Caption control should remain available for accessibility evolution")
	assert(app.get("caption").visible == false, "Spoken dialogue must not be duplicated as lower-screen text")
	assert(app.get("INTRO_LINES").size() == 10, "The approved first-meeting dialogue must remain split into natural speech phrases")
	assert(app.get("CLOSING_LINE") != "", "The first-meeting closing invitation is missing")
	assert(app.get("TRACKS").size() == 7, "All seven technology directions must be narrated")
	assert(str(app.get("TRACKS")[6].get("title", "")) == "Медиа и творчество", "The final narrated direction must be media and creativity")
	for track in app.get("TRACKS"):
		assert(str(track.get("intro", "")).length() > 0, "Every direction needs its own spoken introduction")
	assert(app.get("_estimate_speech_duration").call("Короткая фраза.") >= 3.0, "TTS fallback timing must remain valid")
	assert(app.get("_tts_next_utterance_id") == 0, "TTS utterance IDs should begin cleanly")
	assert(app.get("controls") != null, "Accessibility controls are missing")
	assert(app.get("controls").visible == false, "Controls must not appear over the opening darkness")
	assert(ProjectSettings.get_setting("audio/general/text_to_speech", false) == true, "Native text-to-speech is not enabled")

	assert(viewport.physics_object_picking, "3D hologram touch picking is not enabled")
	assert(app.get("camera") is Camera3D, "3D cinematic camera is missing")
	assert(app.get("portal_controller") is Node3D, "Reusable EON portal controller is missing")
	assert(viewport.has_node("EONPortalController"), "Portal controller must be attached to the 3D viewport")
	var vehicle_asset: PackedScene = load("res://assets/vehicles/spectral-gt-rs/spectral_gt_rs_game_ready.glb") as PackedScene
	assert(vehicle_asset != null, "The pinned CC0 Spectral GT RS GLB must import as a Godot PackedScene")
	var vehicle_asset_probe := vehicle_asset.instantiate()
	assert(vehicle_asset_probe is Node3D, "The imported vehicle scene root must be Node3D")
	var vehicle_animation_player := vehicle_asset_probe.find_child("AnimationPlayer", true, false) as AnimationPlayer
	assert(vehicle_animation_player != null, "The imported vehicle must preserve its AnimationPlayer")
	print("SPECTRAL_GT_ANIMATIONS ", vehicle_animation_player.get_animation_list())
	for animation_name in ["Doors_PingPong", "Doors_PingPong_001", "Hood_Service_PingPong", "Steering_Input_PingPong"]:
		assert(vehicle_animation_player.has_animation(animation_name), "Imported vehicle animation is missing: " + animation_name)
	vehicle_asset_probe.free()

	var world_script: Script = load("res://scripts/eon_thematic_world.gd")
	if world_script == null:
		push_error("Thematic world script failed to load; aborting smoke test before cascading failures.")
		quit(1)
		return
	var expected_world_nodes := ["VehicleLowerBody", "SmartHomeWall", "SmartphoneBody", "TelevisionFrame", "NeuralCore", "ApplicationTile_0", "MediaStudioDesk"]
	for topic_index in range(7):
		var world_probe := Node3D.new()
		world_probe.set_script(world_script)
		world_probe.call("configure", topic_index)
		assert(world_probe.has_node(expected_world_nodes[topic_index]), "Each technology direction must build its own 3D environment")
		if topic_index == 0:
			assert(world_probe.has_node("SpectralGT_RS"), "Imported detailed Spectral GT RS vehicle model is missing")
			assert(not (world_probe.get_node("VehicleLowerBody") as Node3D).visible, "Procedural exterior blockout must be hidden when the real car model loads")
			for cockpit_node in ["CabinFloor", "LeftDoorInner", "RightDoorInner", "FrontSeatBack", "FrontSeatCushion", "SteeringWheelRim", "InstrumentDisplay", "InfotainmentScreen", "AirVentFrame", "ClimateDial", "GearSelectorKnob", "BrakePedal", "AcceleratorPedal"]:
				assert(world_probe.has_node(cockpit_node), "Detailed automotive cockpit component is missing: " + cockpit_node)
			assert((world_probe.get_node("SteeringWheelRim") as MeshInstance3D).mesh is TorusMesh, "Steering wheel must use a real ring mesh")
			# Keep touchscreen collision paths stable across Godot node auto-naming changes.
			for action_id in ["Wifi", "Bluetooth", "Navigation", "Settings", "Media"]:
				assert(world_probe.has_node("CockpitTouch_" + action_id + "/TouchHalo"), "Cockpit control must have a visible touch halo: " + action_id)
				assert(world_probe.has_node("CockpitTouch_" + action_id + "/TouchArea/TouchCollisionShape"), "Cockpit control must have a named physics touch shape: " + action_id)
				var touch_shape := world_probe.get_node("CockpitTouch_" + action_id + "/TouchArea/TouchCollisionShape") as CollisionShape3D
				assert((touch_shape.shape as SphereShape3D).radius <= 0.1001, "Adjacent infotainment hitboxes must not overlap: " + action_id)
			assert(world_probe.get_child_count() >= 60, "Automotive scene should contain a detailed cabin, not the former sparse blockout")
		assert(app.call("_world_subtopics", topic_index).size() >= 3, "Each 3D world must expose contextual subtopics")
		world_probe.free()
	assert(app.get("key_light") is DirectionalLight3D, "Dawn reveal light is missing")
	assert(viewport.has_node("DistantStar_000"), "Visible star field is missing")
	assert(app.has_node("CinematicWhoosh"), "Cinematic whoosh sound player is missing")
	assert(app.has_node("HologramChime"), "Hologram chime sound player is missing")
	for sound_name in ["PortalOpeningSound", "PortalTravelSound", "PortalArrivalSound", "PortalReturnSound"]:
		assert(app.has_node(sound_name), "Dedicated portal transition sound is missing: " + sound_name)
		var sound_player := app.get_node(sound_name) as AudioStreamPlayer
		assert(sound_player.stream is AudioStreamWAV, "Portal transition sound must be bundled as offline WAV data")
		var sound_stream := sound_player.stream as AudioStreamWAV
		assert(sound_stream.data.size() > 12000, "Portal transition sound must contain generated PCM audio")
		assert(sound_stream.stereo, "Portal transition sound must preserve stereo movement")
		assert(sound_stream.mix_rate == 24000, "Portal transition audio must use the optimized 24 kHz mix rate")

	var character: Node3D = app.get("character")
	assert(character.position.z > 3.0, "EON must begin in the depth of the scene")
	app.call("_skip_intro")
	await process_frame
	assert(app.get("current_screen") == "universe", "Skip should reveal the interactive technology universe")
	assert(app.get("intro_seen") == true, "Skipping the introduction must be remembered")
	assert(app.get("holograms").size() == 7, "Seven spatial technology holograms must be created")
	for panel in app.get("holograms"):
		assert(panel is Node3D, "Technology direction must be a 3D object")
		assert(panel.has_node("LuminousCore/GlowingGlassSphere"), "Topic must use a glowing spherical plasma hologram")
		assert(panel.has_node("LuminousCore"), "Energy sphere must retain its animated luminous core container")
		assert(not panel.has_node("OrbOrbit_0") and not panel.has_node("OrbOrbit_1") and not panel.has_node("OrbOrbit_2"), "Modern plasma spheres must not use decorative orbit rings")
		assert(not panel.has_node("EnergySpark_0"), "Plasma filaments replace the old orbiting decorative sparks")
		assert(panel.has_node("TouchTarget"), "Spherical hologram must remain touch-selectable")
		assert(panel.position.z < character.position.z, "Technology spheres must be in front of EON, on the camera side")
		var plasma_sphere := panel.get_node("LuminousCore/GlowingGlassSphere") as MeshInstance3D
		var shell_mesh := plasma_sphere.mesh as SphereMesh
		assert(shell_mesh.radius <= 0.45, "Technology spheres must be smaller than the previous oversized version")
		var plasma_material := plasma_sphere.material_override as ShaderMaterial
		assert(plasma_material != null and plasma_material.shader.code.contains("filament_a"), "Plasma sphere must render animated branching electrical filaments")

	app.call("_open_track", 0)
	var portal_wait := 0.0
	while app.get("current_screen") == "portal" and portal_wait < 8.0:
		await create_timer(0.1).timeout
		portal_wait += 0.1
	assert(app.get("current_screen") == "world", "Selecting a topic must complete a real portal transition into a separate 3D world")
	assert(app.get("active_world") is Node3D, "A dedicated thematic 3D world must be instantiated")
	assert(app.get("active_world").has_node("SpectralGT_RS"), "The first automotive world must contain the imported detailed 3D vehicle")
	assert(not (app.get("active_world").get_node("VehicleLowerBody") as Node3D).visible, "The procedural car blockout must not cover the imported vehicle")
	assert((app.get("active_world") as Node3D).scale.is_equal_approx(Vector3.ONE * 0.55), "Automotive cockpit must be scaled to fit the portrait phone viewport")
	for cockpit_node in ["SteeringWheelRim", "InfotainmentScreen", "FrontSeatBack", "AirVentFrame", "GearSelectorKnob"]:
		assert(app.get("active_world").has_node(cockpit_node), "The automotive world must expose detailed cockpit geometry: " + cockpit_node)
	assert(app.get("world_holograms").size() == 4, "The automotive world must expose four contextual subtopics")
	var world_camera := app.get("camera") as Camera3D
	var world_rect := Rect2(Vector2.ZERO, Vector2(viewport.size))
	for orb_index in range(app.get("world_holograms").size()):
		var orb: Node3D = app.get("world_holograms")[orb_index]
		var projected := world_camera.unproject_position(orb.global_position)
		var is_behind := world_camera.is_position_behind(orb.global_position)
		print("CAR_ORB_DIAGNOSTIC index=", orb_index,
			" local=", orb.position,
			" global=", orb.global_position,
			" camera=", world_camera.global_position,
			" camera_viewport=", world_camera.get_viewport().get_visible_rect(),
			" expected_rect=", world_rect,
			" projected=", projected,
			" behind=", is_behind)
		if is_behind or not world_rect.has_point(projected):
			push_error("Automotive lesson orb outside portrait viewport: index=%d local=%s global=%s camera=%s viewport=%s projected=%s behind=%s" % [
				orb_index, orb.position, orb.global_position, world_camera.global_position,
				world_camera.get_viewport().get_visible_rect(), projected, is_behind
			])
			quit(1)
			return
	assert(app.get("active_world").has_signal("cockpit_action_requested"), "Automotive world must expose a signal for real touchscreen interactions")
	assert(app.get("active_world").has_method("show_cockpit_guide"), "EON must be able to point out the selected cockpit control with a holographic guide")
	for hotspot_name in ["CockpitTouch_Wifi", "CockpitTouch_Bluetooth", "CockpitTouch_Navigation", "CockpitTouch_Settings", "CockpitTouch_Media"]:
		if not app.get("active_world").has_node(hotspot_name + "/TouchArea/TouchCollisionShape"):
			push_error("Infotainment touchscreen hotspot is missing: " + hotspot_name)
			quit(1)
			return
		var hotspot_area := app.get("active_world").get_node(hotspot_name + "/TouchArea") as Area3D
		assert(hotspot_area.input_ray_pickable, "Infotainment hotspot must accept touch ray picking")
	assert(app.get("world_holograms")[0].has_node("SubtopicCore"), "World subtopics must have luminous energy cores")
	assert(not app.get("world_holograms")[0].has_node("SubtopicOrbit_0") and not app.get("world_holograms")[0].has_node("SubtopicOrbit_1"), "World plasma holograms must not use legacy orbit rings")
	app.call("_open_world_subtopic", 0, 0)
	await process_frame
	assert(app.get("current_screen") == "world_lesson", "A world subtopic must open its practical lesson without leaving the world")
	assert(app.get("current_lesson") == 0, "Car Wi-Fi practical lesson must be available")
	assert(app.get("lesson_step") == 0, "Practical lesson must start from its first step")
	app.call("_close_lesson")
	assert(app.get("current_screen") == "world", "Closing a lesson must return to its thematic 3D world")
	var cockpit_action_lessons := {"wifi": 0, "bluetooth": 3, "navigation": 4, "settings": 5, "media": 6}
	var touch_viewport := app.get("world_viewport") as SubViewport
	var touch_host := app.get_node("ImmersiveWorld") as SubViewportContainer
	var touch_camera := app.get("camera") as Camera3D
	var root_viewport := app.get_viewport()
	assert(touch_host.mouse_filter == Control.MOUSE_FILTER_STOP, "The SubViewportContainer must receive and forward touchscreen events")
	assert(Input.is_emulating_mouse_from_touch(), "Android touch input must be converted to mouse events for 3D physics picking")
	for action_id in cockpit_action_lessons:
		var marker := app.get("active_world").get_node("CockpitTouch_" + action_id.capitalize()) as Node3D
		assert(marker != null, "The requested cockpit touch marker is missing: " + action_id)
		assert(not touch_camera.is_position_behind(marker.global_position), "Cockpit control must face the active camera: " + action_id)
		var viewport_position := touch_camera.unproject_position(marker.global_position)
		assert(Rect2(Vector2.ZERO, Vector2(touch_viewport.size)).has_point(viewport_position), "Cockpit control must be inside the touch viewport: " + action_id)
		var host_rect := touch_host.get_global_rect()
		var root_position := host_rect.position + viewport_position * host_rect.size / Vector2(touch_viewport.size)
		var tap := InputEventMouseButton.new()
		tap.position = root_position
		tap.button_index = MOUSE_BUTTON_LEFT
		tap.pressed = true
		root_viewport.push_input(tap, true)
		var tap_wait := 0.0
		while app.get("current_screen") != "world_lesson" and tap_wait < 1.0:
			await process_frame
			await physics_frame
			tap_wait += 1.0 / 60.0
		if app.get("current_screen") != "world_lesson":
			push_error("Viewport tap did not reach the infotainment target: " + action_id + ". Check for overlapping Area3D hitboxes.")
			quit(1)
			return
		if app.get("current_lesson") != cockpit_action_lessons[action_id]:
			push_error("Viewport tap opened the wrong practical lesson: " + action_id)
			quit(1)
			return
		if app.get("lesson_step") != 0:
			push_error("Touchscreen lesson did not start at step zero: " + action_id)
			quit(1)
			return
		tap.pressed = false
		root_viewport.push_input(tap, true)
		await process_frame
		app.call("_close_lesson")
		await process_frame
	var return_portal_controller := app.get("portal_controller") as Node3D
	var idle_wait := 0.0
	while int(return_portal_controller.get("state")) != 0 and idle_wait < 8.0:
		await process_frame
		idle_wait += 1.0 / 60.0
	print("PORTAL_RETURN_DIAGNOSTIC state_before_return=", return_portal_controller.get("state"),
		" screen=", app.get("current_screen"),
		" active_world_valid=", is_instance_valid(app.get("active_world")))
	if int(return_portal_controller.get("state")) != 0:
		push_error("Portal did not return to IDLE before academy return; state=%s" % return_portal_controller.get("state"))
		quit(1)
		return
	app.call("_return_to_academy")
	var return_wait := 0.0
	while (app.get("current_screen") != "universe" or app.get("active_world") != null or int(return_portal_controller.get("state")) != 0) and return_wait < 8.0:
		await process_frame
		await physics_frame
		await create_timer(0.1).timeout
		return_wait += 0.1
	if app.get("current_screen") != "universe" or app.get("active_world") != null or int(return_portal_controller.get("state")) != 0:
		push_error("Portal return failed: screen=%s active_world=%s portal_state=%s wait=%.1f" % [
			app.get("current_screen"), app.get("active_world"), return_portal_controller.get("state"), return_wait
		])
		quit(1)
		return
	assert(app.get("holograms").size() == 7, "Returning to the academy must restore all seven directions")

	app.call("_toggle_sound")
	assert(app.get("sound_enabled") == false, "Sound preference did not toggle off")
	assert(FileAccess.file_exists("user://progress.cfg"), "Introduction and sound preferences were not persisted")
	app.call("_toggle_sound")
	assert(app.get("sound_enabled") == true, "Sound preference did not toggle on")

	print("JARVIS KZ smoke test passed: cinematic opening, 3D stage, offline audio/TTS fallback, seven holograms, automotive cockpit geometry, five real infotainment touchscreen actions (Wi-Fi/Bluetooth/Navigation/Settings/Media), practical lesson entry/exit, complete portal return to academy, and local preference persistence.")
	quit(0)
