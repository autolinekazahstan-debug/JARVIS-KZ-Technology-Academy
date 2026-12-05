extends Control

const TRACKS := [
	{"title":"Автомобильные технологии","subtitle":"Магнитолы, прошивки, подключение","icon":"◈","color":Color("#45d7ff"),"intro":"Помогу разобраться с автомобильной электроникой, магнитолами, подключением и настройками."},
	{"title":"Смартфоны и прошивки","subtitle":"Android, обновления, восстановление","icon":"▣","color":Color("#a78bfa"),"intro":"Разберём прошивку смартфона, обновления, восстановление и безопасные настройки."},
	{"title":"Телевизоры и Smart TV","subtitle":"Приложения, каналы, настройка","icon":"▤","color":Color("#43e0bd"),"intro":"Помогу настроить Smart TV, приложения, IPTV и подключённые устройства."},
	{"title":"Искусственный интеллект","subtitle":"Нейросети, агенты, автоматизация","icon":"✧","color":Color("#6da8ff"),"intro":"Покажу, как использовать нейросети, создавать ИИ-агентов и автоматизировать задачи."},
	{"title":"Приложения и технологии","subtitle":"APK, сайты, цифровые проекты","icon":"⌘","color":Color("#f5c66b"),"intro":"Помогу создать приложение, разобраться с APK, сайтами и цифровыми инструментами."},
	{"title":"Медиа и творчество","subtitle":"Видео, звук, дизайн","icon":"◉","color":Color("#ff8ca8"),"intro":"Разберём создание видео, обработку звука, изображения и современный дизайн."}
]

var current_screen := "welcome"
var selected_track := -1
var sound_enabled := true
var lesson_completed := false
var progress := ConfigFile.new()
var character: Node3D
var speech_voice := ""
var speech_label: Label
var cards_layer: VBoxContainer

func _ready() -> void:
	_load_progress()
	_build_immersive_stage()
	_build_interface()
	_select_russian_voice()
	call_deferred("_welcome_sequence")

func _load_progress() -> void:
	var result := progress.load("user://progress.cfg")
	if result == OK:
		lesson_completed = progress.get_value("academy", "first_lesson_completed", false)
		sound_enabled = progress.get_value("settings", "sound_enabled", true)
	elif result != ERR_FILE_NOT_FOUND:
		push_warning("Не удалось прочитать прогресс: %s" % error_string(result))

func _save_progress() -> void:
	progress.set_value("academy", "first_lesson_completed", lesson_completed)
	progress.set_value("settings", "sound_enabled", sound_enabled)
	var result := progress.save("user://progress.cfg")
	if result != OK:
		push_error("Не удалось сохранить настройки: %s" % error_string(result))

func _build_immersive_stage() -> void:
	# Full-screen 3D world: the character is the interface, not a small header illustration.
	var world_host := SubViewportContainer.new()
	world_host.name = "ImmersiveWorld"
	world_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world_host.stretch = true
	world_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(world_host)

	var viewport := SubViewport.new()
	viewport.name = "EONWorldViewport"
	viewport.size = Vector2i(900, 1600)
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world_host.add_child(viewport)

	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#050b18")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#9fcfff")
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	viewport.add_child(world)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.15, -6.2)
	camera.fov = 38.0
	viewport.add_child(camera)
	camera.look_at(Vector3(0, 0.1, 0), Vector3.UP)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-24, -18, 0)
	key_light.light_energy = 1.45
	key_light.shadow_enabled = true
	viewport.add_child(key_light)

	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(2.4, 1.5, -2.4)
	rim_light.light_color = Color("#35cfff")
	rim_light.light_energy = 1.8
	rim_light.omni_range = 8.0
	viewport.add_child(rim_light)

	var warm_light := OmniLight3D.new()
	warm_light.position = Vector3(-2.2, 0.8, -1.8)
	warm_light.light_color = Color("#d9b77a")
	warm_light.light_energy = 0.65
	warm_light.omni_range = 6.0
	viewport.add_child(warm_light)

	_add_ambient_particles(viewport)

	var character_scene: PackedScene = load("res://scenes/jarvis_character.tscn")
	if character_scene == null:
		push_error("Не удалось загрузить сцену JARVIS EON")
		return
	character = character_scene.instantiate()
	character.position = Vector3(0, 0.0, 0)
	character.scale = Vector3(1.42, 1.42, 1.42)
	viewport.add_child(character)

