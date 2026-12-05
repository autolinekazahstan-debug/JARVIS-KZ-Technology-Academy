extends Control

const JARVIS_MODEL_PATH := "res://assets/jarvis/JARVIS_KZ_ANDROID.glb"

const TRACKS := [
	{"title": "Автомобильные технологии", "description": "Android-магнитолы, настройки и полезные приложения.", "symbol": "01"},
	{"title": "Умный дом", "description": "Телевизоры, проекторы и домашние серверы.", "symbol": "02"},
	{"title": "Искусственный интеллект", "description": "ChatGPT, голосовые помощники и ИИ-агенты.", "symbol": "03"},
	{"title": "Создание приложений", "description": "Первые APK, сайты и цифровые проекты.", "symbol": "04"},
	{"title": "Медиа и творчество", "description": "Видео, фотографии, дизайн и цифровое творчество.", "symbol": "05"}
]

const LESSON_STEPS := [
	{"title": "Сформулируй задачу", "body": "Начни с понятной цели. Напиши, что именно ты хочешь получить от искусственного интеллекта."},
	{"title": "Добавь контекст", "body": "Расскажи, для кого нужен результат, на каком устройстве работаешь и какие есть ограничения."},
	{"title": "Выбери формат", "body": "Попроси ответить списком, пошаговой инструкцией или коротким объяснением с примерами."},
	{"title": "Уточняй результат", "body": "Если ответ непонятен, попроси объяснить проще. Важные факты всегда проверяй."}
]

const BG := Color("#071321")
const PANEL := Color("#10243A")
const PANEL_LIGHT := Color("#17334D")
const CYAN := Color("#42D9F5")
const TEXT_MAIN := Color("#F3F8FC")
const TEXT_MUTED := Color("#B8C9D8")

var current_track := 2
var lesson_step := 0
var sound_enabled := true
var lesson_completed := false
var current_screen := "welcome"
var progress := ConfigFile.new()
var content: VBoxContainer
var jarvis_stage: Node3D
var jarvis_root: Node3D
var jarvis_animation_player: AnimationPlayer
var jarvis_idle_time := 0.0
var ui_width := 720.0

func _ready() -> void:
	_load_progress()
	_show_welcome()

func _process(delta: float) -> void:
	if is_instance_valid(jarvis_stage):
		jarvis_idle_time += delta
		jarvis_stage.rotation.y = sin(jarvis_idle_time * 0.32) * 0.055
	if is_instance_valid(jarvis_root):
		jarvis_root.position.y = sin(jarvis_idle_time * 1.25) * 0.025

func _load_progress() -> void:
	var load_error := progress.load("user://progress.cfg")
	if load_error == OK:
		lesson_completed = progress.get_value("academy", "first_lesson_completed", false)
		sound_enabled = progress.get_value("settings", "sound_enabled", true)
	elif load_error != ERR_FILE_NOT_FOUND:
		push_warning("Не удалось прочитать сохранённый прогресс: %s" % error_string(load_error))

func _save_progress() -> Error:
	progress.set_value("academy", "first_lesson_completed", lesson_completed)
	progress.set_value("settings", "sound_enabled", sound_enabled)
	var save_error := progress.save("user://progress.cfg")
	if save_error != OK:
		push_error("Не удалось сохранить прогресс: %s" % error_string(save_error))
	return save_error

func _clear_screen() -> void:
	jarvis_stage = null
	jarvis_root = null
	jarvis_animation_player = null
	for child in get_children():
		child.queue_free()

	var viewport_size := get_viewport_rect().size
	ui_width = maxf(320.0, viewport_size.x)
	var background := ColorRect.new()
	background.color = BG
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var margin := MarginContainer.new()
	var side_margin := int(clampf(ui_width * 0.055, 18.0, 38.0))
	margin.add_theme_constant_override("margin_left", side_margin)
	margin.add_theme_constant_override("margin_right", side_margin)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 34)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(margin)

	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 18)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(content)

func _eyebrow(text: String) -> void:
	var label := Label.new()
	label.text = text.to_upper()
	label.add_theme_color_override("font_color", CYAN)
	label.add_theme_font_size_override("font_size", int(clampf(ui_width * 0.027, 15.0, 19.0)))
	content.add_child(label)

