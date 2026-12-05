extends Control

signal tts_utterance_finished(utterance_id: int)

const TRACKS := [
	{"title":"Автомобильные технологии","intro":"Помогу с автомобильными магнитолами, подключением телефона и настройками."},
	{"title":"Умный дом","intro":"Разберём подключение и настройку устройств умного дома."},
	{"title":"Смартфоны и прошивки","intro":"Помогу разобраться со смартфонами, Android и прошивками."},
	{"title":"Телевизоры и Smart TV","intro":"Покажу, как подключить телевизор к интернету и настроить Smart TV."},
	{"title":"Искусственный интеллект","intro":"Научимся пользоваться искусственным интеллектом простыми шагами."},
	{"title":"Приложения и цифровые технологии","intro":"Разберём приложения, APK и полезные цифровые инструменты."},
	{"title":"Медиа и творчество","intro":"Познакомимся с созданием видео, звука и изображений."}
]

const INTRO_LINES := [
	"Привет! Я Ион.",
	"Рад нашему знакомству.",
	"Я твой персональный проводник в мире современных технологий.",
	"Я могу помочь тебе разобраться с телефоном, автомобильной магнитолой, телевизором, умным домом и искусственным интеллектом.",
	"Неважно, знакомы ли тебе эти технологии или ты только начинаешь с ними разбираться.",
	"Я не буду торопить тебя и перегружать сложными словами.",
	"Мы будем двигаться шаг за шагом.",
	"Я покажу, куда нажать, объясню, что должно произойти, и помогу, если что-то не получится.",
	"А ещё я буду учиться понимать, какие задачи тебе интересны, чтобы со временем помогать всё лучше.",
	"Ну что, с чего начнём наше знакомство?"
]
const CLOSING_LINE := "Можем вместе подключить магнитолу к Wi-Fi, настроить телевизор или разобраться, как пользоваться искусственным интеллектом. Выбери тему, и я буду рядом на каждом шаге."
const LESSONS := [
	{"title":"Подключить магнитолу к Wi-Fi","steps":["Откройте на магнитоле раздел «Настройки».","Найдите пункт «Wi-Fi» и включите его.","Выберите домашнюю сеть и введите пароль."]},
	{"title":"Подключить телевизор к интернету","steps":["Откройте настройки телевизора.","Перейдите в раздел «Сеть» или «Подключение».","Выберите Wi-Fi, найдите свою сеть и подключитесь."]},
	{"title":"Начать пользоваться ИИ","steps":["Откройте приложение или сайт помощника с искусственным интеллектом.","Напишите простыми словами, что хотите узнать или сделать.","Прочитайте ответ и уточните вопрос, если нужно."]}
]

var progress := ConfigFile.new()
var sound_enabled := true
var intro_seen := false
var speech_voice := ""
var character: Node3D
var camera: Camera3D
var key_light: DirectionalLight3D
var rim_light: OmniLight3D
var caption: Label
var opening_darkness: ColorRect
var controls: HBoxContainer
var lesson_controls: HBoxContainer
var holograms: Array[Node3D] = []
var current_screen := "intro"
var selected_track := -1
var current_lesson := -1
var lesson_step := 0
var sequence_running := false
var _tts_next_utterance_id := 0
var _tts_last_completed_id := 0
var _tts_cancel_generation := 0

func _ready() -> void:
	_load_progress()
	_build_world()
	_build_overlay()
	_select_russian_voice()
	DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED, Callable(self, "_on_tts_utterance_finished"))
	DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_CANCELED, Callable(self, "_on_tts_utterance_finished"))
	if intro_seen:
		call_deferred("_returning_visit")
	else:
		call_deferred("_first_launch_sequence")

func _load_progress() -> void:
	var result := progress.load("user://progress.cfg")
	if result == OK:
		intro_seen = progress.get_value("academy", "intro_seen", false)
		sound_enabled = progress.get_value("settings", "sound_enabled", true)
	elif result != ERR_FILE_NOT_FOUND:
		push_warning("Не удалось прочитать прогресс: %s" % error_string(result))

func _save_progress() -> void:
	progress.set_value("academy", "intro_seen", intro_seen)
	progress.set_value("settings", "sound_enabled", sound_enabled)
	var result := progress.save("user://progress.cfg")
	if result != OK:
		push_error("Не удалось сохранить прогресс: %s" % error_string(result))

