extends SceneTree

const JARVIS_MODEL_PATH := "res://assets/jarvis/JARVIS_KZ_ANDROID.glb"

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var progress_path := ProjectSettings.globalize_path("user://progress.cfg")
	if FileAccess.file_exists("user://progress.cfg"):
		var remove_error := DirAccess.remove_absolute(progress_path)
		assert(remove_error == OK, "Could not reset test progress file")

	var packed_scene: PackedScene = load("res://scenes/main.tscn")
	assert(packed_scene != null, "Main scene could not be loaded")

	var core_scene: PackedScene = load("res://scenes/characters/jarvis_core.tscn")
	assert(core_scene != null, "Reusable JarvisCore scene could not be loaded")
	var core_instance: Node3D = core_scene.instantiate()
	root.add_child(core_instance)
	await process_frame
	for required_node in ["VisualRoot", "AnimationTree", "FaceController", "LipSyncController", "Audio"]:
		assert(core_instance.get_node_or_null(required_node) != null, "JarvisCore is missing " + required_node)
	core_instance.call("set_expression", "curiosity")
	core_instance.call("set_blink", 0.5)
	core_instance.call("set_viseme", "A", 0.65)
	core_instance.call("set_motion_state", "presenting")
	assert(core_instance.get("motion_state") == "presenting", "JarvisCore did not accept presenting state")
	core_instance.queue_free()
	await process_frame

	var app: Control = packed_scene.instantiate()
	root.add_child(app)
	await process_frame
	await process_frame

	assert(app.get("current_screen") == "welcome", "App did not open on welcome screen")
	assert(app.get("content") != null, "Immersive overlay was not created")
	assert(app.get("content").name == "ImmersiveOverlay", "Welcome screen is not using the immersive layout")
	assert(app.get("jarvis_stage") != null, "Full-screen 3D stage was not created")

	var jarvis_stage = app.get("jarvis_stage")
	var jarvis_root = app.get("jarvis_root")
	var animation_player = app.get("jarvis_animation_player")
	var has_character_asset := ResourceLoader.exists(JARVIS_MODEL_PATH)
	if has_character_asset:
		assert(jarvis_stage != null, "3D Jarvis stage was not created")
		assert(jarvis_root != null, "GLB Jarvis model was not instantiated")
		assert(animation_player != null, "Jarvis GLB has no AnimationPlayer")
		assert(animation_player is AnimationPlayer, "Jarvis animation controller has the wrong type")
		var animation_names: PackedStringArray = animation_player.get_animation_list()
		assert(animation_names.has("JARVIS_Idle") or animation_names.has("Idle"), "Jarvis idle animation is missing")
		assert(animation_names.has("JARVIS_Greeting") or animation_names.has("Wave"), "Jarvis greeting animation is missing")
		assert(animation_names.has("JARVIS_Point") or animation_names.has("Point"), "Jarvis presenting/pointing animation is missing")
		assert(animation_player.is_playing(), "Jarvis greeting/idle animation did not start")
		print("JARVIS_3D_ANIMATION_TEST_PASSED: ", animation_player.current_animation)
	else:
		assert(jarvis_stage != null, "Immersive 3D stage must remain active without a character asset")
		assert(jarvis_root == null, "A missing character asset must not create a fake model")
		assert(animation_player == null, "A missing character asset must not expose a fake animation controller")
		print("JARVIS_CHARACTER_ASSET_PENDING: immersive stage is active; no fake 3D character is claimed.")

	app.call("_toggle_sound")
	await process_frame
	assert(app.get("current_screen") == "welcome", "Sound toggle unexpectedly navigated away from welcome")
	assert(app.get("sound_enabled") == false, "Sound preference did not toggle off")
	assert(FileAccess.file_exists("user://progress.cfg"), "Sound preference was not persisted")

	app.call("_show_home")
	await process_frame
	assert(app.get("content").get_node_or_null("HudCanvas/BottomHud/TrackGrid") != null, "Immersive home is missing the holographic direction grid")
	assert(app.get("content").get_node("HudCanvas/BottomHud/TrackGrid").get_child_count() == 4, "The first four learning directions are missing")
	assert(app.get("content").get_node_or_null("HudCanvas/BottomHud/Track_4") != null, "The fifth learning direction is missing")
	if has_character_asset:
		assert(app.get("jarvis_animation_player") != null, "Jarvis animation controller missing on home screen")
		assert(app.get("jarvis_animation_player").is_playing(), "Jarvis idle/presenting animation is not playing on home screen")
		var current_clip: StringName = app.get("jarvis_animation_player").current_animation
		assert(current_clip == StringName("JARVIS_Point") or current_clip == StringName("Point") or current_clip == StringName("JARVIS_Idle") or current_clip == StringName("Idle"), "Home screen did not select a supported presenting or idle clip")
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

	print("JARVIS KZ smoke test passed: reusable JarvisCore actor, face/viseme controller interfaces, full-screen 3D stage, immersive HUD, direction selection, animation aliases, lesson navigation and local persistence.")
	quit(0)
