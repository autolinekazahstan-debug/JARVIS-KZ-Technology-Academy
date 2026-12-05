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

	assert(app.get("current_screen") == "welcome", "App did not open on welcome screen")
	assert(app.get("content") != null, "Welcome screen content was not created")
	assert(app.get("content").get_child_count() >= 6, "Welcome screen is missing expected controls")

	app.call("_toggle_sound")
	await process_frame
	assert(app.get("current_screen") == "welcome", "Sound toggle unexpectedly navigated away from welcome")
	assert(app.get("sound_enabled") == false, "Sound preference did not toggle off")
	assert(FileAccess.file_exists("user://progress.cfg"), "Sound preference was not persisted")

	app.call("_show_home")
	await process_frame
	assert(app.get("content").get_child_count() >= 11, "Home screen is missing learning tracks or navigation")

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

	var character_scene: PackedScene = load("res://scenes/jarvis_character.tscn")
	assert(character_scene != null, "JARVIS EON runtime scene could not be loaded")
	var character: Node3D = character_scene.instantiate()
	root.add_child(character)
	await process_frame
	var visual_root: Node3D = character.get_node("VisualRoot")
	assert(visual_root.get_child_count() == 1, "Approved JARVIS EON model was not instantiated")
	var model: Node3D = visual_root.get_child(0)
	assert(model.get_child_count() >= 13, "JARVIS EON procedural model is missing expected components")
	var mesh_count := 0
	for model_part in model.get_children():
		if model_part is MeshInstance3D:
			mesh_count += 1
	assert(mesh_count >= 12, "JARVIS EON model has too few visible mesh parts")
	var unified_shell := model.get_node_or_null("Unified pearl egg pod")
	assert(unified_shell is MeshInstance3D, "Unified pearl egg pod surface is missing")
	assert(unified_shell.mesh.get_surface_count() == 1, "Unified shell must be a single continuous surface")
	assert(model.get_node_or_null("Rounded upper head shell") == null, "Deprecated separate head geometry is still present")
	assert(character.get("current_state") == 0, "Character did not start in IDLE")
	character.call("greet")
	assert(character.get("current_state") == 1, "Greeting state was not entered")
	character.call("set_listening", true)
	assert(character.get("current_state") == 2, "Listening state was not entered")
	character.call("set_listening", false)
	assert(character.get("current_state") == 0, "Listening state did not stop")
	character.call("think")
	assert(character.get("current_state") == 3, "Thinking state was not entered")
	character.call("celebrate_success")
	assert(character.get("current_state") == 4, "Success state was not entered")
	character.call("set_state", 1, 0.01)
	await create_timer(0.05).timeout
	assert(character.get("current_state") == 0, "Timed character reaction did not return to IDLE")
	character.queue_free()
	await process_frame

	print("JARVIS KZ smoke test passed: welcome, sound toggle, home, AI track, lesson navigation, completion persistence, settings, JARVIS EON runtime states.")
	quit(0)