func _build_world() -> void:
	var host := SubViewportContainer.new()
	host.name = "ImmersiveWorld"
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.stretch = true
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(host)

	var viewport := SubViewport.new()
	viewport.name = "EONWorldViewport"
	viewport.size = Vector2i(900, 1600)
	viewport.transparent_bg = false
	viewport.handle_input_locally = true
	viewport.physics_object_picking = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	host.add_child(viewport)

	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#02050d")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#9fcfff")
	environment.ambient_light_energy = 0.16
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment_node.environment = environment
	viewport.add_child(environment_node)

	camera = Camera3D.new()
	camera.name = "EONIntroCamera"
	camera.position = Vector3(0, 0.12, -8.2)
	camera.fov = 38.0
	camera.current = true
	viewport.add_child(camera)
	camera.look_at(Vector3(0, 0.05, 0), Vector3.UP)

	key_light = DirectionalLight3D.new()
	key_light.name = "DawnLight"
	key_light.rotation_degrees = Vector3(-22, -16, 0)
	key_light.light_color = Color("#d9efff")
	key_light.light_energy = 0.0
	key_light.shadow_enabled = true
	viewport.add_child(key_light)

	rim_light = OmniLight3D.new()
	rim_light.name = "EONBlueRim"
	rim_light.position = Vector3(2.2, 1.5, -2.0)
	rim_light.light_color = Color("#35cfff")
	rim_light.light_energy = 0.0
	rim_light.omni_range = 9.0
	viewport.add_child(rim_light)

	var warm_light := OmniLight3D.new()
	warm_light.position = Vector3(-2.2, 0.8, -1.8)
	warm_light.light_color = Color("#d9b77a")
	warm_light.light_energy = 0.22
	warm_light.omni_range = 7.0
	viewport.add_child(warm_light)

	_add_depth_particles(viewport)
	_add_distant_architecture(viewport)

	var model_scene: PackedScene = load("res://scenes/jarvis_character.tscn")
	if model_scene == null:
		push_error("Не удалось загрузить сцену JARVIS EON")
		return
	character = model_scene.instantiate()
	character.name = "JARVIS_EON_LeadCharacter"
	character.position = Vector3(0, 0, 3.6)
	character.scale = Vector3.ONE * 1.35
	viewport.add_child(character)

func _add_depth_particles(viewport: SubViewport) -> void:
	var particles := GPUParticles3D.new()
	particles.name = "DeepSpaceParticles"
	particles.amount = 64
	particles.lifetime = 9.0
	particles.position = Vector3(0, 0, 1.8)
	var mesh := SphereMesh.new()
	mesh.radius = 0.012
	mesh.height = 0.024
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("#70d9ff")
	mesh.material = material
	particles.draw_pass_1 = mesh
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0, 1, 0)
	process.spread = 180.0
	process.initial_velocity_min = 0.025
	process.initial_velocity_max = 0.12
	process.gravity = Vector3(0, 0.012, 0)
	process.scale_min = 0.35
	process.scale_max = 1.0
	particles.process_material = process
	viewport.add_child(particles)
	particles.emitting = true

func _add_distant_architecture(viewport: SubViewport) -> void:
	for side in [-1.0, 1.0]:
		var pillar := MeshInstance3D.new()
		pillar.name = "DistantLightPillar"
		var box := BoxMesh.new()
		box.size = Vector3(0.035, 5.0, 0.035)
		pillar.mesh = box
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(0.18, 0.68, 0.95, 0.22)
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pillar.material_override = material
		pillar.position = Vector3(side * 4.0, 0.0, 2.0)
		viewport.add_child(pillar)

