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

	assert(app.get("current_screen") == "welcome", "Immersive home did not start")
	assert(app.get("speech_label") != null, "Greeting panel is missing")
	assert(app.get("character") != null, "3D JARVIS character is missing")
	assert(app.get("cards_layer") != null, "Technology direction cards are missing")
	assert(app.get("cards_layer").get_child_count() == 6, "Expected six large technology directions")
	assert(ProjectSettings.get_setting("audio/general/text_to_speech", false) == true, "Native text-to-speech is not enabled")

	var character: Node3D = app.get("character")
	assert(character.get("current_state") == 1 or character.get("current_state") == 0, "Character greeting state is invalid")
	var viewport := app.get_node("ImmersiveWorld/EONWorldViewport")
	assert(viewport is SubViewport, "Full-screen 3D viewport is missing")
	assert(viewport.size.x >= 700 and viewport.size.y >= 1200, "3D stage resolution is too small")

	app.call("_open_track", 0)
	await process_frame
	assert(app.get("current_screen") == "track", "Technology direction did not open")
	assert(app.get("cards_layer").get_child_count() >= 4, "Track detail actions are missing")
	app.call("_return_home")
	await process_frame
	assert(app.get("cards_layer").get_child_count() == 6, "Home directions did not restore")

	app.call("_toggle_sound")
	assert(app.get("sound_enabled") == false, "Sound preference did not toggle off")
	assert(FileAccess.file_exists("user://progress.cfg"), "Sound preference was not persisted")
	app.call("_toggle_sound")
	assert(app.get("sound_enabled") == true, "Sound preference did not toggle on")

	print("JARVIS KZ immersive smoke test passed: full-screen 3D EON stage, greeting panel, six technology directions, detail navigation, native TTS setting and local preferences.")
	quit(0)