func _title(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", TEXT_MAIN)
	label.add_theme_font_size_override("font_size", int(clampf(ui_width * 0.058, 30.0, 43.0)))
	label.add_theme_constant_override("line_spacing", 5)
	content.add_child(label)

func _body(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", TEXT_MUTED)
	label.add_theme_font_size_override("font_size", int(clampf(ui_width * 0.034, 19.0, 25.0)))
	label.add_theme_constant_override("line_spacing", 7)
	content.add_child(label)

func _button_style(color: Color, border_color: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border_color
	style.set_border_width_all(1 if border_color.a > 0.0 else 0)
	style.set_corner_radius_all(18)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 15
	style.content_margin_bottom = 15
	return style

func _button(text: String, action: Callable, secondary := false) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, maxf(68.0, ui_width * 0.105))
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", int(clampf(ui_width * 0.034, 19.0, 24.0)))
	button.add_theme_color_override("font_color", TEXT_MAIN)
	button.add_theme_color_override("font_hover_color", TEXT_MAIN)
	button.add_theme_stylebox_override("normal", _button_style(PANEL_LIGHT if secondary else Color("#087D9B"), Color("#28506B") if secondary else CYAN))
	button.add_theme_stylebox_override("hover", _button_style(Color("#20506A") if secondary else Color("#1099B8"), CYAN))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#0B4058")))
	button.pressed.connect(action)
	content.add_child(button)

func _card_label(text: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _button_style(PANEL, Color("#25445D")))
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", TEXT_MUTED)
	label.add_theme_font_size_override("font_size", int(clampf(ui_width * 0.032, 18.0, 23.0)))
	label.add_theme_constant_override("line_spacing", 6)
	panel.add_child(label)
	content.add_child(panel)

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _play_first_available_animation(candidates: Array[StringName]) -> bool:
	if not is_instance_valid(jarvis_animation_player):
		return false
	for animation_name in candidates:
		if jarvis_animation_player.has_animation(animation_name):
			jarvis_animation_player.play(animation_name)
			return true
	return false

func _play_jarvis_animation(greeting: bool) -> void:
	if not is_instance_valid(jarvis_animation_player):
		return
	if greeting and _play_first_available_animation([StringName("JARVIS_Greeting"), StringName("Wave")]):
		return
	_play_first_available_animation([StringName("JARVIS_Idle"), StringName("Idle")])

func _play_jarvis_presentation() -> void:
	if not _play_first_available_animation([StringName("JARVIS_Point"), StringName("Point")]):
		_play_jarvis_animation(false)

func _on_jarvis_animation_finished(animation_name: StringName) -> void:
	if animation_name in [
		StringName("JARVIS_Greeting"), StringName("Wave"),
		StringName("JARVIS_Point"), StringName("Point")
	]:
		_play_jarvis_animation(false)

func _jarvis_placeholder(greeting := false) -> void:
	var panel := PanelContainer.new()
	var stage_height := int(clampf(get_viewport_rect().size.y * 0.37, 290.0, 500.0))
	panel.custom_minimum_size = Vector2(0, stage_height)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _button_style(Color("#0B1D30"), Color("#23506B")))
	content.add_child(panel)

	if not ResourceLoader.exists(JARVIS_MODEL_PATH):
		var fallback := Label.new()
		fallback.text = "JARVIS KZ\n3D-персонаж будет доступен после импорта модели."
		fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fallback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fallback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fallback.add_theme_color_override("font_color", TEXT_MUTED)
		fallback.add_theme_font_size_override("font_size", 20)
		panel.add_child(fallback)
		return

	var viewport_container := SubViewportContainer.new()
	viewport_container.custom_minimum_size = Vector2(0, stage_height)
	viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_container.stretch = true
	panel.add_child(viewport_container)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(900, 900)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(viewport)

	jarvis_stage = Node3D.new()
	jarvis_stage.name = "JarvisStage"
	viewport.add_child(jarvis_stage)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 1.15, 4.15)
	jarvis_stage.add_child(camera)
	camera.look_at(Vector3(0.0, 1.12, 0.0), Vector3.UP)
	camera.current = true
	camera.fov = 34.0

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-32.0, -25.0, 0.0)
	key_light.light_energy = 1.5
	jarvis_stage.add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-2.0, 1.8, 2.0)
	fill_light.light_energy = 0.8
	fill_light.omni_range = 7.0
	jarvis_stage.add_child(fill_light)

	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(1.8, 2.1, -1.5)
	rim_light.light_color = CYAN
	rim_light.light_energy = 1.1
	rim_light.omni_range = 6.0
	jarvis_stage.add_child(rim_light)

	var environment := WorldEnvironment.new()
	var world_environment := Environment.new()
	world_environment.background_mode = Environment.BG_COLOR
	world_environment.background_color = Color("#0B1D30")
	world_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world_environment.ambient_light_color = Color("#9BBAD0")
	world_environment.ambient_light_energy = 0.8
	environment.environment = world_environment
	jarvis_stage.add_child(environment)

	var jarvis_scene := load(JARVIS_MODEL_PATH) as PackedScene
	if jarvis_scene == null:
		push_error("Не удалось загрузить GLB-модель Джарвиса.")
		return
	jarvis_root = jarvis_scene.instantiate() as Node3D
	jarvis_root.name = "Jarvis3D"
	jarvis_stage.add_child(jarvis_root)
	jarvis_animation_player = _find_animation_player(jarvis_root)
	if jarvis_animation_player != null:
		jarvis_animation_player.animation_finished.connect(_on_jarvis_animation_finished)
	_play_jarvis_animation(greeting)


