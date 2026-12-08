extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	# Validate the complete original vector launcher icon set before scene startup.
	var icon_paths := [
		"res://assets/icons/neon_launcher.svg",
		"res://assets/icons/neon_adaptive_foreground.svg",
		"res://assets/icons/neon_adaptive_background.svg",
		"res://assets/icons/neon_adaptive_monochrome.svg"
	]
	for icon_path in icon_paths:
		var icon_texture := load(icon_path) as Texture2D
		assert(icon_texture != null, "NEON vector launcher icon failed to import: " + icon_path)
		var expected_icon_size := 512 if icon_path.ends_with("neon_launcher.svg") else 432
		assert(icon_texture.get_width() == expected_icon_size and icon_texture.get_height() == expected_icon_size, "NEON launcher icon has incorrect source dimensions: " + icon_path)
	# The Hubble wallpaper must be a real, bundled 2K portrait texture, not a procedural star field.
	var cosmic_wallpaper := load("res://assets/backgrounds/neon_cosmic_wallpaper_2k.png") as Texture2D
	assert(cosmic_wallpaper != null, "NEON Hubble wallpaper failed to import")
	assert(cosmic_wallpaper.get_width() == 2160 and cosmic_wallpaper.get_height() == 3240, "NEON Hubble wallpaper must be 2160x3240")
	var android_preset_text := FileAccess.get_file_as_string("res://export_presets.cfg")
	assert(android_preset_text.contains("neon_launcher.svg"), "Android legacy launcher icon is not configured")
	assert(android_preset_text.contains("neon_adaptive_foreground.svg") and android_preset_text.contains("neon_adaptive_background.svg"), "Android adaptive icon layers are not configured")
	assert(android_preset_text.contains("neon_adaptive_monochrome.svg"), "Android themed monochrome icon is not configured")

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
	assert(app.get("character") != null, "3D NEON character is missing")
	var intro_camera := app.get("camera") as Camera3D
	assert(intro_camera.position.is_equal_approx(Vector3(0.0, -0.53, -8.2)), "Camera must keep the approved fixed opening distance and corrected vertical framing")
	assert(app.get("character").position.is_equal_approx(Vector3(0.0, -1.96, 3.6)), "NEON must greet in place at the corrected pedestal height, not approach the camera")
	var neon_model := app.get("character").get_node_or_null("VisualRoot/NEONModel") as Node3D
	assert(neon_model != null, "Canonical NEON model node is missing")
	assert(neon_model.has_node("ImportedNEONModel"), "Locally-built rigged NEON GLB must be instanced by the character scene")
	var viewport := app.get_node("ImmersiveWorld/EONWorldViewport")
	assert(viewport is SubViewport, "Real 3D SubViewport is missing")
	var cinematic_environment_node: WorldEnvironment
	for viewport_child in viewport.get_children():
		if viewport_child is WorldEnvironment:
			cinematic_environment_node = viewport_child
	assert(cinematic_environment_node != null, "Cinematic world environment is missing")
	assert(cinematic_environment_node.environment.glow_enabled, "Controlled cinematic plasma bloom must remain enabled")
	assert(cinematic_environment_node.environment.fog_enabled, "Atmospheric depth fog must remain enabled")
	assert(cinematic_environment_node.environment.tonemap_mode == Environment.TONE_MAPPER_FILMIC, "Filmic color response must remain enabled")
	assert(cinematic_environment_node.environment.background_mode == Environment.BG_SKY, "Procedural cinematic sky must remain available")
	assert(cinematic_environment_node.environment.sky != null, "Procedural sky must remain assigned for the scene background and sky lighting")
	assert(viewport.has_node("EONCinematicRimSpot"), "Cool cinematic rim spotlight must separate EON from the cosmos")
	assert(viewport.has_node("EONGoldKickerSpot"), "Warm kicker spotlight must reveal the pearl shell without adding character ornaments")
	assert(viewport.get_node("EONCinematicRimSpot") is SpotLight3D and viewport.get_node("EONGoldKickerSpot") is SpotLight3D, "Hero lighting must use real 3D spotlights")
	var nebula_material := cinematic_environment_node.environment.sky.sky_material as ShaderMaterial
	assert(nebula_material != null and nebula_material.shader != null, "Animated cinematic nebula shader is missing")
	assert(nebula_material.shader.code.contains("fbm") and nebula_material.shader.code.contains("TIME"), "Nebula must use layered animated cloud structures, not a static gradient")
	# Validate the actual full-frame image plane, not only the reflection sky shader.
	if ResourceLoader.exists("res://assets/reference/NEON_APPROVED_VISUAL_REFERENCE.webp"):
		assert(viewport.has_node("ApprovedInteriorReference"), "Approved interior reference must replace the cosmic background")
		assert(app.get("cosmic_background") == null, "Cosmic wallpaper must not bleed into the approved interior scene")
	else:
		assert(ResourceLoader.exists("res://assets/backgrounds/neon_cosmic_wallpaper_2k.png"), "Offline 2K cosmic wallpaper asset is missing")
		var wallpaper := app.get("cosmic_background") as MeshInstance3D
		var wallpaper_material := app.get("cosmic_background_material") as ShaderMaterial
		assert(wallpaper != null and wallpaper.name == "NEONLiveCosmicWallpaper", "The actual opening image plane is missing")
		assert(wallpaper_material != null and wallpaper_material.shader != null, "The actual opening image shader is missing")
		assert(wallpaper_material.get_shader_parameter("animate_flow") == true, "The full-frame wallpaper must animate its cloud layers")
		assert(wallpaper_material.get_shader_parameter("flow_amount") >= 0.02, "Nebula motion must be visibly perceptible, not nearly static")
		assert(wallpaper_material.shader.code.contains("background_texture") and wallpaper_material.shader.code.contains("TIME"), "Opening wallpaper must animate the bundled source image offline")
	assert(not nebula_material.shader.code.contains("voronoi"), "Opening nebula must not use a procedural point/star field")
	for child in viewport.get_children():
		assert(not child is GPUParticles3D, "Opening cosmos must not substitute particle dots for the nebula wallpaper")
		assert(not str(child.name).begins_with("DistantStar_"), "Opening cosmos must not create procedural star dots")
	assert(app.get("opening_darkness") != null, "Opening darkness overlay is missing")
	assert(app.get("opening_darkness").color.a == 1.0, "First frame must be fully dark")
	await process_frame
	await process_frame
	var immersive_host := app.get_node("ImmersiveWorld") as SubViewportContainer
	assert(immersive_host != null, "Full-screen world host is missing")
	assert(is_equal_approx(immersive_host.anchor_left, 0.0) and is_equal_approx(immersive_host.anchor_top, 0.0) and is_equal_approx(immersive_host.anchor_right, 1.0) and is_equal_approx(immersive_host.anchor_bottom, 1.0), "3D world host must occupy the full root viewport")
	assert(viewport.size.x > 0 and viewport.size.y > 0, "3D viewport must have a non-zero runtime size")
	assert(viewport.size == Vector2i(immersive_host.size.round()), "3D viewport must track the actual full-screen host size without fixed portrait stretching")
	assert(app.get("caption") != null, "Caption control should remain available for accessibility evolution")
	assert(app.get("caption").visible == false, "Spoken dialogue must not be duplicated as lower-screen text")
	assert(app.get("INTRO_LINES").size() == 10, "The approved first-meeting dialogue must remain split into natural speech phrases")
	assert(app.get("CLOSING_LINE") != "", "The first-meeting closing invitation is missing")
	assert(app.get("TRACKS").size() == 7, "All seven technology directions must be narrated")
	assert(str(app.get("TRACKS")[6].get("title", "")) == "Медиа и творчество", "The final narrated direction must be media and creativity")
	for track in app.get("TRACKS"):
		assert(str(track.get("intro", "")).length() > 0, "Every direction needs its own spoken introduction")
	assert(app.get("_estimate_speech_duration").call("Короткая фраза.") >= 1.45, "TTS fallback timing must preserve the shortened welcome pacing without producing an invalid duration")
	assert(app.get("_tts_next_utterance_id") == 0, "TTS utterance IDs should begin cleanly")
	assert(app.get("controls") != null, "Accessibility controls are missing")
	assert(app.get("lesson_text") is Label, "Lesson instructions must be visible on screen")
	# Keep this contract synchronized with user-paced lessons: confirmation advances; support actions never do.
	assert(not app.has_method("_run_lesson_sequence"), "Lessons must not auto-advance through a timed narrated sequence")
	assert(app.has_method("_next_lesson_step"), "Lessons must expose explicit user-confirmed step advancement")
	assert(app.has_method("_lesson_not_worked"), "Lessons must expose a non-advancing failed-attempt action")
	assert(app.has_method("_repeat_lesson_step"), "Lessons must expose a repeat-current-step action")
	assert(app.has_method("_show_lesson_help"), "Lessons must expose contextual help without advancing")
	assert(app.get("controls").visible == false, "Controls must not appear over the opening darkness")
	assert(ProjectSettings.get_setting("audio/general/text_to_speech", false) == true, "Native text-to-speech is not enabled")

	assert(viewport.physics_object_picking, "3D hologram touch picking is not enabled")
	assert(app.get("camera") is Camera3D, "3D cinematic camera is missing")
	assert(app.get("portal_controller") is Node3D, "Reusable EON portal controller is missing")
	assert(viewport.has_node("EONPortalController"), "Portal controller must be attached to the 3D viewport")

	# Validate the new cinematic plasma aperture independently of the live transition.
	var portal_script: Script = load("res://scripts/eon_portal_controller.gd")
	assert(portal_script != null, "Cinematic portal controller script is missing")
	var portal_probe := Node3D.new()
	portal_probe.set_script(portal_script)
	root.add_child(portal_probe)
	var portal_preview: Node3D = portal_probe.call("create_portal", root, Vector3(0.0, 0.0, 0.0))
	assert(portal_preview.has_node("PortalRim") and portal_preview.has_node("PortalDepth"), "Portal aperture rim and animated energy core must exist")
	assert(portal_preview.has_node("PortalPlasmaBounceLight"), "Portal must cast animated cyan light into nearby 3D geometry")
	assert(portal_preview.get_node("PortalPlasmaBounceLight") is OmniLight3D, "Portal plasma bounce must use a real 3D light")
	assert(not portal_preview.has_node("PortalOrbit_0") and not portal_preview.has_node("PortalOrbit_1"), "Portal must not use stacked decorative orbit rings")
	var plasma_arc_count := 0
	for portal_child in portal_preview.get_children():
		if str(portal_child.name).begins_with("PlasmaArc_") or str(portal_child.name).begins_with("PlasmaBranch_"):
			plasma_arc_count += 1
	assert(plasma_arc_count >= 75, "Portal must contain a dense branching electrical plasma structure")
	var portal_depth := portal_preview.get_node("PortalDepth") as MeshInstance3D
	var portal_shader_material := portal_depth.material_override as ShaderMaterial
	assert(portal_shader_material != null and portal_shader_material.shader.code.contains("fracture"), "Portal core must render animated plasma fractures")
	portal_probe.free()

	var world_script: Script = load("res://scripts/eon_thematic_world.gd")
	if world_script == null:
		push_error("Thematic world script failed to load; aborting smoke test before cascading failures.")
		quit(1)
		return
	var expected_world_nodes := ["Android_9inch_ImportedModel", "SmartHomeWall", "SmartphoneBody", "TelevisionFrame", "NeuralCore", "ApplicationTile_0", "MediaStudioDesk"]
	for topic_index in range(7):
		var world_probe := Node3D.new()
		world_probe.set_script(world_script)
		world_probe.call("configure", topic_index)
		assert(world_probe.has_node(expected_world_nodes[topic_index]), "Each technology direction must build its own 3D environment")
		if topic_index == 0:
			assert(world_probe.has_node("HeadUnitScreen"), "Universal 9-inch Android screen proxy is missing")
			assert(world_probe.has_node("Android_9inch_ImportedModel"), "Automotive scene must display the imported universal 9-inch GLB")
			assert(world_probe.has_node("HeadUnitWelcomeTitle"), "Android launcher header is missing")
			assert(world_probe.has_node("HeadUnitNowPlaying"), "Android media strip is missing")
			assert(world_probe.has_node("HeadUnitTopTrim") and world_probe.has_node("HeadUnitBottomTrim"), "Head-unit precision trim is missing")
			assert(world_probe.has_node("HeadUnitStatusLed"), "Head-unit status indicator is missing")
			# Automotive room must be a spatial laboratory, not only a floating head-unit mockup.
			for architectural_node in [
				"LabLeftStructuralWall", "LabRightStructuralWall", "LabRearStructuralWall",
				"LabCeilingMain", "LabCeilingRib_00", "LabCentralInspectionLane",
				"AmplifierDisplayPlinth", "FourChannelAmplifier",
				"RearBayGlassPartition", "AudioZoneTitle",
				"EntrancePortalPillar_Left", "EntrancePortalHeader"
			]:
				assert(world_probe.has_node(architectural_node), "Automotive laboratory architecture is incomplete: " + architectural_node)
			assert(int(world_probe.get_meta("architectural_depth_layers")) >= 5, "Automotive laboratory must preserve five spatial depth layers")
			assert(str(world_probe.get_meta("visual_status")) == "needs_godot_render_capture_and_device_review", "Automotive visual review status must not be marked complete before captures")
			var android_screen := world_probe.get_node("HeadUnitScreen") as MeshInstance3D
			var android_screen_mesh := android_screen.mesh as BoxMesh
			assert(is_equal_approx(android_screen_mesh.size.x / android_screen_mesh.size.y, 16.0 / 9.0), "Generic Android screen must preserve the 16:9 landscape ratio")
			assert(str(world_probe.get_meta("device_model")) == "Universal 9-inch Android head unit", "Automotive scene must identify the generic 9-inch Android unit")
			assert(str(world_probe.get_meta("device_asset_status")) == "verified_redistributable_asset", "Original CC0 head-unit asset must pass the redistribution gate")
			assert(ResourceLoader.exists("res://assets/models/android_head_unit_9inch.glb"), "Original universal 9-inch Android GLB is missing")
			assert(str(world_probe.get_meta("device_asset_source")) == "original_project_model_cc0_1_0", "Generic head-unit asset provenance must remain explicit")
			assert(int(world_probe.get_meta("nominal_face_width_mm")) == 228 and int(world_probe.get_meta("nominal_face_height_mm")) == 130, "Nominal visual envelope must remain consistent")
			assert(str(world_probe.get_meta("display_resolution")) == "1920x1080", "Generic Android display resolution metadata is incorrect")
			for equalizer_index in range(9):
				assert(world_probe.has_node("HeadUnitEqualizer_%02d" % equalizer_index), "Animated Android head-unit equalizer bar is missing")
			assert(world_probe.has_node("SpectralGT_RS"), "Automotive world must display the central licensed vehicle model")
			assert(world_probe.has_node("CameraObstacle_CenterVehicle"), "Central vehicle must block camera traversal through its body")
			assert(world_probe.has_node("FourChannelAmplifier/AmplifierTopDeck"), "Four-channel amplifier must be a layered 3D assembly")
			assert(world_probe.has_node("FourChannelAmplifier/AmplifierHeatsinkFin_00"), "Amplifier must include visible heatsink geometry")
			assert(world_probe.has_node("FourChannelAmplifier/AmplifierRCA_Socket_0"), "Amplifier must expose physical signal-input sockets")
			assert(world_probe.has_node("FourChannelAmplifier/AmplifierTerminal_0"), "Amplifier must expose physical power terminals")
			for hotspot_id in ["amplifier_overview", "amplifier_signal_inputs", "amplifier_channel_outputs", "amplifier_gain_filters", "amplifier_power_safety"]:
				assert(world_probe.has_node("FourChannelAmplifier/Hotspot_" + hotspot_id), "Amplifier learning hotspot is missing: " + hotspot_id)
				var hotspot := world_probe.get_node("FourChannelAmplifier/Hotspot_" + hotspot_id)
				assert(hotspot.has_method("set_highlighted") and hotspot.has_method("get_focus_distance"), "Interactive object must expose reusable highlight and focus APIs")
			assert(not world_probe.has_node("Diagnostic_Left_ScreenInset") and not world_probe.has_node("Diagnostic_Right_ScreenInset"), "Legacy diagnostic stations must be removed from the automotive world")
			assert(not world_probe.has_node("OscilloscopeCartInstrument") and not world_probe.has_node("OscilloscopeProbeLead"), "Legacy oscilloscope cart must be removed from the automotive world")
			assert(world_probe.has_node("HeadUnitBottomControlRail"), "Automotive controls must be placed in a compact dock under the head unit")
			for action_id in ["Wifi", "Bluetooth", "Navigation", "Settings", "Media", "Audio"]:
				assert(world_probe.has_node("CockpitTouch_" + action_id + "/TouchHalo"), "Android head-unit control dock must have a visible circular halo: " + action_id)
				assert(world_probe.has_node("CockpitTouch_" + action_id + "/TouchArea/TouchCollisionShape"), "Android head-unit control dock must have a named touch shape: " + action_id)
				var touch_marker := world_probe.get_node("CockpitTouch_" + action_id) as Node3D
				assert(touch_marker.position.x >= 3.35 and touch_marker.position.x <= 6.70 and touch_marker.position.y < -1.3, "Every automotive control must sit below the display inside the side-station dock: " + action_id)
				var touch_shape := world_probe.get_node("CockpitTouch_" + action_id + "/TouchArea/TouchCollisionShape") as CollisionShape3D
				assert((touch_shape.shape as SphereShape3D).radius <= 0.1001, "Adjacent Android head-unit touch hitboxes must not overlap: " + action_id)
		assert(app.call("_world_subtopics", topic_index).size() >= 3, "Each 3D world must expose contextual subtopics")
		if topic_index == 1:
			assert(app.call("_world_subtopics", 1).size() == 8, "Smart-home world must expose eight practical setup lessons")
			for prop_name in ["SmartHomeHubBody", "SmartHomeHubDisplay", "AliceSpeakerFabricBody", "AliceSpeakerTop", "AliceSpeakerLEDClock", "YandexSmartRemoteBase", "YandexSmartRemoteGlossyTop", "SmartHomeStatusNode_0"]:
				assert(world_probe.has_node(prop_name), "Recognizable smart-home device model is missing: " + prop_name)
			var remote := world_probe.get_node("YandexSmartRemoteBase") as MeshInstance3D
			assert((remote.mesh as CylinderMesh).top_radius > 0.30, "Yandex remote must be modeled as a low circular puck, not a handheld remote")
			assert(world_probe.has_node("AliceSpeakerTopRing"), "Alice speaker must show its distinctive top light ring")
			assert(world_probe.has_node("AlicePurpleKeyLight") and world_probe.has_node("AliceRoseFillLight"), "Smart-home world must use its Alice-inspired purple and rose lighting")
			var smart_topics: Array = app.call("_world_subtopics", 1)
			for required_topic in ["Станция Мини 3", "ИК-пульт YNDX-0006", "Умная лампочка", "Светодиодная лента"]:
				assert(smart_topics.has(required_topic), "Required practical Yandex setup lesson is missing: " + required_topic)
			var smart_lessons: Array = app.get("LESSONS")
			for lesson_index in [15, 16, 17, 18]:
				assert(lesson_index < smart_lessons.size(), "A required Yandex setup lesson is missing from LESSONS")
		world_probe.free()
	assert(app.get("key_light") is DirectionalLight3D, "Dawn reveal light is missing")
	assert(viewport.has_node("NEONLandingPlatformBase"), "NEON's cyan pedestal stage is missing")
	assert(viewport.has_node("NEONLandingPlatformCyanRim"), "Pedestal needs its refined cyan edge light")
	assert(not viewport.has_node("AcademyRearWall"), "The old procedural room must not masquerade as the approved interior photo")
	assert(not viewport.has_node("AcademyLearningKiosk"), "The old procedural kiosk must not masquerade as the approved reference")
	assert(not viewport.has_node("AcademyLoungeSofaSeat"), "The old procedural sofa must not masquerade as the approved reference")
	# The approved academy photo is optional by design: when it is absent,
	# _add_distant_architecture() must use the bundled offline Hubble wallpaper.
	# The selected background branch is already validated above; do not make
	# an unavailable reference photo a hard blocker for NEON/APK validation.
	assert(ResourceLoader.exists("res://assets/models/neon_character.glb"), "VISUAL ACCEPTANCE BLOCKED: a real rigged NEON character model is required; procedural GDScript geometry is not an accepted substitute")
	assert(neon_model.has_node("ImportedNEONModel"), "VISUAL ACCEPTANCE BLOCKED: the approved rigged NEON model is not instantiated")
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
	assert(character.position.z > 3.0, "NEON must begin in the depth of the scene")
	assert(character.has_node("VisualRoot/NEONModel"), "Rigged NEON model scene must remain the active character visual")
	var eon_model := character.get_node("VisualRoot/NEONModel")
	assert(eon_model.has_method("set_expression"), "Imported NEON rig must expose expression-state playback")
	assert(eon_model.get_script().resource_path.ends_with("neon_rigged_model_controller.gd"), "NEON must use the imported-rig controller, not procedural geometry")
	var imported_neon := eon_model.get_node_or_null("ImportedNEONModel") as Node3D
	assert(imported_neon != null, "The real NEON GLB must be instantiated")
	var neon_skeleton := imported_neon.find_child("Skeleton3D", true, false) as Skeleton3D
	assert(neon_skeleton != null, "NEON GLB must contain an imported Skeleton3D")
	if neon_skeleton != null:
		var required_bones := ["Root", "Torso", "Head", "Petal.L", "Petal.R"]
		for bone_name in required_bones:
			assert(neon_skeleton.find_bone(bone_name) >= 0, "NEON articulated skeleton is missing required bone: " + bone_name)
	var neon_animation_player := imported_neon.find_child("AnimationPlayer", true, false) as AnimationPlayer
	assert(neon_animation_player != null, "NEON GLB must import an AnimationPlayer")
	var eye_meshes: Array[MeshInstance3D] = []
	for candidate in imported_neon.find_children("*", "MeshInstance3D", true, false):
		var eye_mesh := candidate as MeshInstance3D
		if eye_mesh != null and eye_mesh.get_blend_shape_count() > 0:
			eye_meshes.append(eye_mesh)
	assert(eye_meshes.size() >= 2, "Both NEON eyes must import facial blend shapes")
	for eye_mesh in eye_meshes:
		assert(eye_mesh.find_blend_shape_by_name("Blink") >= 0, "NEON eye is missing the Blink morph target")
		assert(eye_mesh.find_blend_shape_by_name("Soft_Squint") >= 0, "NEON eye is missing the Soft_Squint morph target")
		assert(eye_mesh.find_blend_shape_by_name("Bright_Wide") >= 0, "NEON eye is missing the Bright_Wide morph target")
	var imported_clips := neon_animation_player.get_animation_list()
	for required_clip in ["Idle", "Greeting", "Listening", "Thinking", "Success"]:
		var found_clip := false
		for clip_name in imported_clips:
			if clip_name == required_clip or clip_name.ends_with("/" + required_clip) or clip_name.ends_with("|" + required_clip):
				found_clip = true
		assert(found_clip, "NEON rig is missing required animation clip: " + required_clip)
	var required_character_parts := [
		"NEON Black Oval Face Visor",
		"NEON Cyan Eye L",
		"NEON Cyan Eye R",
		"NEON Rounded Pearl Head",
		"NEON Sculpted Shield Torso",
		"NEON Floating Pearl Petal L",
		"NEON Floating Pearl Petal R",
		"NEON Levitation Core"
	]
	for part_name in required_character_parts:
		assert(imported_neon.find_child(part_name, true, false) != null, "Imported NEON GLB is missing required character part: " + part_name)
	# NEON is intentionally plain pearl-white; no character ornament meshes are expected.
	var imported_mesh_count := imported_neon.find_children("*", "MeshInstance3D", true, false).size()
	assert(imported_mesh_count >= 12, "NEON GLB must preserve all 12 generated mesh components; found %d" % imported_mesh_count)
	eon_model.call("set_expression", "friendly")
	assert(neon_animation_player.is_playing() and (neon_animation_player.current_animation == "Greeting" or neon_animation_player.current_animation.ends_with("|Greeting")), "NEON greeting must play its imported rig animation")
	eon_model.call("set_expression", "listening")
	assert(neon_animation_player.current_animation.ends_with("Listening"), "NEON listening state must use its dedicated animation")
	eon_model.call("set_expression", "thinking")
	assert(neon_animation_player.current_animation.ends_with("Thinking"), "NEON thinking state must use its dedicated animation")
	for eye_mesh in eye_meshes:
		var squint_index := eye_mesh.find_blend_shape_by_name("Soft_Squint")
		assert(is_equal_approx(eye_mesh.get_blend_shape_value(squint_index), 0.30), "Thinking must apply a restrained eye squint")
	eon_model.call("set_expression", "success")
	assert(neon_animation_player.current_animation.ends_with("Success"), "NEON success state must use its dedicated animation")
	for eye_mesh in eye_meshes:
		var wide_index := eye_mesh.find_blend_shape_by_name("Bright_Wide")
		assert(is_equal_approx(eye_mesh.get_blend_shape_value(wide_index), 0.34), "Success must widen the cyan eyes")
	eon_model.call("set_expression", "idle")
	assert(neon_animation_player.current_animation.ends_with("Idle"), "NEON must return to its idle animation")
	var eon_controller_script: Script = character.get_script()
	assert(eon_controller_script != null and eon_controller_script.source_code.contains("_state_yaw"), "NEON controller must include restrained greeting and thinking gestures")
	app.call("_skip_intro")
	await process_frame
	assert(app.get("current_screen") == "universe", "Skip should reveal the interactive technology universe")
	assert(app.get("intro_seen") == true, "Skipping the introduction must be remembered")
	assert(app.get("holograms").size() == 7, "Seven spatial technology holograms must be created")
	for panel in app.get("holograms"):
		assert(panel is Node3D, "Technology direction must be a 3D object")
		assert(panel.has_node("LuminousCore/GlowingGlassSphere"), "Topic must use a glowing spherical plasma hologram")
		assert(panel.has_node("LuminousCore"), "Energy sphere must retain its animated luminous core container")
		assert(panel.has_node("LuminousCore/LightningArc_00_00"), "Energy sphere must show physical branching ball-lightning discharges")
		assert(panel.has_node("LuminousCore/LightningBranch_00_02"), "Energy sphere must include secondary electrical branches")
		assert(panel.has_node("LuminousCore/LightningSpark_00_02"), "Electrical branches must terminate in bright plasma sparks")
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
	var car_world := app.get("active_world") as Node3D
	var car_camera_rig := car_world.get_node_or_null("NEONFirstPersonCameraRig") as Node3D
	assert(car_camera_rig != null, "Every thematic world must activate the shared first-person camera after portal arrival")
	assert(is_equal_approx(car_camera_rig.position.x, 5.0), "The automotive first-person camera must spawn at the offset head-unit station")
	assert(car_camera_rig.has_method("move_to_world_point") and car_camera_rig.has_method("approach_node") and car_camera_rig.has_method("guide_to_node"), "Camera must support smooth approaches and automatic object framing")
	assert(car_world.has_node("CameraObstacle_LeftWall") and car_world.has_node("CameraObstacle_RightWall") and car_world.has_node("CameraObstacle_RearWall"), "Automotive room shell must have physical camera collision proxies")
	assert(car_world.has_node("CameraObstacle_CenterVehicle") and car_world.has_node("CameraObstacle_AmplifierPedestal"), "Vehicle and amplifier display must have camera collision proxies")
	assert(not car_world.has_node("CameraObstacle_Diagnostic_Left") and not car_world.has_node("CameraObstacle_RearBayWorkbench"), "Legacy diagnostic collision proxies must not remain in the new detailing center")
	assert(car_camera_rig.has_method("_can_occupy"), "Camera must validate capsule clearance before moving")
	await physics_frame
	assert(not car_camera_rig.call("_can_occupy", Vector3(0.0, -0.48, 2.0)), "Camera capsule must not pass through the central vehicle body")
	assert(is_equal_approx(float(car_camera_rig.get("room_max_z")), 8.2), "Camera navigation must extend into the rear engineering bay")
	var car_player_camera := car_camera_rig.get_node_or_null("PlayerViewCamera") as Camera3D
	assert(car_player_camera != null and car_player_camera.current, "The free-look camera must become the active phone view after arrival")
	var saved_camera_position := car_camera_rig.position
	var configured_half_width := float(car_camera_rig.get("room_half_width"))
	var configured_min_z := float(car_camera_rig.get("room_min_z"))
	var configured_max_z := float(car_camera_rig.get("room_max_z"))
	var configured_eye_height := float(car_camera_rig.get("eye_height"))
	assert(car_camera_rig.is_processing(), "The first-person camera must have its runtime process callback enabled")
	assert(car_camera_rig.has_method("clamp_to_room_bounds"), "The first-person camera must expose its boundary enforcement method")
	car_camera_rig.position = Vector3(configured_half_width + 100.0, configured_eye_height + 5.0, configured_max_z + 100.0)
	car_camera_rig.call("clamp_to_room_bounds")
	print("Camera boundary diagnostic: position=%s half_width=%s z=[%s,%s] eye_height=%s" % [car_camera_rig.position, configured_half_width, configured_min_z, configured_max_z, configured_eye_height])
	assert(absf(car_camera_rig.position.x) <= configured_half_width + 0.001, "The first-person camera must remain inside its configured room width")
	assert(is_equal_approx(car_camera_rig.position.y, configured_eye_height), "The first-person camera must preserve its configured eye height")
	assert(car_camera_rig.position.z >= configured_min_z - 0.001 and car_camera_rig.position.z <= configured_max_z + 0.001, "The first-person camera must remain inside its configured room depth")
	car_camera_rig.position = saved_camera_position
	# Verify the guided camera can smoothly reach a clear teaching waypoint.
	var guided_camera_target := car_world.to_global(Vector3(0.0, -0.48, -3.0))
	car_camera_rig.call("move_to_world_point", guided_camera_target, 0.2)
	await create_timer(0.35).timeout
	assert(absf(float(car_camera_rig.position.z) - (-3.0)) < 0.15, "Guided camera movement must finish at the requested collision-free teaching waypoint")
	assert(app.get("active_world") is Node3D, "A dedicated thematic 3D world must be instantiated")
	assert(app.get("active_world").has_node("HeadUnitScreen"), "The automotive world must open the standalone head-unit screen")
	assert(app.get("active_world").has_node("LabCeilingMain"), "Automotive lab must have a real enclosing ceiling")
	assert(app.get("active_world").has_node("LabLeftStructuralWall") and app.get("active_world").has_node("LabRightStructuralWall"), "Automotive lab must have both enclosing side walls")
	assert(app.get("active_world").has_node("RearBayGlassPartition"), "Automotive lab must reveal a secondary engineering bay")
	assert(app.get("active_world").has_node("SpectralGT_RS"), "The detailing center must instantiate the central vehicle model")
	assert(app.get("active_world").has_node("FourChannelAmplifier"), "The detailing center must instantiate the interactive amplifier display")
	assert(app.get("active_world").has_signal("learning_object_selected"), "Thematic world must expose the reusable learning-object selection signal")
	# Runtime Area3D children are checked here, after the thematic world entered the scene tree.
	for hotspot_id in ["amplifier_overview", "amplifier_signal_inputs", "amplifier_channel_outputs", "amplifier_gain_filters", "amplifier_power_safety"]:
		assert(app.get("active_world").has_node("FourChannelAmplifier/Hotspot_" + hotspot_id + "/InteractionArea/CollisionShape"), "Runtime amplifier hotspot must create its touch Area3D: " + hotspot_id)
	assert(not app.get("active_world").has_node("Diagnostic_Left_ScreenInset") and not app.get("active_world").has_node("OscilloscopeCartInstrument"), "Legacy diagnostic equipment must not appear in the new automotive world")
	assert((app.get("active_world") as Node3D).scale.is_equal_approx(Vector3.ONE * 0.55), "Head-unit screen must be scaled for the portrait phone viewport")
	assert(app.get("character").position.is_equal_approx(Vector3(1.28, 1.45, 0.25)), "NEON must remain compact and fully framed beside the automotive head unit")
	for screen_node in ["HeadUnitWelcomeTitle", "HeadUnitTile_0", "HeadUnitTile_4", "HeadUnitNowPlaying", "HeadUnitBottomDock"]:
		assert(app.get("active_world").has_node(screen_node), "The head-unit launcher component is missing: " + screen_node)
	assert(app.get("world_holograms").is_empty(), "Automotive lessons must be selected on the head-unit screen, not through floating orbs")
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
	assert(app.get("world_holograms").is_empty(), "Automotive launcher should not be obscured by floating lesson orbs")
	app.call("_open_world_subtopic", 0, 0)
	await process_frame
	assert(app.get("current_screen") == "world_lesson", "A world subtopic must open its practical lesson without leaving the world")
	assert(app.get("current_lesson") == 0, "Car Wi-Fi practical lesson must be available")
	assert(app.get("lesson_step") == 0, "Practical lesson must start from its first step")
	app.call("_close_lesson")
	var smart_lesson_ids := [8, 15, 16, 17, 18, 10, 13, 14]
	var smart_lesson_titles := ["Подключить умный дом к Wi-Fi", "Подключить Яндекс Станцию Мини 3", "Подключить ИК-пульт Яндекса YNDX-0006", "Подключить умную лампочку Яндекса", "Подключить умную светодиодную ленту Яндекса", "Создать и настроить умный хаб", "Создать сценарий умного дома", "Если умное устройство не подключается"]
	var lesson_catalog: Array = app.get("LESSONS")
	for smart_index in range(smart_lesson_ids.size()):
		var lesson_id: int = smart_lesson_ids[smart_index]
		assert(lesson_catalog[lesson_id].title == smart_lesson_titles[smart_index], "Smart-home lesson title mismatch")
		assert(lesson_catalog[lesson_id].steps.size() >= 5, "Smart-home lesson must contain detailed steps")
	assert(app.call("_world_subtopics", 1).size() == smart_lesson_ids.size(), "Smart-home subtopics and lessons must stay aligned")
	app.call("_show_lesson", 8)
	await process_frame
	assert(app.get("lesson_text").text.contains("ШАГ 1 ИЗ"), "Lesson screen must show the active step text")
	assert(app.get("lesson_text").visible, "Lesson instruction panel must be visible during a lesson")
	assert(app.get("lesson_support_controls").visible, "Lesson support actions must be visible during a lesson")
	assert(app.get("lesson_controls").get_node("NextLessonStep").text == "Готово, дальше", "The primary lesson action must explicitly ask for user confirmation")
	assert(app.get("lesson_controls").get_node("NextLessonStep").text != "Следующий шаг", "The lesson must not imply automatic advancement")
	assert(app.get("_estimate_speech_duration").call("Длинная русская инструкция для подключения и настройки умного устройства.") > 5.0, "TTS timing must preserve the approved natural pacing for longer instructions")
	app.call("_next_lesson_step")
	assert(app.get("lesson_step") == 1, "The user confirmation action must advance exactly one lesson step")
	assert(int(app.get("progress").get_value("lessons", "lesson_8_step", -1)) == 1, "The current lesson step must be saved locally")
	app.call("_lesson_not_worked")
	assert(app.get("lesson_step") == 1, "Reporting a failed attempt must not advance the lesson")
	app.call("_repeat_lesson_step")
	assert(app.get("lesson_step") == 1, "Repeating a lesson step must keep the current step")
	app.call("_show_lesson_help")
	assert(app.get("lesson_step") == 1, "Requesting help must not advance the lesson")
	app.call("_close_lesson")
	await process_frame
	app.call("_show_lesson", 8)
	await process_frame
	assert(app.get("lesson_step") == 1, "Reopening a lesson must restore the last saved step")
	app.call("_previous_lesson_step")
	assert(app.get("lesson_step") == 0, "The previous action must return to the prior step")
	app.call("_close_lesson")
	await process_frame
	assert(app.get("current_screen") == "world", "Closing a lesson must return to its thematic 3D world")
	var cockpit_action_lessons := {"wifi": 0, "bluetooth": 3, "navigation": 4, "settings": 5, "media": 6, "audio": 6}
	var amplifier_lessons: Array = app.get("LESSONS")
	assert(amplifier_lessons.size() == 27, "Five practical four-channel amplifier lessons must be registered")
	var amplifier_titles := ["Знакомство с четырёхканальным усилителем", "Входы сигнала усилителя", "Выходы четырёх каналов", "Регуляторы Gain и фильтры", "Питание, масса и предохранитель"]
	for amplifier_index in range(amplifier_titles.size()):
		assert(amplifier_lessons[22 + amplifier_index].title == amplifier_titles[amplifier_index], "Amplifier lesson catalog order or title is incorrect")
	var amplifier_overview_hotspot: Node = app.get("active_world").get_node("FourChannelAmplifier/Hotspot_amplifier_overview")
	amplifier_overview_hotspot.emit_signal("selected", "amplifier_overview")
	await process_frame
	assert(app.get("current_screen") == "world_lesson" and app.get("current_lesson") == 22, "Selecting the amplifier overview hotspot must open its practical guided lesson")
	app.call("_close_lesson")
	await process_frame
	# The amplifier hotspot test above intentionally guides the camera away from the head unit.
	# Restore the authored cockpit spawn pose before validating the six physical touch targets.
	var cockpit_touch_rig := app.get("active_world").get_node("NEONFirstPersonCameraRig") as Node3D
	# Cancel any unfinished guided approach/rotation before restoring the exact spawn pose.
	var pending_position_tween: Tween = cockpit_touch_rig.get("_guided_tween")
	if pending_position_tween != null and pending_position_tween.is_running():
		pending_position_tween.kill()
	var pending_look_tween: Tween = cockpit_touch_rig.get("_guided_look_tween")
	if pending_look_tween != null and pending_look_tween.is_running():
		pending_look_tween.kill()
	cockpit_touch_rig.set("_move_vector", Vector2.ZERO)
	cockpit_touch_rig.set("_move_touch", -1)
	cockpit_touch_rig.set("_look_touch", -1)
	cockpit_touch_rig.position = Vector3(5.0, -0.48, -6.4)
	cockpit_touch_rig.set("_yaw", PI)
	cockpit_touch_rig.set("_pitch", 0.0)
	cockpit_touch_rig.rotation = Vector3(0.0, PI, 0.0)
	var cockpit_touch_camera := cockpit_touch_rig.get_node("PlayerViewCamera") as Camera3D
	cockpit_touch_camera.rotation = Vector3.ZERO
	await process_frame
	await physics_frame
	assert(cockpit_touch_rig.position.is_equal_approx(Vector3(5.0, -0.48, -6.4)), "Cockpit touch validation must begin from the authored head-unit station after guided camera tweens are cancelled")
	var touch_viewport := app.get("world_viewport") as SubViewport
	var touch_host := app.get_node("ImmersiveWorld") as SubViewportContainer
	var touch_camera := app.get("camera") as Camera3D
	var cockpit_camera_rig := app.get("active_world").get_node("NEONFirstPersonCameraRig") as Node3D
	var root_viewport := app.get_viewport()
	assert(touch_host.mouse_filter == Control.MOUSE_FILTER_STOP, "The SubViewportContainer must receive and forward touchscreen events")
	assert(Input.is_emulating_mouse_from_touch(), "Android touch input must be converted to mouse events for 3D physics picking")
	for action_id in cockpit_action_lessons:
		var marker := app.get("active_world").get_node("CockpitTouch_" + action_id.capitalize()) as Node3D
		assert(marker != null, "The requested cockpit touch marker is missing: " + action_id)
		assert(not touch_camera.is_position_behind(marker.global_position), "Cockpit control must face the active camera: " + action_id)
		var viewport_position := touch_camera.unproject_position(marker.global_position)
		print("Cockpit touch projection: action=%s marker=%s screen=%s viewport=%s camera=%s rotation=%s fov=%s host=%s" % [action_id, marker.global_position, viewport_position, touch_viewport.size, touch_camera.global_position, touch_camera.global_rotation, touch_camera.fov, touch_host.size])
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

	# Exercise the actual smart-home transition and verify the full portrait composition.
	app.call("_open_track", 1)
	var smart_world_wait := 0.0
	while app.get("current_screen") == "portal" and smart_world_wait < 8.0:
		await create_timer(0.1).timeout
		smart_world_wait += 0.1
	assert(app.get("current_screen") == "world", "Smart-home portal transition must complete")
	var smart_camera_rig := (app.get("active_world") as Node3D).get_node_or_null("NEONFirstPersonCameraRig") as Node3D
	assert(smart_camera_rig != null and smart_camera_rig.has_method("approach_node"), "Smart-home world must use the same reusable free-look camera")
	# The previous automotive world has already been freed during portal return.
	# Never reuse its cached Camera3D: resolve the camera from the newly active world.
	var smart_world_camera := smart_camera_rig.get_node_or_null("PlayerViewCamera") as Camera3D
	assert(smart_world_camera != null and is_instance_valid(smart_world_camera), "Smart-home world camera must be alive before projecting its shortcuts")
	assert(smart_world_camera.get_parent() == smart_camera_rig, "Shortcut projection must use the camera owned by the newly active smart-home world")
	assert((app.get("active_world") as Node3D).scale.is_equal_approx(Vector3.ONE * 0.52), "Smart-home environment must be compact for portrait phones")
	assert(app.get("character").position.is_equal_approx(Vector3(0.0, -2.35, 0.25)), "NEON must be lowered into the bottom safe area in smart-home theme")
	assert(app.get("character").scale.is_equal_approx(Vector3.ONE * 0.36), "NEON must be reduced enough to remain fully visible in smart-home theme")
	assert(app.get("world_holograms").size() == 8, "Smart-home theme must show all eight compact shortcuts")
	for smart_orb in app.get("world_holograms"):
		assert(absf(smart_orb.position.x) <= 0.73, "Smart-home shortcuts must stay in the centered two-column grid")
		var smart_screen_position := smart_world_camera.unproject_position(smart_orb.global_position)
		assert(Rect2(Vector2.ZERO, Vector2(viewport.size)).has_point(smart_screen_position), "Every smart-home shortcut must project inside the phone viewport")
	assert(app.get("active_world").has_node("YandexSmartRemoteBase"), "Yandex Smart Remote model must be visible in the smart-home scene")
	assert(app.get("active_world").has_node("AliceSpeakerLEDClock"), "Alice Station Mini speaker must be visible in the smart-home scene")
	app.call("_return_to_academy")
	var smart_return_wait := 0.0
	while (app.get("current_screen") != "universe" or app.get("active_world") != null) and smart_return_wait < 8.0:
		await create_timer(0.1).timeout
		smart_return_wait += 0.1
	assert(app.get("current_screen") == "universe" and app.get("active_world") == null, "Smart-home portal must return cleanly to the academy")

	app.call("_toggle_sound")
	assert(app.get("sound_enabled") == false, "Sound preference did not toggle off")
	assert(FileAccess.file_exists("user://progress.cfg"), "Introduction and sound preferences were not persisted")
	app.call("_toggle_sound")
	assert(app.get("sound_enabled") == true, "Sound preference did not toggle on")

	print("JARVIS KZ smoke test passed: cinematic opening, seven holograms, phone-safe car control dock, recognizable Yandex smart-home devices, portrait shortcut bounds, lowered NEON framing, lessons, portal returns, and local preference persistence.")
	quit(0)
