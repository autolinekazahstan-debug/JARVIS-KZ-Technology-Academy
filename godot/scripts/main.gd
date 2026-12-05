extends Control

const TRACKS := [
	{"title": "Автомобильные технологии", "description": "Android-магнитолы, настройки и полезные приложения."},
	{"title": "Умный дом", "description": "Smart TV, проекторы, домашние серверы и Windows."},
	{"title": "Искусственный интеллект", "description": "ChatGPT, голосовые помощники и ИИ-агенты."},
	{"title": "Создание приложений", "description": "Первые APK, сайты и цифровые проекты."},
	{"title": "Медиа и творчество", "description": "Видео, фотографии, дизайн и социальные сети."}
]

const LESSON_STEPS := [
	{"title": "Шаг 1. Объясни задачу", "body": "Хороший запрос начинается с понятной цели. Напиши, что именно ты хочешь получить от ИИ."},
	{"title": "Шаг 2. Добавь контекст", "body": "Расскажи, для кого нужен результат, на каком устройстве ты работаешь и какие есть ограничения."},
	{"title": "Шаг 3. Укажи формат", "body": "Попроси ответить списком, пошаговой инструкцией или коротким объяснением."},
	{"title": "Шаг 4. Уточняй", "body": "Если ответ непонятен, попроси объяснить проще или привести пример. Проверяй важные факты."}
]

var current_track := 2
var lesson_step := 0
var sound_enabled := true
var lesson_completed := false
var current_screen := "welcome"
var progress := ConfigFile.new()
var content: VBoxContainer

func _ready() -> void:
	_load_progress()
	_show_welcome()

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
	for child in get_children():
		child.queue_free()
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 36)
	margin.add_theme_constant_override("margin_bottom", 36)
	scroll.add_child(margin)
	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 18)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(content)

func _title(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 34)
	content.add_child(label)

func _body(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 22)
	content.add_child(label)

func _button(text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 68)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 22)
	button.pressed.connect(action)
	content.add_child(button)

func _jarvis_placeholder() -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 360)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(panel)

	if not ResourceLoader.exists("res://assets/jarvis_blockout.glb"):
		var fallback := Label.new()
		fallback.text = "JARVIS KZ\\n3D-персонаж подключается при сборке проекта."
		fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fallback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fallback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fallback.add_theme_font_size_override("font_size", 20)
		panel.add_child(fallback)
		return

	var viewport_container := SubViewportContainer.new()
	viewport_container.custom_minimum_size = Vector2(0, 360)
	viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_container.stretch = true
	panel.add_child(viewport_container)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(720, 540)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(viewport)

	var stage := Node3D.new()
	stage.name = "JarvisStage"
	viewport.add_child(stage)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 1.05, 3.8)
	camera.look_at(Vector3(0.0, 1.05, 0.0), Vector3.UP)
	camera.current = true
	stage.add_child(camera)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-32.0, -25.0, 0.0)
	key_light.light_energy = 1.35
	stage.add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-2.0, 1.8, 2.0)
	fill_light.light_energy = 0.65
	fill_light.omni_range = 7.0
	stage.add_child(fill_light)

	var environment := WorldEnvironment.new()
	var world_environment := Environment.new()
	world_environment.background_mode = Environment.BG_COLOR
	world_environment.background_color = Color(0.025, 0.045, 0.09, 1.0)
	world_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world_environment.ambient_light_color = Color(0.55, 0.65, 0.82, 1.0)
	world_environment.ambient_light_energy = 0.7
	environment.environment = world_environment
	stage.add_child(environment)

	var jarvis_scene := load("res://assets/jarvis_blockout.glb") as PackedScene
	if jarvis_scene == null:
		push_error("Не удалось загрузить GLB-модель Джарвиса.")
		return
	var jarvis := jarvis_scene.instantiate()
	jarvis.name = "Jarvis3D"
	stage.add_child(jarvis)
func _show_welcome() -> void:
	current_screen = "welcome"
	_clear_screen()
	_jarvis_placeholder()
	_title("JARVIS KZ Technology Academy")
	_body("Привет! Я Джарвис, твой помощник. Здесь мы будем разбираться в современных технологиях простыми шагами. Начнём с того, что интересно именно тебе.")
	_button("Начать", _show_home)
	_button("Пропустить приветствие", _show_home)
	_button("Звук: " + ("включён" if sound_enabled else "выключен"), _toggle_sound)

func _show_home() -> void:
	_clear_screen()
	_title("Добро пожаловать в JARVIS KZ")
	_body("Осваивай технологии шаг за шагом. Чему хочешь научиться?")
	_jarvis_placeholder()
	for i in range(TRACKS.size()):
		var index := i
		_button(str(TRACKS[i].title), func(): _open_track(index))
	_button("Я новичок — помоги выбрать", func(): _open_track(2))
	_button("Мой прогресс", _show_progress)
	_button("Настройки", _show_settings)

func _open_track(index: int) -> void:
	current_track = index
	_show_track()

func _show_track() -> void:
	_clear_screen()
	_title(str(TRACKS[current_track].title))
	_body(str(TRACKS[current_track].description))
	if current_track == 2:
		_body("Доступный урок: Как правильно задавать вопросы ИИ на телефоне.")
		_button("Начать первый урок", _start_lesson)
	else:
		_body("Материалы готовятся. Этот раздел появится в следующем обновлении.")
	_button("Назад на главную", _show_home)

func _start_lesson() -> void:
	lesson_step = 0
	_show_lesson()

func _show_lesson() -> void:
	_clear_screen()
	_title("Урок: Как правильно задавать вопросы ИИ")
	_body("Шаг %d из %d" % [lesson_step + 1, LESSON_STEPS.size()])
	_title(str(LESSON_STEPS[lesson_step].title))
	_body(str(LESSON_STEPS[lesson_step].body))
	if lesson_step > 0:
		_button("Назад", _previous_lesson_step)
	if lesson_step < LESSON_STEPS.size() - 1:
		_button("Далее", _next_lesson_step)
	else:
		_body("Практика: попроси ИИ составить простой план обучения новой технологии на 7 дней. Укажи свою цель и попроси объяснять каждый шаг простыми словами.")
		_button("Завершить урок", _complete_lesson)
	_button("На главную", _show_home)

func _next_lesson_step() -> void:
	lesson_step += 1
	_show_lesson()

func _previous_lesson_step() -> void:
	lesson_step = max(0, lesson_step - 1)
	_show_lesson()

func _complete_lesson() -> void:
	lesson_completed = true
	var save_error := _save_progress()
	_clear_screen()
	_title("Урок завершён!")
	if save_error == OK:
		_body("Отличная работа. Прогресс сохранён на этом устройстве.")
	else:
		_body("Урок пройден, но сохранить прогресс не удалось. Попробуй ещё раз позже.")
	_button("Вернуться на главную", _show_home)

func _show_progress() -> void:
	_clear_screen()
	_title("Мой прогресс")
	_body("Первый урок: " + ("Завершён" if lesson_completed else "Пока не завершён"))
	_body("Прогресс хранится локально на этом устройстве.")
	_button("Назад", _show_home)

func _show_settings() -> void:
	current_screen = "settings"
	_clear_screen()
	_title("Настройки")
	_body("Звук: " + ("включён" if sound_enabled else "выключен"))
	_button("Переключить звук", _toggle_sound)
	_button("Назад", _show_home)

func _toggle_sound() -> void:
	sound_enabled = not sound_enabled
	_save_progress()
	if current_screen == "welcome":
		_show_welcome()
	elif current_screen == "settings":
		_show_settings()