func _glass_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.09, 0.15, 0.88)
	style.border_color = Color(0.20, 0.78, 0.92, 0.78)
	style.set_border_width_all(1)
	style.set_corner_radius_all(20)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	style.shadow_color = Color(0.0, 0.65, 0.95, 0.18)
	style.shadow_size = 18
	style.shadow_offset = Vector2(0, 7)
	return style

func _overlay_label(value: String, font_size: int, color: Color, centered := false) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("line_spacing", 5)
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label

func _hologram_ring(node_name: String, radius: float, thickness: float, tint: Color, height: float, tilt: Vector3) -> MeshInstance3D:
	var ring := MeshInstance3D.new()
	ring.name = node_name
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius
	mesh.outer_radius = radius + thickness
	ring.mesh = mesh
	ring.position = Vector3(0.0, height, -0.55)
	ring.rotation_degrees = tilt
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(tint.r, tint.g, tint.b, 0.78)
	material.emission_enabled = true
	material.emission = tint
	material.emission_energy_multiplier = 1.8
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = material
	jarvis_stage.add_child(ring)
	return ring

func _immersive_button(value: String, action: Callable, tilt_degrees := 0.0, node_name := "") -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = value
	button.custom_minimum_size = Vector2(0, 68)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", TEXT_MAIN)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", CYAN)
	button.add_theme_stylebox_override("normal", _glass_style())
	var hover := _glass_style()
	hover.bg_color = Color(0.035, 0.20, 0.28, 0.96)
	hover.border_color = CYAN
	hover.shadow_size = 24
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", _button_style(Color("#123A50"), CYAN))
	button.add_theme_stylebox_override("focus", _glass_style())
	button.rotation = deg_to_rad(tilt_degrees)
	button.pressed.connect(action)
	return button

func _clear_immersive_screen() -> void:
	jarvis_stage = null
	jarvis_root = null
	jarvis_animation_player = null
	for child in get_children():
		child.queue_free()

	var background := ColorRect.new()
	background.name = "ImmersiveBackground"
	background.color = Color("#040D19")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var viewport_container := SubViewportContainer.new()
	viewport_container.name = "FullScreen3D"
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(viewport_container)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(720, 1280)
	viewport.own_world_3d = true
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(viewport)

	jarvis_stage = Node3D.new()
	jarvis_stage.name = "JarvisStage"
	viewport.add_child(jarvis_stage)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 1.12, 5.2)
	camera.fov = 36.0
	jarvis_stage.add_child(camera)
	camera.look_at(Vector3(0.0, 1.05, 0.0), Vector3.UP)
	camera.current = true

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-28.0, -24.0, 0.0)
	key_light.light_energy = 1.45
	jarvis_stage.add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-2.1, 1.8, 2.0)
	fill_light.light_energy = 0.72
	fill_light.omni_range = 7.0
	jarvis_stage.add_child(fill_light)

	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(1.8, 2.3, -1.6)
	rim_light.light_color = CYAN
	rim_light.light_energy = 1.25
	rim_light.omni_range = 7.0
	jarvis_stage.add_child(rim_light)

	var environment_node := WorldEnvironment.new()
	var world_environment := Environment.new()
	world_environment.background_mode = Environment.BG_COLOR
	world_environment.background_color = Color("#061526")
	world_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world_environment.ambient_light_color = Color("#8EBBD4")
	world_environment.ambient_light_energy = 0.7
	world_environment.glow_enabled = true
	world_environment.glow_intensity = 0.65
	world_environment.glow_strength = 0.85
	world_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment_node.environment = world_environment
	jarvis_stage.add_child(environment_node)

	_hologram_ring("HoloRingOuter", 1.62, 0.012, Color("#28C7F0"), 0.72, Vector3(76.0, 0.0, 0.0))
	_hologram_ring("HoloRingInner", 1.30, 0.008, Color("#D7A94A"), 0.72, Vector3(76.0, 0.0, 0.0))
	_hologram_ring("HoloRingVertical", 1.78, 0.009, Color("#2386B7"), 0.72, Vector3(8.0, 0.0, 0.0))

	if ResourceLoader.exists(JARVIS_MODEL_PATH):
		var jarvis_scene := load(JARVIS_MODEL_PATH) as PackedScene
		if jarvis_scene != null:
			jarvis_root = jarvis_scene.instantiate() as Node3D
			jarvis_root.name = "Jarvis3D"
			jarvis_stage.add_child(jarvis_root)
			jarvis_animation_player = _find_animation_player(jarvis_root)
			if jarvis_animation_player != null:
				jarvis_animation_player.animation_finished.connect(_on_jarvis_animation_finished)

	content = VBoxContainer.new()
	content.name = "ImmersiveOverlay"
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_theme_constant_override("separation", 0)
	content.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(content)

	var hud_canvas := Control.new()
	hud_canvas.name = "HudCanvas"
	hud_canvas.custom_minimum_size = Vector2(720, 1280)
	hud_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(hud_canvas)