func _add_ambient_particles(viewport: SubViewport) -> void:
	var particles := GPUParticles3D.new()
	particles.name = "AmbientDataParticles"
	particles.amount = 72
	particles.lifetime = 8.0
	particles.position = Vector3(0, 0, 1.8)
	var particle_mesh := SphereMesh.new()
	particle_mesh.radius = 0.012
	particle_mesh.height = 0.024
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("#62cfff")
	particle_mesh.material = material
	particles.draw_pass_1 = particle_mesh
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0, 1, 0)
	process.spread = 180.0
	process.initial_velocity_min = 0.025
	process.initial_velocity_max = 0.11
	process.gravity = Vector3(0, 0.018, 0)
	process.scale_min = 0.35
	process.scale_max = 1.1
	particles.process_material = process
	viewport.add_child(particles)
	particles.emitting = true

func _build_interface() -> void:
	var shade := ColorRect.new()
	shade.name = "CinematicShade"
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color(0.015, 0.035, 0.075, 0.20)
	add_child(shade)

	var safe := MarginContainer.new()
	safe.name = "SafeInterface"
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 22)
	safe.add_theme_constant_override("margin_right", 22)
	safe.add_theme_constant_override("margin_top", 28)
	safe.add_theme_constant_override("margin_bottom", 24)
	add_child(safe)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	safe.add_child(layout)

	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_child(top)
	var brand := Label.new()
	brand.text = "J A R V I S   K Z"
	brand.add_theme_font_size_override("font_size", 15)
	brand.add_theme_color_override("font_color", Color("#c4e8ff"))
	top.add_child(brand)
	var top_spacer := Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(top_spacer)
	var status := Label.new()
	status.text = "● СИСТЕМА АКТИВНА"
	status.add_theme_font_size_override("font_size", 10)
	status.add_theme_color_override("font_color", Color("#70e8d0"))
	top.add_child(status)

	var center_space := Control.new()
	center_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(center_space)

	var greeting_panel := PanelContainer.new()
	greeting_panel.name = "GreetingGlass"
	greeting_panel.add_theme_stylebox_override("panel", _glass_style(Color("#4fcfff"), 0.16))
	layout.add_child(greeting_panel)

	var greeting_column := VBoxContainer.new()
	greeting_column.add_theme_constant_override("separation", 5)
	greeting_panel.add_child(greeting_column)

	var eyebrow := Label.new()
	eyebrow.text = "ВАШ ЦИФРОВОЙ ПОМОЩНИК"
	eyebrow.add_theme_font_size_override("font_size", 10)
	eyebrow.add_theme_color_override("font_color", Color("#72d9ff"))
	greeting_column.add_child(eyebrow)

	speech_label = Label.new()
	speech_label.text = "Здравствуйте. Я Джарвис."
	speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech_label.add_theme_font_size_override("font_size", 21)
	speech_label.add_theme_color_override("font_color", Color("#f2f8ff"))
	greeting_column.add_child(speech_label)

	var prompt := Label.new()
	prompt.text = "Выберите направление, и я проведу вас по шагам."
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.add_theme_font_size_override("font_size", 13)
	prompt.add_theme_color_override("font_color", Color("#b5c9df"))
	greeting_column.add_child(prompt)

	var section_title := Label.new()
	section_title.text = "ЧЕМ Я МОГУ ПОМОЧЬ?"
	section_title.add_theme_font_size_override("font_size", 11)
	section_title.add_theme_color_override("font_color", Color("#86a9c8"))
	layout.add_child(section_title)

	cards_layer = VBoxContainer.new()
	cards_layer.add_theme_constant_override("separation", 8)
	layout.add_child(cards_layer)
	_build_track_cards()

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_child(bottom)
	var mic_button := Button.new()
	mic_button.text = "◉   ГОВОРИТЬ С ДЖАРВИСОМ"
	mic_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mic_button.custom_minimum_size = Vector2(0, 48)
	mic_button.add_theme_font_size_override("font_size", 13)
	mic_button.add_theme_stylebox_override("normal", _button_style(Color("#164b69"), 0.94))
	mic_button.add_theme_stylebox_override("pressed", _button_style(Color("#247da0"), 1.0))
	mic_button.add_theme_color_override("font_color", Color.WHITE)
	mic_button.pressed.connect(_on_voice_button)
	bottom.add_child(mic_button)

	var settings := Button.new()
	settings.text = "⚙"
	settings.custom_minimum_size = Vector2(48, 48)
	settings.add_theme_font_size_override("font_size", 19)
	settings.add_theme_stylebox_override("normal", _button_style(Color("#14263b"), 0.9))
	settings.pressed.connect(_toggle_sound)
	bottom.add_child(settings)

