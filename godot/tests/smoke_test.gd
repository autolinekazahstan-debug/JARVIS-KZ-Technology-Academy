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
	assert(intro_camera.position.is_equal_approx(Vector3(0.0, 0.12, -8.2)), "Camera must keep fixed opening framing without a dolly toward the viewer")
	assert(app.get("character").position.is_equal_approx(Vector3(0.0, 0.0, 3.6)), "NEON must greet in place above the pedestal, not approach the camera")
	var neon_model := app.get("character").get_node_or_null("VisualRoot/NEONModel") as Node3D
	assert(neon_model != null, "Canonical NEON model node is missing")
	var neon_brand := neon_model.get_node_or_null("NEON KZ mark") as Label3D
	assert(neon_brand != null and neon_brand.text == "NEON\nKZ", "Robot chest branding must use the canonical NEON name")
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
	assert(viewport.has_node("EONGoldKickerSpot"), "Warm kicker spotlight must reveal the gold ornament and shell details")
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
	assert(app.get("_estimate_speech_duration").call("Короткая фраза.") >= 3.0, "TTS fallback timing must remain valid")
	assert(app.get("_tts_next_utterance_id") == 0, "TTS utterance IDs should begin cleanly")
	assert(app.get("controls") != null, "Accessibility controls are missing")
	assert(app.get("lesson_text") is Label, "Lesson instructions must be visible on screen")
	assert(app.has_method("_run_lesson_sequence"), "Lessons must have a sequential narrated playback routine")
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
			assert(not world_probe.has_node("SpectralGT_RS"), "Automotive world must show the head unit, not a car model")
			for action_id in ["Wifi", "Bluetooth", "Navigation", "Settings", "Media", "Diagnostics"]:
				assert(world_probe.has_node("CockpitTouch_" + action_id + "/TouchHalo"), "Android head-unit control rail must have a visible touch halo: " + action_id)
				assert(world_probe.has_node("CockpitTouch_" + action_id + "/TouchArea/TouchCollisionShape"), "Android head-unit control rail must have a named touch shape: " + action_id)
				var touch_shape := world_probe.get_node("CockpitTouch_" + action_id + "/TouchArea/TouchCollisionShape") as CollisionShape3D
				assert((touch_shape.shape as SphereShape3D).radius <= 0.1001, "Adjacent Android head-unit touch hitboxes must not overlap: " + action_id)
			assert(not world_probe.has_node("SteeringWheelRim") and not world_probe.has_node("VehicleRoof"), "Car cabin geometry must not clutter the Android head-unit learning screen")
		assert(app.call("_world_subtopics", topic_index).size() >= 3, "Each 3D world must expose contextual subtopics")
		if topic_index == 1:
			assert(app.call("_world_subtopics", 1).size() == 7, "Smart-home world must expose seven practical lessons")
			for prop_name in ["SmartHomeHubBody", "SmartHomeHubDisplay", "AliceSpeakerBody", "SmartIRRemoteBody", "SmartHomeStatusNode_0"]:
				assert(world_probe.has_node(prop_name), "Smart-home teaching prop is missing: " + prop_name)
		world_probe.free()
	assert(app.get("key_light") is DirectionalLight3D, "Dawn reveal light is missing")
	assert(viewport.has_node("NEONLandingPlatformBase"), "NEON's cyan pedestal stage is missing")
	assert(viewport.has_node("NEONLandingPlatformCyanRim"), "Pedestal needs its refined cyan edge light")
	assert(not viewport.has_node("AcademyRearWall"), "The old procedural room must not masquerade as the approved interior photo")
	assert(not viewport.has_node("AcademyLearningKiosk"), "The old procedural kiosk must not masquerade as the approved reference")
	assert(not viewport.has_node("AcademyLoungeSofaSeat"), "The old procedural sofa must not masquerade as the approved reference")
	assert(ResourceLoader.exists("res://assets/reference/NEON_APPROVED_VISUAL_REFERENCE.webp"), "VISUAL ACCEPTANCE BLOCKED: the exact user-approved academy interior photo must be committed before an APK can pass")
	assert(viewport.has_node("ApprovedInteriorReference"), "Approved interior photo must be shown as one intact reference image")
	assert(app.get("character").visible == false, "Do not overlay a second 3D robot on the original photo while it contains the old robot")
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
	assert(character.has_node("VisualRoot/NEONModel"), "Approved NEON model must remain the active character visual")
	var eon_model := character.get_node("VisualRoot/NEONModel")
	assert(eon_model.has_method("_process"), "NEON model must run its procedural idle animation")
	assert(eon_model.has_method("set_expression"), "NEON must expose expressive face states to the character controller")
	assert(eon_model.get_script().source_code.contains("enum FaceExpression"), "NEON expression enum must not collide with Godot native Expression class")
	assert(eon_model.get_script().source_code.contains("_blink_timer"), "EON must have natural autonomous blinking")
	assert(eon_model.get_script().source_code.contains("Expression.LISTENING"), "EON must support distinct listening expression")
	eon_model.call("set_expression", "friendly")
	eon_model.call("set_expression", "thinking")
	eon_model.call("set_expression", "success")
	assert(eon_model.has_node("Pearl rounded head shell"), "NEON must have the separate rounded pearl head from the approved reference")
	assert(eon_model.has_node("Pearl greeting petal"), "NEON must have long pearl greeting petals")
	assert(eon_model.has_node("Obsidian oval face display"), "NEON must retain its glossy black face display")
	var neon_head := eon_model.get_node("Pearl rounded head shell") as MeshInstance3D
	assert(neon_head.scale.x >= 0.67 and neon_head.scale.y >= 0.46, "NEON head must retain the broad rounded silhouette from the approved reference")
	assert(eon_model.has_node("Obsidian neck pivot"), "NEON must have the short dark neck joint visible in the reference")
	var neon_mark := eon_model.get_node("NEON KZ mark") as Label3D
	assert(neon_mark.text == "NEON\nKZ" and is_equal_approx(neon_mark.rotation_degrees.y, 180.0), "NEON chest brand must be two-line and face the camera, not mirrored")
	assert(eon_model.has_node("Blue luminous crescent eye"), "NEON must retain its luminous cyan crescent eye pair")
	assert(eon_model.get_script().source_code.contains("_build_crescent_eye") and eon_model.get_script().source_code.contains("Mesh.PRIMITIVE_TRIANGLES"), "NEON face must use the approved smiling crescent eye design")
	var neon_eyes: Array = eon_model.get("_eyes")
	assert(neon_eyes.size() == 2, "Both expressive cyan eyes must be built")
	for neon_eye in neon_eyes:
		assert((neon_eye as MeshInstance3D).scale.x >= 0.99, "NEON eyes must not be shrunk to near-invisible slivers")
	assert(eon_model.has_node("Gold central emblem"), "EON must retain the gold chest emblem")
	assert(eon_model.has_node("Kazakh narrow chest ornament inlay"), "NEON must have a narrow Kazakh ornament inlay on the front shell")
	assert(eon_model.has_node("Kazakh chest ornament fine edge A") and eon_model.has_node("Kazakh chest ornament fine edge B"), "The chest ornament must have refined narrow edge piping")
	assert(not eon_model.has_node("Kazakh Qoshqar Muiiz left spiral") and not eon_model.has_node("Kazakh Qoshqar Muiiz right spiral"), "Oversized chest curls must not return")
	var tumarsha_count := 0
	for ornament_child in eon_model.get_children():
		if str(ornament_child.name).begins_with("Kazakh Tumarsha stitch"):
			tumarsha_count += 1
	assert(tumarsha_count == 10, "The chest inlay must contain five paired small қошқар мүйіз motifs")
	var fin_nodes: Array = eon_model.get("_fins")
	assert(fin_nodes.size() == 2, "Both greeting petals must exist")
	for fin_node in fin_nodes:
		for petal_child in fin_node.get_children():
			assert(not str(petal_child.name).begins_with("Kazakh Kus Kanaty"), "Moving side petals must remain smooth pearl-white, without detached gold feather decorations")
	assert(eon_model.get_script().source_code.contains("_front_shell_point"), "The chest ornament must follow the curved front shell")
	assert(eon_model.get_script().source_code.contains("_friendly_elapsed"), "Greeting petal must animate from the greeting state, not global idle time")
	eon_model.call("set_expression", "friendly")
	eon_model.call("_process", 0.67)
	assert((fin_nodes[1] as Node3D).rotation.z > 0.05 and (fin_nodes[1] as Node3D).rotation.z < 0.5, "The right petal must make a restrained, natural greeting gesture")
	eon_model.call("set_expression", "idle")
	var ornament_material := eon_model.get("gold") as StandardMaterial3D
	assert(ornament_material.emission_enabled and ornament_material.emission_energy_multiplier >= 0.5 and ornament_material.emission_energy_multiplier <= 1.2, "Kazakh ornament gold must remain strongly visible in low light")
	assert(ornament_material.cull_mode == BaseMaterial3D.CULL_DISABLED, "Kazakh ornament tubes must be visible from both sides")
	assert(eon_model.has_node("Unified pearl egg pod"), "EON must retain the smooth aerodynamic pearl silhouette")
	assert(eon_model.has_node("Cyan levitation glow"), "EON must retain the animated levitation reactor")
	var eon_controller_script: Script = character.get_script()
	assert(eon_controller_script != null and eon_controller_script.source_code.contains("_state_yaw"), "EON controller must include expressive greeting and thinking gestures")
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
	assert(app.get("active_world") is Node3D, "A dedicated thematic 3D world must be instantiated")
	assert(app.get("active_world").has_node("HeadUnitScreen"), "The automotive world must open the standalone head-unit screen")
	assert(not app.get("active_world").has_node("SpectralGT_RS"), "Automotive world must not instantiate a car model")
	assert((app.get("active_world") as Node3D).scale.is_equal_approx(Vector3.ONE * 0.55), "Head-unit screen must be scaled for the portrait phone viewport")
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
	var smart_lesson_ids := [8, 9, 10, 11, 12, 13, 14]
	var smart_lesson_titles := ["Подключить умный дом к Wi-Fi", "Подключить Алису и добавить устройство", "Создать и настроить умный хаб", "Подключить умный пульт для телевизора и техники", "Добавить Zigbee-лампу или датчик к хабу", "Создать сценарий умного дома", "Если умное устройство не подключается"]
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
	assert(app.get("_estimate_speech_duration").call("Длинная русская инструкция для подключения и настройки умного устройства.") > 7.0, "TTS timing must not use the old short fixed watchdog")
	app.call("_close_lesson")
	await process_frame
	assert(app.get("current_screen") == "world", "Closing a lesson must return to its thematic 3D world")
	var cockpit_action_lessons := {"wifi": 0, "bluetooth": 3, "navigation": 4, "settings": 5, "media": 6, "diagnostics": 7}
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

	print("JARVIS KZ smoke test passed: cinematic opening, 3D stage, offline audio/TTS fallback, seven holograms, Teyes-inspired head-unit launcher, six touchscreen app actions including diagnostics, practical lesson entry/exit, complete portal return to academy, and local preference persistence.")
	quit(0)

# [build-apk] Final acceptance run for traditional Kazakh ornament geometry and greeting motion.

# [build-apk] Acceptance checks count the petal ornaments beneath their moving parent nodes.