func _show_immersive_landing(show_tracks: bool) -> void:
	_clear_immersive_screen()
	current_screen = "home" if show_tracks else "welcome"

	var top := VBoxContainer.new()
	top.name = "TopHud"
	top.anchor_left = 0.055
	top.anchor_right = 0.945
	top.anchor_top = 0.025
	top.anchor_bottom = 0.20
	top.offset_top = 10
	top.add_theme_constant_override("separation", 8)
	content.get_node("HudCanvas").add_child(top)

	var eyebrow := _overlay_label("JARVIS KZ  /  ТЕХНОЛОГИЧЕСКАЯ АКАДЕМИЯ", 14, CYAN)
	top.add_child(eyebrow)
	var heading := _overlay_label("Привет! Я Джарвис." if not show_tracks else "Технологии становятся ближе.", 30, TEXT_MAIN)
	top.add_child(heading)

	var bottom := VBoxContainer.new()
	bottom.name = "BottomHud"
	bottom.anchor_left = 0.045
	bottom.anchor_right = 0.955
	bottom.anchor_top = 0.59 if show_tracks else 0.72
	bottom.anchor_bottom = 0.985
	bottom.offset_bottom = -18
	bottom.add_theme_constant_override("separation", 12)
	content.get_node("HudCanvas").add_child(bottom)

	var speech_panel := PanelContainer.new()
	speech_panel.name = "JarvisDialogue"
	speech_panel.add_theme_stylebox_override("panel", _glass_style())
	bottom.add_child(speech_panel)
	var speech := _overlay_label(
		"Какое направление выберем? С чего начнём?" if show_tracks else "Я помогу разобраться в технологиях. Начнём с простого и постепенно перейдём к сложному.",
		20, TEXT_MAIN, true
	)
	speech_panel.add_child(speech)

	if show_tracks:
		var grid := GridContainer.new()
		grid.name = "TrackGrid"
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 10)
		bottom.add_child(grid)
		for i in range(4):
			var index := i
			grid.add_child(_immersive_button(
				str(TRACKS[i].symbol) + "  " + str(TRACKS[i].title),
				func(): _open_track(index),
				-0.8 if i % 2 == 0 else 0.8,
				"Track_%d" % i
			))
		var fifth_index := 4
		bottom.add_child(_immersive_button(
			str(TRACKS[4].symbol) + "  " + str(TRACKS[4].title),
			func(): _open_track(fifth_index), 0.0, "Track_4"
		))
		var utility_row := HBoxContainer.new()
		utility_row.add_theme_constant_override("separation", 10)
		bottom.add_child(utility_row)
		var progress_button := _immersive_button("Мой прогресс", _show_progress, 0.0, "ProgressButton")
		var settings_button := _immersive_button("Настройки", _show_settings, 0.0, "SettingsButton")
		progress_button.custom_minimum_size.y = 54
		settings_button.custom_minimum_size.y = 54
		utility_row.add_child(progress_button)
		utility_row.add_child(settings_button)
		if is_instance_valid(jarvis_animation_player):
			_play_jarvis_presentation()
	else:
		var start_button := _immersive_button("Начать обучение  →", _show_home, 0.0, "StartLearningButton")
		start_button.custom_minimum_size.y = 72
		bottom.add_child(start_button)
		var sound_button := _immersive_button("Звук: " + ("включён" if sound_enabled else "выключен"), _toggle_sound, 0.0, "SoundButton")
		sound_button.custom_minimum_size.y = 54
		bottom.add_child(sound_button)
		if is_instance_valid(jarvis_animation_player):
			_play_jarvis_animation(true)
		else:
			var pending := _overlay_label("3D-персонаж подключается к сцене", 14, TEXT_MUTED, true)
			bottom.add_child(pending)