func _build_track_cards() -> void:
	for child in cards_layer.get_children():
		child.queue_free()
	for i in range(TRACKS.size()):
		var index := i
		var track: Dictionary = TRACKS[index]
		var card := Button.new()
		card.custom_minimum_size = Vector2(0, 58)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.alignment = HORIZONTAL_ALIGNMENT_LEFT
		card.text = "%s   %s\n       %s" % [track.icon, track.title, track.subtitle]
		card.add_theme_font_size_override("font_size", 14)
		card.add_theme_color_override("font_color", Color("#eef7ff"))
		card.add_theme_stylebox_override("normal", _button_style(track.color, 0.14))
		card.add_theme_stylebox_override("hover", _button_style(track.color, 0.24))
		card.add_theme_stylebox_override("pressed", _button_style(track.color, 0.34))
		card.pressed.connect(func(): _open_track(index))
		cards_layer.add_child(card)

func _glass_style(accent: Color, alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.085, 0.14, 0.84)
	style.border_color = Color(accent.r, accent.g, accent.b, 0.52)
	style.set_border_width_all(1)
	style.set_corner_radius_all(18)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

func _button_style(accent: Color, alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(accent.r, accent.g, accent.b, alpha)
	style.border_color = Color(accent.r, accent.g, accent.b, minf(alpha + 0.42, 0.82))
	style.set_border_width_all(1)
	style.set_corner_radius_all(13)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style

func _select_russian_voice() -> void:
	if not ProjectSettings.get_setting("audio/general/text_to_speech", false):
		return
	var voices := DisplayServer.tts_get_voices_for_language("ru")
	if voices.size() > 0:
		speech_voice = voices[0]
	else:
		for voice_info in DisplayServer.tts_get_voices():
			var language := str(voice_info.get("language", "")).to_lower()
			if language.begins_with("ru"):
				speech_voice = str(voice_info.get("id", ""))
				break

func _welcome_sequence() -> void:
	if character != null and character.has_method("greet"):
		character.call("greet")
	await get_tree().create_timer(0.7).timeout
	_speak("Здравствуйте. Я Джарвис, ваш интеллектуальный помощник. Расскажите, что хотите сделать, или выберите направление. Я помогу разобраться шаг за шагом.")

func _speak(message: String) -> void:
	speech_label.text = message
	if sound_enabled and not speech_voice.is_empty():
		DisplayServer.tts_speak(message, speech_voice, 100, 0.96, 0.94, 0, true)

func _on_voice_button() -> void:
	_speak("Голосовое управление появится в следующем этапе. Пока выберите тему на экране, и я покажу понятный маршрут.")

func _open_track(index: int) -> void:
	selected_track = index
	current_screen = "track"
	var track: Dictionary = TRACKS[index]
	_speak(str(track.intro))
	_show_track_detail(track)

func _show_track_detail(track: Dictionary) -> void:
	for child in cards_layer.get_children():
		child.queue_free()
	var heading := Label.new()
	heading.text = str(track.title)
	heading.add_theme_font_size_override("font_size", 17)
	heading.add_theme_color_override("font_color", Color("#ffffff"))
	cards_layer.add_child(heading)
	var intro := Label.new()
	intro.text = str(track.intro)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_font_size_override("font_size", 13)
	intro.add_theme_color_override("font_color", Color("#c5d9ed"))
	cards_layer.add_child(intro)
	var first := Button.new()
	first.text = "Начать разбор"
	first.custom_minimum_size = Vector2(0, 48)
	first.add_theme_stylebox_override("normal", _button_style(track.color, 0.3))
	first.pressed.connect(func(): _speak("Хорошо. Сначала уточним вашу задачу. Опишите устройство или технологию, с которой нужна помощь."))
	cards_layer.add_child(first)
	var back := Button.new()
	back.text = "← Все направления"
	back.custom_minimum_size = Vector2(0, 42)
	back.add_theme_stylebox_override("normal", _button_style(Color("#42617c"), 0.2))
	back.pressed.connect(_return_home)
	cards_layer.add_child(back)

func _return_home() -> void:
	current_screen = "welcome"
	selected_track = -1
	speech_label.text = "Я рядом. Выберите тему, и мы начнём."
	_build_track_cards()

func _toggle_sound() -> void:
	sound_enabled = not sound_enabled
	_save_progress()
	if not sound_enabled:
		DisplayServer.tts_stop()
	else:
		_speak("Голосовое сопровождение включено.")

func _exit_tree() -> void:
	DisplayServer.tts_stop()