func _build_overlay() -> void:
	opening_darkness = ColorRect.new()
	opening_darkness.name = "OpeningDarkness"
	opening_darkness.color = Color.BLACK
	opening_darkness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	opening_darkness.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(opening_darkness)

	var layer := CanvasLayer.new()
	layer.name = "CinematicCaptions"
	add_child(layer)

	caption = Label.new()
	caption.name = "EONCaption"
	caption.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	caption.anchor_left = 0.08
	caption.anchor_right = 0.92
	caption.anchor_top = 0.78
	caption.anchor_bottom = 0.94
	caption.offset_left = 0
	caption.offset_right = 0
	caption.offset_top = 0
	caption.offset_bottom = 0
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_font_size_override("font_size", 22)
	caption.add_theme_color_override("font_color", Color("#eef8ff"))
	caption.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	caption.add_theme_constant_override("shadow_offset_x", 1)
	caption.add_theme_constant_override("shadow_offset_y", 2)
	caption.modulate.a = 0.0
	caption.visible = false
	layer.add_child(caption)

	controls = HBoxContainer.new()
	controls.name = "AccessibilityControls"
	controls.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	controls.anchor_left = 1.0
	controls.anchor_right = 1.0
	controls.anchor_top = 0.0
	controls.anchor_bottom = 0.0
	controls.offset_left = -220
	controls.offset_right = -18
	controls.offset_top = 18
	controls.offset_bottom = 68
	controls.alignment = BoxContainer.ALIGNMENT_END
	controls.visible = false
	layer.add_child(controls)

	var skip := Button.new()
	skip.text = "Пропустить"
	skip.custom_minimum_size = Vector2(122, 46)
	skip.pressed.connect(_skip_intro)
	controls.add_child(skip)

	var sound := Button.new()
	sound.text = "Звук: вкл."
	sound.custom_minimum_size = Vector2(92, 46)
	sound.pressed.connect(_toggle_sound)
	controls.add_child(sound)

	lesson_controls = HBoxContainer.new()
	lesson_controls.name = "LessonStepControls"
	lesson_controls.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	lesson_controls.anchor_left = 0.08
	lesson_controls.anchor_right = 0.92
	lesson_controls.anchor_top = 0.91
	lesson_controls.anchor_bottom = 0.99
	lesson_controls.alignment = BoxContainer.ALIGNMENT_CENTER
	lesson_controls.add_theme_constant_override("separation", 12)
	lesson_controls.visible = false
	layer.add_child(lesson_controls)

	var back_step := Button.new()
	back_step.text = "Назад"
	back_step.custom_minimum_size = Vector2(110, 48)
	back_step.pressed.connect(_previous_lesson_step)
	lesson_controls.add_child(back_step)

	var next_step := Button.new()
	next_step.name = "NextLessonStep"
	next_step.text = "Следующий шаг"
	next_step.custom_minimum_size = Vector2(190, 48)
	next_step.pressed.connect(_next_lesson_step)
	lesson_controls.add_child(next_step)

	var close_lesson := Button.new()
	close_lesson.text = "К темам"
	close_lesson.custom_minimum_size = Vector2(110, 48)
	close_lesson.pressed.connect(_close_lesson)
	lesson_controls.add_child(close_lesson)

func _select_russian_voice() -> void:
	if not ProjectSettings.get_setting("audio/general/text_to_speech", false):
		return
	var voices := DisplayServer.tts_get_voices_for_language("ru")
	if not voices.is_empty():
		speech_voice = voices[0]
	else:
		for voice_info in DisplayServer.tts_get_voices():
			if str(voice_info.get("language", "")).to_lower().begins_with("ru"):
				speech_voice = str(voice_info.get("id", ""))
				break