func _show_welcome() -> void:
	_show_immersive_landing(false)

func _show_home() -> void:
	_show_immersive_landing(true)

func _open_track(index: int) -> void:
	current_track = index
	_show_track()

func _show_track() -> void:
	current_screen = "track"
	_clear_screen()
	_eyebrow("НАПРАВЛЕНИЕ " + str(current_track + 1).pad_zeros(2))
	_title(str(TRACKS[current_track].title))
	_body(str(TRACKS[current_track].description))
	if current_track == 2:
		_card_label("Первый урок · Как правильно задавать вопросы искусственному интеллекту")
		_button("Начать первый урок", _start_lesson)
	else:
		_card_label("Учебная программа этого направления готовится. Раздел появится в следующем обновлении.")
	_button("Назад на главную", _show_home, true)

func _start_lesson() -> void:
	lesson_step = 0
	_show_lesson()

func _show_lesson() -> void:
	current_screen = "lesson"
	_clear_screen()
	_eyebrow("ПРАКТИЧЕСКИЙ УРОК")
	_title("Как общаться с ИИ")
	_body("Шаг %d из %d" % [lesson_step + 1, LESSON_STEPS.size()])
	var progress_bar := ProgressBar.new()
	progress_bar.max_value = LESSON_STEPS.size()
	progress_bar.value = lesson_step + 1
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size.y = 12
	content.add_child(progress_bar)
	_title(str(LESSON_STEPS[lesson_step].title))
	_card_label(str(LESSON_STEPS[lesson_step].body))
	if lesson_step > 0:
		_button("Назад", _previous_lesson_step, true)
	if lesson_step < LESSON_STEPS.size() - 1:
		_button("Следующий шаг", _next_lesson_step)
	else:
		_card_label("Практика: попроси ИИ составить план обучения новой технологии на 7 дней. Укажи свою цель и попроси объяснять каждый шаг простыми словами.")
		_button("Завершить урок", _complete_lesson)
	_button("На главную", _show_home, true)

func _next_lesson_step() -> void:
	lesson_step += 1
	_show_lesson()

func _previous_lesson_step() -> void:
	lesson_step = maxi(0, lesson_step - 1)
	_show_lesson()

func _complete_lesson() -> void:
	lesson_completed = true
	var save_error := _save_progress()
	_clear_screen()
	_eyebrow("ОБУЧЕНИЕ")
	_title("Первый урок пройден!")
	if save_error == OK:
		_body("Отличная работа. Прогресс сохранён на этом устройстве.")
	else:
		_body("Урок пройден, но сохранить прогресс не удалось. Попробуй ещё раз позже.")
	_button("Вернуться на главную", _show_home)

func _show_progress() -> void:
	current_screen = "progress"
	_clear_screen()
	_eyebrow("ТВОИ РЕЗУЛЬТАТЫ")
	_title("Мой прогресс")
	_card_label("Первый урок: " + ("Завершён ✓" if lesson_completed else "Пока не завершён"))
	_body("Прогресс хранится локально на этом устройстве.")
	_button("Назад", _show_home, true)

func _show_settings() -> void:
	current_screen = "settings"
	_clear_screen()
	_eyebrow("ПЕРСОНАЛИЗАЦИЯ")
	_title("Настройки")
	_card_label("Звук: " + ("включён" if sound_enabled else "выключен"))
	_button("Переключить звук", _toggle_sound)
	_button("Назад", _show_home, true)

func _toggle_sound() -> void:
	sound_enabled = not sound_enabled
	_save_progress()
	if current_screen == "welcome":
		_show_welcome()
	elif current_screen == "settings":
		_show_settings()
