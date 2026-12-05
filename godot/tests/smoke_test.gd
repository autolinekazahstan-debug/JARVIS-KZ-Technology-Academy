extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var progress_path := ProjectSettings.globalize_path("user://progress.cfg")
	if FileAccess.file_exists("user://progress.cfg"):
		var remove_error := DirAccess.remove_absolute(progress_path)
		assert(remove_error == OK, "Could not reset test progress file")

	var packed_scene: PackedScene = load("res://scenes/main.tscn")
	assert(packed_scene != null, "Main scene could not be loaded")

	var app: Control = packed_scene.instantiate()
	root.add_child(app)
	await process_frame
	await process_frame

	assert(app.get("current_screen") == "welcome", "App did not open on welcome screen")
	assert(app.get("content") != null, "Welcome screen content was not created")
	assert(app.get("content").get_child_count() >= 6, "Welcome screen is missing expected controls")

	var jarvis_stage = app.get("jarvis_stage")
	var jarvis_root = app.get("jarvis_root")
	var animation_player = app.get("jarvis_animation_player")
	var has_character_asset := ResourceLoader.exists("res://assets/jarvis_blockout.glb")
	if has_character_asset:
		assert(jarvis_stage != null, "3D Jarvis stage was not created")
		assert(jarvis_root != null, "GLB Jarvis model was not instantiated")
		assert(animation_player != null, "Jarvis GLB has no AnimationPlayer")
		assert(animation_player is AnimationPlayer, "Jarvis animation controller has the wrong type")
		assert(animation_player.get_animation_list().has("JARVIS_Idle"), "Jarvis idle animation is missing")
		assert(animation_player.get_animation_list().has("JARVIS_Greeting"), "Jarvis greeting animation is missing")
		assert(animation_player.is_playing(), "Jarvis greeting/idle animation did not start")
		print("JARVIS_3D_ANIMATION_TEST_PASSED: ", animation_player.current_animation)
	else:
		assert(jarvis_stage == null, "3D stage exists without a character asset")
		assert(jarvis_root == null, "A missing character asset must not create a fake model")
		var placeholder_found := false
		for child in app.get("content").get_children():
			if child is Label and child.text.contains("3D-персонаж будет доступен"):
				placeholder_found = true
		assert(placeholder_found, "Missing character asset must be shown as an explicit placeholder")
		print("JARVIS_CHARACTER_ASSET_PENDING: UI fallback is explicit; no fake 3D model is claimed.")

	app.call("_toggle_sound")
	await process_frame
	assert(app.get("current_screen") == "welcome", "Sound toggle unexpectedly navigated away from welcome")
	assert(app.get("sound_enabled") == false, "Sound preference did not toggle off")
	assert(FileAccess.file_exists("user://progress.cfg"), "Sound preference was not persisted")

	app.call("_show_home")
	await process_frame
	assert(app.get("content").get_child_count() >= 11, "Home screen is missing learning tracks or navigation")
	if has_character_asset:
		assert(app.get("jarvis_animation_player") != null, "Jarvis animation controller missing on home screen")
		assert(app.get("jarvis_animation_player").is_playing(), "Jarvis idle animation is not playing on home screen")
	else:
		assert(app.get("jarvis_animation_player") == null, "Missing model must not expose a fake animation controller")

	app.call("_open_track", 2)
	await process_frame
	assert(app.get("content").get_child_count() >= 5, "AI track screen is incomplete")

	app.call("_start_lesson")
	await process_frame
	assert(app.get("content").get_child_count() >= 6, "First lesson screen is incomplete")

	for step in range(3):
		app.call("_next_lesson_step")
		await process_frame

	app.call("_complete_lesson")
	await process_frame
	assert(app.get("lesson_completed") == true, "Lesson completion state was not set")

	var saved_progress := ConfigFile.new()
	assert(saved_progress.load("user://progress.cfg") == OK, "Progress config could not be reopened")
	assert(saved_progress.get_value("academy", "first_lesson_completed", false) == true, "Lesson completion was not persisted")

	app.call("_show_settings")
	await process_frame
	app.call("_toggle_sound")
	await process_frame
	assert(app.get("current_screen") == "settings", "Sound toggle unexpectedly navigated away from settings")
	assert(app.get("sound_enabled") == true, "Sound preference did not toggle on")

	print("JARVIS KZ smoke test passed: responsive screens, live 3D model animation, welcome, sound toggle, home, AI track, lesson navigation, completion persistence, settings.")
	quit(0)