func _first_launch_sequence() -> void:
	if sequence_running:
		return
	sequence_running = true
	current_screen = "intro"
	controls.visible = false
	caption.text = ""
	caption.modulate.a = 0.0

	# The scene starts in absolute darkness; the world is revealed by actual lights.
	var light_tween := create_tween().set_parallel(true)
	light_tween.tween_property(key_light, "light_energy", 1.35, 3.2)
	light_tween.tween_property(rim_light, "light_energy", 1.55, 3.2)
	await light_tween.finished
	var reveal := create_tween()
	reveal.tween_property(opening_darkness, "color:a", 0.0, 2.4)
	await reveal.finished

	# EON travels forward through world space, not by scaling a flat image.
	var approach := create_tween().set_parallel(true)
	approach.tween_property(character, "position", Vector3(0, 0, 0.0), 4.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	approach.tween_property(camera, "position", Vector3(0, 0.12, -7.4), 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await approach.finished
	if character.has_method("greet"):
		character.call("greet")
	await get_tree().create_timer(0.55).timeout

	controls.visible = true
	for spoken_line in INTRO_LINES:
		if not sequence_running:
			return
		await _say(str(spoken_line), _estimate_speech_duration(str(spoken_line)))
		if sequence_running:
			await get_tree().create_timer(0.38).timeout

	for index in range(TRACKS.size()):
		if not sequence_running:
			return
		var panel := _create_hologram(index)
		var reveal_tween: Tween = _reveal_hologram(panel)
		await _say(str(TRACKS[index].intro), 5.0)
		await reveal_tween.finished

	await _say(CLOSING_LINE, _estimate_speech_duration(CLOSING_LINE))
	intro_seen = true
	_save_progress()
	current_screen = "universe"
	sequence_running = false
	controls.get_child(0).text = "К темам"

func _estimate_speech_duration(message: String) -> float:
	# Used only as a safety watchdog; normal progression waits for Android's TTS callback.
	return maxf(3.0, float(message.length()) / 13.0)

func _on_tts_utterance_finished(utterance_id: int) -> void:
	_tts_last_completed_id = maxi(_tts_last_completed_id, utterance_id)
	tts_utterance_finished.emit(utterance_id)

func _say(message: String, fallback_duration: float) -> void:
	# Dialogue is audio-only. Never display the spoken line as a lower-third caption.
	if not sound_enabled or speech_voice.is_empty():
		await get_tree().create_timer(fallback_duration).timeout
		return

	_tts_next_utterance_id += 1
	var utterance_id := _tts_next_utterance_id
	var cancel_generation := _tts_cancel_generation
	DisplayServer.tts_speak(message, speech_voice, 100, 0.96, 0.94, utterance_id, true)

	# Wait for the exact utterance to finish. The watchdog is only a recovery path
	# for a broken/missing platform callback, never the normal sentence timer.
	var watchdog_seconds := maxf(fallback_duration + 12.0, 18.0)
	var elapsed := 0.0
	while _tts_last_completed_id < utterance_id and cancel_generation == _tts_cancel_generation:
		if not is_inside_tree():
			return
		if elapsed >= watchdog_seconds:
			push_warning("Android TTS completion callback timed out for utterance %d." % utterance_id)
			if not DisplayServer.tts_is_speaking():
				_tts_last_completed_id = utterance_id
			else:
				DisplayServer.tts_stop()
				_tts_last_completed_id = utterance_id
			break
		await get_tree().create_timer(0.1).timeout
		elapsed += 0.1

	if cancel_generation == _tts_cancel_generation and sound_enabled:
		await get_tree().create_timer(0.38).timeout

func _create_hologram(index: int) -> Node3D:
	var viewport := get_node("ImmersiveWorld/EONWorldViewport") as SubViewport
	var angle := deg_to_rad(-132.0 + float(index) * 44.0)
	var panel := Node3D.new()
	panel.name = "Hologram_%02d" % index
	var target := Vector3(sin(angle) * 1.35, cos(angle) * 1.8, 1.25 + absf(sin(angle)) * 0.35)
	panel.position = target + Vector3(0, 0, 3.0)
	panel.scale = Vector3.ONE * 0.72
	viewport.add_child(panel)

	var frame := MeshInstance3D.new()
	frame.name = "HologramGlass"
	var quad := QuadMesh.new()
	quad.size = Vector2(1.95, 0.88)
	frame.mesh = quad
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_color = Color(0.035, 0.34, 0.52, 0.52)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.emission_enabled = true
	glass.emission = Color("#1b9dcc")
	glass.emission_energy_multiplier = 0.65
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	frame.material_override = glass
	panel.add_child(frame)

	var title := Label3D.new()
	title.name = "HologramTitle"
	title.text = str(TRACKS[index].title)
	title.font_size = 26
	title.pixel_size = 0.0035
	title.modulate = Color("#e5f8ff")
	title.outline_size = 5
	title.outline_modulate = Color("#126080")
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	title.position = Vector3(0, 0, -0.025)
	title.no_depth_test = true
	panel.add_child(title)

	var area := Area3D.new()
	area.name = "TouchTarget"
	area.input_ray_pickable = true
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 0.9, 0.12)
	collision.shape = shape
	area.add_child(collision)
	area.input_event.connect(_on_hologram_input_event.bind(index))
	panel.add_child(area)
	holograms.append(panel)
	return panel

func _reveal_hologram(panel: Node3D) -> Tween:
	var destination := panel.position - Vector3(0, 0, 3.0)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(panel, "position", destination, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return tween

func _on_hologram_input_event(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_index: int, index: int) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_open_track(index)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_open_track(index)

func _open_track(index: int) -> void:
	selected_track = index
	current_lesson = -1
	lesson_controls.visible = false
	current_screen = "track"
	sequence_running = false
	_tts_cancel_generation += 1
	if DisplayServer.tts_is_speaking():
		DisplayServer.tts_stop()
	for panel in holograms:
		if is_instance_valid(panel):
			panel.queue_free()
	holograms.clear()
	var title := str(TRACKS[index].title)
	if index == 0:
		_show_lesson(0)
	elif index == 3:
		_show_lesson(1)
	elif index == 4:
		_show_lesson(2)
	else:
		_show_topic_or_lesson(title)

func _show_topic_or_lesson(title: String) -> void:
	if current_lesson >= 0:
		return
	lesson_controls.visible = true
	lesson_controls.get_child(0).visible = false
	var next_button := lesson_controls.get_node("NextLessonStep") as Button
	next_button.text = "Скоро"
	next_button.disabled = true
	_say("Давайте разберём тему «%s». Я буду объяснять всё последовательно и простыми словами. Подробные практические шаги для этого направления будут добавлены отдельно." % title, 4.5)

func _show_lesson(index: int) -> void:
	current_lesson = index
	lesson_step = 0
	lesson_controls.visible = true
	lesson_controls.get_child(0).visible = true
	_present_lesson_step()

func _next_lesson_step() -> void:
	if current_lesson < 0:
		return
	var lesson: Dictionary = LESSONS[current_lesson]
	if lesson_step < lesson.steps.size():
		lesson_step += 1
	_present_lesson_step()

func _previous_lesson_step() -> void:
	if current_lesson < 0:
		return
	lesson_step = maxi(0, lesson_step - 1)
	_present_lesson_step()

func _close_lesson() -> void:
	current_lesson = -1
	lesson_controls.visible = false
	lesson_controls.get_child(0).visible = true
	current_screen = "universe"
	for index in range(TRACKS.size()):
		var panel := _create_hologram(index)
		panel.position -= Vector3(0, 0, 3.0)
	controls.get_child(0).text = "К темам"
	caption.text = ""
	caption.visible = false

func _present_lesson_step() -> void:
	if current_lesson < 0 or current_lesson >= LESSONS.size():
		return
	var lesson: Dictionary = LESSONS[current_lesson]
	var steps: Array = lesson.steps
	var next_button := lesson_controls.get_node("NextLessonStep") as Button
	var previous_button := lesson_controls.get_child(0) as Button
	previous_button.disabled = lesson_step == 0
	if lesson_step >= steps.size():
		next_button.text = "Урок завершён"
		next_button.disabled = true
		_say("Отлично. Мы прошли этот урок. Вы можете вернуться к темам или повторить шаги.", 3.0)
		return
	next_button.disabled = false
	next_button.text = "Следующий шаг"
	_say("%s. Шаг %d из %d. %s" % [lesson.title, lesson_step + 1, steps.size(), steps[lesson_step]], 5.0)

func _skip_intro() -> void:
	if not sequence_running:
		if current_screen == "track":
			_close_lesson()
		return
	sequence_running = false
	_tts_cancel_generation += 1
	if sound_enabled:
		DisplayServer.tts_stop()
	for panel in holograms:
		if is_instance_valid(panel):
			panel.queue_free()
	holograms.clear()
	for index in range(TRACKS.size()):
		var panel := _create_hologram(index)
		panel.position -= Vector3(0, 0, 3.0)
	current_screen = "universe"
	controls.get_child(0).text = "К темам"
	intro_seen = true
	_save_progress()
	caption.text = ""
	caption.visible = false

func _returning_visit() -> void:
	# Returning users get a short welcome, not the full cinematic again.
	key_light.light_energy = 1.35
	rim_light.light_energy = 1.55
	opening_darkness.color.a = 0.0
	character.position = Vector3.ZERO
	controls.visible = true
	controls.get_child(0).text = "К темам"
	lesson_controls.visible = false
	current_screen = "universe"
	for index in range(TRACKS.size()):
		var panel := _create_hologram(index)
		panel.position -= Vector3(0, 0, 3.0)
	await _say("С возвращением! Я Ион. Продолжим изучать технологии вместе.", 3.4)
	caption.text = ""
	caption.visible = false

func _toggle_sound() -> void:
	sound_enabled = not sound_enabled
	if not sound_enabled:
		_tts_cancel_generation += 1
		DisplayServer.tts_stop()
	controls.get_child(1).text = "Звук: вкл." if sound_enabled else "Звук: выкл."
	_save_progress()

func _exit_tree() -> void:
	DisplayServer.tts_stop()
