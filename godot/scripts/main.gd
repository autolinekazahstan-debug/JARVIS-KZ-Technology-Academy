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
	"Привет! Я NEON.",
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
	{"title":"Подключить магнитолу к Wi-Fi","steps":["На экране магнитолы откройте «Настройки».","Перейдите в раздел «Сеть» или «Wi-Fi».","Включите Wi-Fi. Подождите, пока появится список сетей.","Выберите название своей домашней сети.","Введите пароль и нажмите «Подключить».","Убедитесь, что рядом с сетью появился статус подключения."]},
	{"title":"Подключить телевизор к интернету","steps":["Откройте настройки телевизора.","Перейдите в раздел «Сеть» или «Подключение».","Выберите Wi-Fi, найдите свою сеть и подключитесь."]},
	{"title":"Начать пользоваться ИИ","steps":["Откройте приложение или сайт помощника с искусственным интеллектом.","Напишите простыми словами, что хотите узнать или сделать.","Прочитайте ответ и уточните вопрос, если нужно."]},
	{"title":"Подключить телефон к магнитоле по Bluetooth","steps":["На магнитоле откройте раздел Bluetooth и включите обнаружение устройств.","На телефоне откройте «Настройки» и выберите Bluetooth.","Включите Bluetooth на телефоне и дождитесь появления названия магнитолы.","Нажмите на название магнитолы в списке доступных устройств.","Если на обоих экранах появится код, подтвердите совпадение.","После сопряжения выберите Bluetooth как источник звука."]},
	{"title":"Настроить навигацию на магнитоле","steps":["Подключите магнитолу к интернету через Wi-Fi или мобильную точку доступа.","Откройте приложение навигации.","Разрешите доступ к геопозиции, если приложение его запрашивает.","Введите адрес или название места назначения.","Проверьте маршрут и нажмите «Начать». Не настраивайте маршрут во время движения."]},
	{"title":"Разобраться с настройками магнитолы","steps":["Откройте главный экран магнитолы и найдите значок «Настройки».","В разделе «Экран» настройте яркость и режим отображения.","В разделе «Звук» проверьте громкость и баланс каналов.","В разделе «Подключения» проверьте Wi-Fi и Bluetooth.","Меняйте по одному параметру и проверяйте результат. Не меняйте неизвестные системные настройки."]},
	{"title":"Включить музыку и выбрать источник","steps":["Откройте приложение музыки на магнитоле.","Выберите доступный источник: Bluetooth, USB или локальные файлы.","Если используете Bluetooth, сначала подключите телефон.","Выберите композицию и нажмите воспроизведение.","Настройте комфортную громкость до начала движения."]},
	{"title":"Проверить и диагностировать магнитолу","steps":["Поставьте автомобиль на стоянку и включите магнитолу.","Проверьте питание: экран должен включаться без самопроизвольных перезапусков.","Откройте настройки и проверьте версии системы и MCU. Не устанавливайте неизвестные прошивки.","Проверьте Wi-Fi и Bluetooth по отдельности, затем убедитесь, что телефон подключается.","Проверьте звук на небольшой громкости и баланс левого и правого каналов.","Если проблема сохраняется, запишите модель устройства, версию системы и точный симптом перед обращением в сервис."]},
	{"title":"Подключить умный дом к Wi-Fi","steps":["Проверьте, что домашний роутер раздаёт Wi-Fi и интернет работает на телефоне.","Для первого подключения используйте сеть 2,4 ГГц: многие лампы, розетки и датчики не поддерживают 5 ГГц.","Включите режим сопряжения устройства по инструкции производителя. Обычно индикатор начинает мигать.","Откройте приложение производителя или «Дом с Алисой» и выберите добавление устройства.","Выберите тип устройства, сеть 2,4 ГГц и введите пароль Wi-Fi.","Дождитесь подключения, задайте устройству имя и проверьте управление из приложения.","Если устройство не находится, сбросьте только его сетевые настройки по инструкции и повторите сопряжение."]},
	{"title":"Подключить Алису и добавить устройство","steps":["Установите официальное приложение «Дом с Алисой» и войдите в нужный аккаунт Яндекса.","Подключите телефон к домашнему Wi-Fi и держите колонку или хаб рядом с роутером.","Нажмите «Добавить устройство» и выберите колонку, хаб или категорию устройства.","Следуйте подсказкам приложения, выберите дом и комнату и дождитесь подключения.","Для совместимой техники другого бренда выберите производителя в каталоге. Иногда сначала нужно добавить устройство в родное приложение.","Проверьте голосовое управление простой командой. Если Алиса не видит устройство, проверьте аккаунт и выбранный дом."]},
	{"title":"Создать и настроить умный хаб","steps":["Определите протокол устройств: Zigbee-датчикам и лампам обычно нужен совместимый Zigbee-хаб, а Wi-Fi-устройства могут работать напрямую.","До настройки проверьте совместимость хаба с экосистемой и конкретными устройствами.","Подключите хаб к питанию. Если доступен Ethernet, соедините его кабелем с роутером; иначе настройте Wi-Fi по инструкции.","Добавьте хаб в приложение и завершите привязку к дому. Установите обновление прошивки, если оно предложено.","Переведите первое Zigbee-устройство в режим сопряжения и добавьте его через меню хаба.","Разместите хаб ближе к центру дома, подальше от металлических шкафов. Проверьте связь в разных комнатах."]},
	{"title":"Подключить умный пульт для телевизора и техники","steps":["Определите тип пульта: ИК подходит для техники с инфракрасным приёмником; RF и Bluetooth требуют отдельной совместимости.","Подключите универсальный ИК-пульт к питанию и добавьте его в приложение как новое устройство. Wi-Fi-модели обычно требуют сеть 2,4 ГГц.","Разместите пульт так, чтобы ИК-излучатель был направлен на телевизор или кондиционер без препятствий.","Выберите бренд и модель техники или запустите автоматический подбор кодов.","Проверьте питание, громкость и основные команды. Если модель не найдена, используйте обучение кнопок, если оно поддерживается.","Переименуйте пульт и проверьте команды из приложения и через Алису. ИК-пульт обычно должен находиться в прямой видимости техники."]},
	{"title":"Добавить Zigbee-лампу или датчик к хабу","steps":["Убедитесь, что хаб поддерживает Zigbee и конкретный тип устройства. Обычный Wi-Fi-роутер сам по себе не всегда является Zigbee-хабом.","Откройте приложение хаба и выберите добавление нового Zigbee-устройства.","Включите режим сопряжения на лампе или датчике по инструкции производителя.","Держите устройство рядом с хабом, пока оно не появится в списке. Не отключайте питание во время добавления.","Назначьте комнату и понятное имя, например «Датчик движения — коридор».","Проверьте состояние и уровень сигнала. Перенесите устройство на постоянное место и проверьте связь повторно."]},
	{"title":"Создать сценарий умного дома","steps":["Откройте в приложении раздел «Сценарии», «Автоматизация» или «Умный дом».","Создайте сценарий и задайте имя, например «Доброе утро» или «Ушёл из дома».","Выберите условие запуска: голосовая команда, расписание, датчик движения или открытие двери.","Добавьте действия: включить свет, изменить яркость или управлять совместимой розеткой.","Настройте порядок действий и дополнительные условия, если они доступны.","Сохраните сценарий и проверьте его вручную, затем протестируйте автоматический запуск. Не превышайте допустимую мощность умной розетки."]},
	{"title":"Если умное устройство не подключается","steps":["Проверьте питание, расстояние до роутера или хаба и интернет на телефоне.","Убедитесь, что устройство поддерживает Wi-Fi 2,4 ГГц, если оно подключается по Wi-Fi. Проверьте пароль с учётом регистра.","Проверьте, что телефон, хаб и устройство добавляются в нужный дом и аккаунт. Временно отключите VPN, если приложение не обнаруживает устройство.","Перезапустите только устройство и приложение, затем повторите режим сопряжения.","Проверьте обновления приложения и прошивки хаба. Не устанавливайте файлы из неизвестных источников.","Если проблема осталась, запишите модель устройства, роутера и текст ошибки. Не сбрасывайте всю сеть наугад."]},
	{"title":"Подключить Яндекс Станцию Мини 3","steps":["Поставьте колонку рядом с роутером и подключите штатный адаптер питания.","Дождитесь приветствия Алисы.","Откройте приложение «Дом с Алисой» под нужным аккаунтом Яндекса.","Нажмите баннер «Найдена Станция Мини 3» и выберите «Подключить».","Выберите домашнюю сеть Wi-Fi и введите пароль.","Дождитесь окончания настройки и обновления, если оно предложено.","Назначьте колонке комнату и проверьте простую голосовую команду.","Если баннер не появился, удерживайте кнопку отключения микрофонов около пяти секунд до мигания подсветки, затем выберите колонку в приложении и нажмите «Настроить заново»."]},
	{"title":"Подключить ИК-пульт Яндекса YNDX-0006","steps":["Поставьте пульт так, чтобы он был направлен на телевизор или кондиционер без препятствий.","Подключите пульт к питанию подходящим адаптером и кабелем согласно инструкции к комплекту.","Подключите телефон к Wi-Fi и включите Bluetooth.","Откройте «Дом с Алисой» → «+» → «Устройство умного дома» → «Яндекс» → «ИК-пульт».","Выберите модель YNDX-0006 и нажмите «Начать подключение».","Если пульт не найден, удерживайте кнопку сброса на обратной стороне до мигания индикатора и повторите поиск.","Выберите тип техники и бренд, затем проверьте питание и громкость.","Если профиля нет, используйте обучение команд, если оно поддерживается вашей техникой.","Назовите пульт и назначьте комнату. Проверьте управление из приложения и голосом."]},
	{"title":"Подключить умную лампочку Яндекса","steps":["Проверьте цоколь лампы и выключите питание светильника.","Вкрутите лампочку и включите питание.","Для Wi-Fi-модели дождитесь быстрого мигания индикатора.","Подключите телефон к Wi-Fi 2,4 ГГц и включите Bluetooth.","В «Доме с Алисой» нажмите баннер «Найдена лампочка».","Если баннера нет, нажмите «+» → «Устройство умного дома» → «Яндекс» → «Лампочка» и выберите тип подключения.","Следуйте подсказкам и дождитесь добавления.","Назначьте комнату и имя, затем проверьте включение, яркость и цвет, если они поддерживаются."]},
	{"title":"Подключить умную светодиодную ленту Яндекса","steps":["Подготовьте место установки: поверхность должна быть чистой и сухой.","Используйте комплектные контроллер и адаптер питания. Не заменяйте блок питания случайным.","Подготовьте QR-код Matter с контроллера или бумажной инструкции.","Для первого подключения расположите ленту рядом с совместимой Станцией или Хабом.","Подключите адаптер к контроллеру и розетке. Индикатор должен мигать белым.","Откройте «Дом с Алисой» и нажмите баннер «Найдена лента».","Если баннера нет, выберите «+» → «Устройство умного дома» → «Яндекс» → «Лента».","Выберите совместимый хаб и сеть Wi-Fi 2,4 ГГц.","Отсканируйте QR-код Matter или введите 11-значный код вручную.","Дождитесь подключения, назначьте комнату и имя, проверьте яркость и цвета.","После проверки закрепите ленту, не перегибайте её и не закрывайте вентиляцию адаптера."]},
	{"title":"Подключить Android Auto или Apple CarPlay","steps":["На стоящем автомобиле проверьте, поддерживает ли именно ваша магнитола Android Auto или Apple CarPlay.","Проверьте совместимость телефона с выбранной системой.","Для проводного режима используйте USB-кабель с передачей данных, а не только зарядный.","Для беспроводного режима включите Bluetooth и Wi-Fi на телефоне.","Следуйте подсказкам на экранах телефона и магнитолы и подтвердите необходимые разрешения.","Проверьте навигацию, звонки и музыку до начала поездки."]},
	{"title":"Подключить камеру заднего вида","steps":["Поставьте автомобиль на стоянку, включите стояночный тормоз и выключите зажигание перед осмотром проводки.","Уточните формат камеры и вход магнитолы: CVBS или AHD, в зависимости от модели.","Проверьте подключение видеокабеля к входу Rear Camera или CAM-IN.","Сигнал заднего хода подключается строго по схеме вашей магнитолы и автомобиля.","Выберите правильный формат камеры в настройках магнитолы.","Проверьте изображение безопасным тестом на стоянке.","Если требуется работа с проводкой, поручите подключение автоэлектрику. Не соединяйте провода наугад."]},
	{"title":"Подключить и проверить датчики давления TPMS","steps":["Проверьте, поддерживает ли магнитола ваш комплект TPMS и его протокол.","Установите датчики и приёмник строго по инструкции комплекта.","Откройте приложение TPMS и запустите обучение или привязку датчиков.","Убедитесь, что каждое колесо отображается на правильной позиции.","Сравните показания с отдельным исправным манометром.","При предупреждении остановитесь в безопасном месте и проверьте давление вручную. Не полагайтесь только на экран магнитолы."]},
	{"title":"Знакомство с четырёхканальным усилителем","steps":["Убедитесь, что автомобиль стоит на парковке, а усилитель обесточен. Это учебный обзор, а не команда выполнять монтаж под напряжением.","Четыре канала обычно позволяют отдельно усиливать четыре динамика, например фронтальную и тыловую пары. Реальная схема зависит от модели усилителя и акустики.","Найдите на корпусе обозначения каналов CH1, CH2, CH3 и CH4. Не ориентируйтесь только на цвет разъёмов.","Сверьте допустимую нагрузку и режимы работы с руководством именно вашего усилителя и динамиков.","В следующем шаге разберём входы сигнала, выходы каналов, регуляторы и защиту питания."]},
	{"title":"Входы сигнала усилителя","steps":["Найдите входную сторону усилителя и обозначения INPUT, RCA или HIGH LEVEL.","RCA-входы принимают линейный сигнал от совместимых выходов магнитолы. Вход высокого уровня применяется только если он предусмотрен конкретной моделью усилителя.","Проверьте, какие выходы есть у вашей Android-магнитолы: RCA, оптический, коаксиальный или только выходы на динамики. Не считайте их взаимозаменяемыми.","Сверьте схему каналов и чувствительность входа с инструкцией производителя. Подключение выполняют при отключённом питании.","Если тип сигнала или распиновка неизвестны, остановитесь и уточните модель устройства у установщика."]},
	{"title":"Выходы четырёх каналов","steps":["Найдите на усилителе выходные клеммы CH1, CH2, CH3 и CH4. Это отдельные усилительные каналы.","Определите назначение каналов по схеме вашей системы: например, CH1/CH2 для фронтальной пары, CH3/CH4 для тыловой.","Сверьте полярность каждого динамика и допустимое сопротивление нагрузки с руководством усилителя.","Не объединяйте выходы и не используйте мостовой режим, если он прямо не разрешён производителем и не соответствует нагрузке.","Перед включением попросите установщика проверить схему и отсутствие короткого замыкания."]},
	{"title":"Регуляторы Gain и фильтры","steps":["Запомните: Gain регулирует чувствительность входа усилителя, а не служит обычной ручкой громкости.","Перед настройкой установите исходный уровень Gain согласно инструкции производителя и используйте знакомый аудиоматериал на умеренной громкости.","HPF ограничивает низкие частоты, поступающие на выбранные динамики; LPF ограничивает высокие частоты для сабвуфера или другой соответствующей нагрузки.","Выбирайте частоты среза с учётом характеристик динамиков, корпуса сабвуфера и рекомендаций производителя. Универсальных значений для всех систем нет.","При появлении искажений, резкого нагрева или срабатывании защиты уменьшите уровень и прекратите проверку. Не добивайтесь максимальной громкости."]},
	{"title":"Питание, масса и предохранитель","steps":["Эта часть связана с автомобильной электрикой. Если у вас нет опыта установки усилителей, поручите силовое подключение квалифицированному автоэлектрику.","До любых работ с проводкой питание должно быть безопасно отключено по процедуре производителя автомобиля и оборудования.","Сечение кабеля, тип предохранителя и его номинал выбирают по требованиям конкретного усилителя, длине трассы и характеристикам кабеля. Не подбирайте их наугад.","Предохранитель силовой линии должен защищать кабель и устанавливаться в предусмотренном проектом месте рядом с источником питания.","Не прокладывайте силовой кабель рядом с подвижными деталями, острыми кромками, горячими поверхностями и элементами подушек безопасности. Финальную проверку выполняет установщик."]}

]

var progress := ConfigFile.new()
var sound_enabled := true
var intro_seen := false
var speech_voice := ""
var character: Node3D
var camera: Camera3D
var key_light: DirectionalLight3D
var rim_light: OmniLight3D
var cinematic_rim_spot: SpotLight3D
var gold_kicker_spot: SpotLight3D
var caption: Label
var opening_darkness: ColorRect
var controls: HBoxContainer
var lesson_controls: HBoxContainer
var lesson_support_controls: HBoxContainer
var lesson_text: Label
var _lesson_sequence_generation := 0
var holograms: Array[Node3D] = []
var world_holograms: Array[Node3D] = []
var world_viewport: SubViewport
var cosmic_background: MeshInstance3D
var cosmic_background_material: ShaderMaterial
var portal_controller: Node3D
var active_world: Node3D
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
	_build_cinematic_audio()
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
	host.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(host)

	var viewport := SubViewport.new()
	viewport.name = "EONWorldViewport"
	viewport.size = Vector2i(720, 1280)
	viewport.transparent_bg = false
	viewport.handle_input_locally = true
	viewport.physics_object_picking = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world_viewport = viewport
	host.add_child(viewport)
	host.resized.connect(_sync_world_viewport_size)
	call_deferred("_sync_world_viewport_size")

	var portal_script: Script = load("res://scripts/eon_portal_controller.gd")
	portal_controller = Node3D.new()
	portal_controller.set_script(portal_script)
	portal_controller.name = "EONPortalController"
	viewport.add_child(portal_controller)
	portal_controller.connect("state_changed", Callable(self, "_on_portal_state_changed"))

	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	# A procedural dark sky is also used as an image-based reflection source.
	# This gives the pearl shell, obsidian face and gold trim a real environment
	# to reflect, rather than leaving their glossy surfaces visually flat.
	var cinematic_sky := Sky.new()
	cinematic_sky.process_mode = Sky.PROCESS_MODE_REALTIME
	var nebula_shader := load("res://shaders/neon_cosmic_nebula.gdshader") as Shader
	if nebula_shader == null:
		push_error("Не удалось загрузить анимированный shader космической туманности NEON")
		return
	var nebula_material := ShaderMaterial.new()
	nebula_material.shader = nebula_shader
	cinematic_sky.sky_material = nebula_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = cinematic_sky
	environment.background_color = Color("#02050d")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#9fcfff")
	environment.ambient_light_energy = 0.16
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	# Restrained cinematic post-processing: luminous plasma blooms, while the
	# dark space floor and EON's pearl shell retain contrast and readable detail.
	environment.glow_enabled = true
	environment.glow_intensity = 0.72
	environment.glow_strength = 0.82
	environment.glow_bloom = 0.12
	environment.glow_hdr_threshold = 1.15
	environment.glow_hdr_scale = 1.0
	environment.fog_enabled = true
	environment.fog_light_color = Color("#10284b")
	environment.fog_light_energy = 0.48
	environment.fog_density = 0.009
	environment.fog_sky_affect = 0.12
	environment.fog_depth_begin = 7.0
	environment.fog_depth_end = 34.0
	environment.fog_depth_curve = 1.25
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.015
	environment.adjustment_contrast = 1.08
	environment.adjustment_saturation = 1.07
	environment_node.environment = environment
	viewport.add_child(environment_node)

	camera = Camera3D.new()
	camera.name = "EONIntroCamera"
	camera.position = Vector3(0, -0.53, -8.2)
	camera.fov = 38.0
	camera.current = true
	viewport.add_child(camera)
	camera.look_at(Vector3(0, -0.65, 0), Vector3.UP)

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

	# Two restrained cinematic spot sources sculpt the hero silhouette:
	# a cool back rim separates pearl from space, while a warm kicker catches gold.
	cinematic_rim_spot = SpotLight3D.new()
	cinematic_rim_spot.name = "EONCinematicRimSpot"
	cinematic_rim_spot.position = Vector3(-2.6, 2.3, 0.2)
	cinematic_rim_spot.light_color = Color("#55bfff")
	cinematic_rim_spot.light_energy = 1.05
	cinematic_rim_spot.spot_range = 12.0
	cinematic_rim_spot.spot_angle = 48.0
	cinematic_rim_spot.shadow_enabled = false
	viewport.add_child(cinematic_rim_spot)
	cinematic_rim_spot.look_at(Vector3(0.0, 0.0, 3.6), Vector3.UP)

	gold_kicker_spot = SpotLight3D.new()
	gold_kicker_spot.name = "EONGoldKickerSpot"
	gold_kicker_spot.position = Vector3(2.4, 0.45, 1.2)
	gold_kicker_spot.light_color = Color("#d6a65d")
	gold_kicker_spot.light_energy = 0.52
	gold_kicker_spot.spot_range = 8.5
	gold_kicker_spot.spot_angle = 40.0
	gold_kicker_spot.shadow_enabled = false
	viewport.add_child(gold_kicker_spot)
	gold_kicker_spot.look_at(Vector3(0.0, -0.1, 3.6), Vector3.UP)

	_add_distant_architecture(viewport)

	var model_scene: PackedScene = load("res://scenes/jarvis_character.tscn")
	if model_scene == null:
		push_error("Не удалось загрузить сцену NEON")
		return
	character = model_scene.instantiate()
	character.name = "NEON_LeadCharacter"
	# Match the model's local foot level (~0.12) to the landing platform top (-1.88).
	# This prevents the character from hovering high above the stage.
	character.position = Vector3(0, -1.96, 3.6)
	character.scale = Vector3.ONE * 1.35
	viewport.add_child(character)
	# Always render the actual imported NEON GLB. Reference photos are not
	# runtime character substitutes and must never suppress the live model.
	character.visible = true


func _sync_world_viewport_size() -> void:
	if not is_instance_valid(world_viewport):
		return
	var host := get_node_or_null("ImmersiveWorld") as SubViewportContainer
	if host == null:
		return
	var target_size := Vector2i(maxi(1, roundi(host.size.x)), maxi(1, roundi(host.size.y)))
	if world_viewport.size != target_size:
		world_viewport.size = target_size
	_sync_background_plane_size()


func _build_academy_lobby(viewport: SubViewport) -> void:
	var blue_glow := StandardMaterial3D.new()
	blue_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blue_glow.albedo_color = Color("#087cff")
	blue_glow.emission_enabled = true
	blue_glow.emission = Color("#087cff")
	blue_glow.emission_energy_multiplier = 2.8
	var cyan_glow := StandardMaterial3D.new()
	cyan_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cyan_glow.albedo_color = Color("#24cfff")
	cyan_glow.emission_enabled = true
	cyan_glow.emission = Color("#24cfff")
	cyan_glow.emission_energy_multiplier = 3.2
	var gold_trim := StandardMaterial3D.new()
	gold_trim.albedo_color = Color("#d9a64f")
	gold_trim.metallic = 0.72
	gold_trim.roughness = 0.24
	gold_trim.emission_enabled = true
	gold_trim.emission = Color("#9a5b19")
	gold_trim.emission_energy_multiplier = 0.45
	var dark_blue := StandardMaterial3D.new()
	dark_blue.albedo_color = Color("#061b3c")
	dark_blue.metallic = 0.48
	dark_blue.roughness = 0.28
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color("#071329")
	floor_mat.metallic = 0.62
	floor_mat.roughness = 0.19

	# Reflective floor and the signature circular cyan landing platform.
	_add_lobby_box(viewport, "AcademyReflectiveFloor", Vector3(0, -1.48, 10.0), Vector3(18, 0.12, 26), floor_mat)
	_add_lobby_cylinder(viewport, "NEONLandingPlatformBase", Vector3(0, -1.31, 3.45), 1.72, 0.16, dark_blue)
	_add_lobby_torus(viewport, "NEONLandingPlatformOuterRing", Vector3(0, -1.205, 3.45), 1.68, 1.76, cyan_glow)
	_add_lobby_torus(viewport, "NEONLandingPlatformInnerRing", Vector3(0, -1.205, 3.45), 1.22, 1.29, blue_glow)
	_add_lobby_cylinder(viewport, "NEONLandingPlatformCore", Vector3(0, -1.205, 3.45), 1.18, 0.025, cyan_glow)

	# Deep-blue academy wall, framed panoramic window, and luminous architectural ribs.
	_add_lobby_box(viewport, "AcademyRearWall", Vector3(0, 1.0, 18.0), Vector3(18, 8, 0.35), dark_blue)
	for side in [-1.0, 1.0]:
		_add_lobby_box(viewport, "AcademyVerticalBlueRib_%s" % str(side), Vector3(side * 4.75, 0.2, 14.0), Vector3(0.09, 5.6, 0.12), blue_glow)
		_add_lobby_box(viewport, "AcademyVerticalCyanRib_%s" % str(side), Vector3(side * 4.55, 0.2, 14.0), Vector3(0.035, 5.2, 0.08), cyan_glow)
		_add_lobby_box(viewport, "KazakhGoldOrnamentPanel_%s" % str(side), Vector3(side * 4.12, 0.15, 14.15), Vector3(0.30, 4.3, 0.08), gold_trim)
	_add_lobby_box(viewport, "AcademyTopLightBand", Vector3(0, 3.18, 14.0), Vector3(9.6, 0.08, 0.12), cyan_glow)
	_add_lobby_box(viewport, "AcademyWindowLowerBand", Vector3(0, -0.86, 14.0), Vector3(9.4, 0.055, 0.12), blue_glow)

	# A compact stylized Astana skyline behind the panoramic window.
	var building_specs := [
		Vector3(-3.25, -0.10, 0.62), Vector3(-2.55, 0.28, 0.48),
		Vector3(-1.86, 0.06, 0.72), Vector3(-1.18, 0.42, 0.46),
		Vector3(1.35, 0.18, 0.52), Vector3(2.08, 0.48, 0.42),
		Vector3(2.78, 0.02, 0.66), Vector3(3.42, 0.24, 0.48)
	]
	for index in range(building_specs.size()):
		var spec: Vector3 = building_specs[index]
		var height := 1.2 + spec.y * 1.7
		_add_lobby_box(viewport, "AstanaSkylineTower_%02d" % index, Vector3(spec.x, -0.86 + height * 0.5, 17.35), Vector3(spec.z, height, 0.34), dark_blue)
		_add_lobby_box(viewport, "AstanaSkylineLight_%02d" % index, Vector3(spec.x, -0.86 + height * 0.5, 17.12), Vector3(0.025, height * 0.86, 0.025), blue_glow)
	# Bayterek-inspired landmark silhouette and golden crown.
	_add_lobby_cylinder(viewport, "AstanaLandmarkTower", Vector3(2.45, -0.05, 16.75), 0.055, 1.75, gold_trim)
	_add_lobby_sphere(viewport, "AstanaLandmarkGoldenCrown", Vector3(2.45, 0.93, 16.75), 0.22, gold_trim)
	_add_lobby_torus(viewport, "AstanaLandmarkCrownHalo", Vector3(2.45, 0.93, 16.75), 0.24, 0.27, gold_trim)

	# Reference composition: left learning kiosk with cyan frame and Russian learning message.
	_add_lobby_box(viewport, "AcademyLearningKiosk", Vector3(-3.55, 0.72, 13.72), Vector3(2.25, 3.65, 0.16), dark_blue)
	for edge_x in [-4.68, -2.42]:
		_add_lobby_box(viewport, "LearningKioskFrame_%s" % str(edge_x), Vector3(edge_x, 0.72, 13.60), Vector3(0.045, 3.72, 0.055), cyan_glow)
	_add_lobby_box(viewport, "LearningBookLeftPage", Vector3(-3.88, 1.55, 13.57), Vector3(0.34, 0.48, 0.035), cyan_glow)
	_add_lobby_box(viewport, "LearningBookRightPage", Vector3(-3.48, 1.55, 13.57), Vector3(0.34, 0.48, 0.035), cyan_glow)
	var learning_text := Label3D.new()
	learning_text.name = "AcademyLearningRussianText"
	learning_text.text = "Учись\nРазвивайся\nСоздавай\nбудущее"
	learning_text.font_size =  48
	learning_text.pixel_size = 0.006
	learning_text.modulate = Color("#b9eaff")
	learning_text.position = Vector3(-4.30, 0.35, 13.54)
	learning_text.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	learning_text.rotation_degrees.y = 180.0 # Face the camera; never render the back of Label3D text.
	viewport.add_child(learning_text)

	# Right-side academy identity wall with a warm sun emblem and clear title.
	_add_lobby_box(viewport, "JARVISAcademyBrandPanel", Vector3(2.75, 2.12, 13.82), Vector3(4.0, 2.65, 0.16), dark_blue)
	var academy_title := Label3D.new()
	academy_title.name = "JARVISAcademyTitle"
	academy_title.text = "JARVIS KZ\nTECHNOLOGY\nACADEMY"
	academy_title.font_size =  64
	academy_title.pixel_size = 0.006
	academy_title.modulate = Color("#54cfff")
	academy_title.position = Vector3(2.55, 1.58, 13.70)
	academy_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	academy_title.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	academy_title.rotation_degrees.y = 180.0 # Front side faces the camera at negative Z.
	viewport.add_child(academy_title)
	_add_lobby_sphere(viewport, "AcademyGoldSunEmblem", Vector3(2.55, 3.05, 13.68), 0.20, gold_trim)
	_add_lobby_torus(viewport, "AcademyGoldSunHalo", Vector3(2.55, 3.05, 13.66), 0.27, 0.30, gold_trim)

	# Lounge seating under the panoramic skyline, kept low so it does not compete with NEON.
	_add_lobby_box(viewport, "AcademyLoungeSofaSeat", Vector3(2.55, -1.02, 13.10), Vector3(3.6, 0.34, 0.72), dark_blue)
	_add_lobby_box(viewport, "AcademyLoungeSofaBack", Vector3(2.55, -0.68, 13.43), Vector3(3.6, 0.72, 0.22), dark_blue)
	_add_lobby_box(viewport, "AcademyLoungeSofaArmLeft", Vector3(0.70, -0.88, 13.18), Vector3(0.32, 0.62, 0.78), gold_trim)
	_add_lobby_box(viewport, "AcademyLoungeSofaArmRight", Vector3(4.40, -0.88, 13.18), Vector3(0.32, 0.62, 0.78), gold_trim)
	_add_lobby_cylinder(viewport, "AcademyLoungeSideTable", Vector3(-1.65, -1.17, 12.85), 0.48, 0.10, gold_trim)

	# Green indoor plants in metallic planters frame the lobby like the approved reference.
	var plant_material := StandardMaterial3D.new()
	plant_material.albedo_color = Color("#327b4b")
	plant_material.roughness = 0.72
	plant_material.metallic = 0.0
	for plant_index in range(2):
		var plant_x := -5.05 + float(plant_index) * 1.05
		_add_lobby_cylinder(viewport, "AcademyPlanter_%d" % plant_index, Vector3(plant_x, -1.12, 12.65), 0.34, 0.52, gold_trim)
		for leaf_index in range(7):
			var leaf := _add_lobby_sphere(viewport, "AcademyPlantLeaf_%d_%d" % [plant_index, leaf_index], Vector3(plant_x + sin(float(leaf_index) * TAU / 7.0) * 0.42, -0.05 + float(leaf_index % 3) * 0.17, 12.65 + cos(float(leaf_index) * TAU / 7.0) * 0.20), 0.22, plant_material)
			leaf.scale = Vector3(1.8, 0.52, 0.62)

	# Warm ceiling spots and subtle gold vertical details.
	for index in range(5):
		var x := -3.2 + float(index) * 1.6
		_add_lobby_sphere(viewport, "AcademyCeilingSpot_%02d" % index, Vector3(x, 3.28, 10.5), 0.055, gold_trim)

func _add_lobby_box(parent: Node, node_name: String, position: Vector3, dimensions: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)

func _add_lobby_cylinder(parent: Node, node_name: String, position: Vector3, radius: float, height: float, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 64
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	parent.add_child(instance)

func _add_lobby_torus(parent: Node, node_name: String, position: Vector3, inner_radius: float, outer_radius: float, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_radius
	mesh.outer_radius = outer_radius
	mesh.rings = 72
	mesh.ring_segments = 12
	instance.mesh = mesh
	instance.position = position
	instance.rotation.x = PI * 0.5
	instance.material_override = material
	parent.add_child(instance)

func _add_lobby_sphere(parent: Node, node_name: String, position: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _add_distant_architecture(viewport: SubViewport) -> void:
	# The approved character reference is a modeling/QA source, never a runtime
	# background image. Rendering that photo here hides the live 3D NEON model.
	# Keep the cinematic wallpaper behind the imported rigged GLB instead.
	const nebula_path := "res://assets/backgrounds/neon_cosmic_wallpaper_2k.png"
	if ResourceLoader.exists(nebula_path):
		var nebula_texture := load(nebula_path) as Texture2D
		if nebula_texture != null:
			_add_background_plane(viewport, nebula_texture, "NEONLiveCosmicWallpaper", true, 0.12)
	else:
		push_warning("NEON: 2K Hubble Trifid wallpaper asset is missing; the animated sky shader is being used as a fallback.")

	_build_neon_pedestal(viewport)
	push_warning("NEON: утверждённая фотография интерьера не включена в проект. Процедурная комната отключена до добавления исходного референса.")

func _add_background_plane(viewport: SubViewport, texture: Texture2D, node_name: String, animate_flow: bool, emission_strength: float) -> void:
	var shader := load("res://shaders/neon_cosmic_wallpaper.gdshader") as Shader
	if shader == null:
		push_error("Не удалось загрузить shader полноэкранного фона NEON")
		return
	cosmic_background = MeshInstance3D.new()
	cosmic_background.name = node_name
	var quad := QuadMesh.new()
	cosmic_background.mesh = quad
	cosmic_background.position = Vector3(0.0, 0.12, 7.8)
	cosmic_background_material = ShaderMaterial.new()
	cosmic_background_material.shader = shader
	cosmic_background_material.set_shader_parameter("background_texture", texture)
	cosmic_background_material.set_shader_parameter("texture_aspect", float(texture.get_width()) / maxf(1.0, float(texture.get_height())))
	cosmic_background_material.set_shader_parameter("animate_flow", animate_flow)
	cosmic_background_material.set_shader_parameter("flow_amount", 0.026)
	cosmic_background_material.set_shader_parameter("emission_strength", emission_strength)
	cosmic_background.material_override = cosmic_background_material
	viewport.add_child(cosmic_background)
	_sync_background_plane_size()

func _sync_background_plane_size() -> void:
	if not is_instance_valid(cosmic_background) or not is_instance_valid(camera) or not is_instance_valid(world_viewport):
		return
	var quad := cosmic_background.mesh as QuadMesh
	if quad == null:
		return
	var distance := absf(cosmic_background.global_position.z - camera.global_position.z)
	var visible_height := 2.0 * distance * tan(deg_to_rad(camera.fov * 0.5))
	var aspect := float(maxi(1, world_viewport.size.x)) / float(maxi(1, world_viewport.size.y))
	var cover_overscan := 1.18
	quad.size = Vector2(visible_height * aspect * cover_overscan, visible_height * cover_overscan)
	if cosmic_background_material != null:
		cosmic_background_material.set_shader_parameter("viewport_aspect", aspect)

func _build_neon_pedestal(viewport: SubViewport) -> void:
	var floor := MeshInstance3D.new()
	floor.name = "AcademyReflectiveFloor"
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(36.0, 36.0)
	floor.mesh = floor_mesh
	floor.position = Vector3(0.0, -2.18, 3.6)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("#071522")
	floor_material.metallic = 0.52
	floor_material.roughness = 0.24
	floor_material.emission_enabled = true
	floor_material.emission = Color("#061c32")
	floor_material.emission_energy_multiplier = 0.22
	floor.material_override = floor_material
	viewport.add_child(floor)

	var platform := MeshInstance3D.new()
	platform.name = "NEONLandingPlatformBase"
	var platform_mesh := CylinderMesh.new()
	platform_mesh.top_radius = 1.12
	platform_mesh.bottom_radius = 1.22
	platform_mesh.height = 0.16
	platform_mesh.radial_segments = 96
	platform.mesh = platform_mesh
	platform.position = Vector3(0.0, -1.96, 3.6)
	var platform_material := StandardMaterial3D.new()
	platform_material.albedo_color = Color("#0b1c2d")
	platform_material.metallic = 0.82
	platform_material.roughness = 0.2
	platform_material.emission_enabled = true
	platform_material.emission = Color("#063f72")
	platform_material.emission_energy_multiplier = 0.42
	platform.material_override = platform_material
	viewport.add_child(platform)

	var rim := MeshInstance3D.new()
	rim.name = "NEONLandingPlatformCyanRim"
	var rim_mesh := TorusMesh.new()
	rim_mesh.inner_radius = 1.12
	rim_mesh.outer_radius = 1.17
	rim_mesh.rings = 12
	rim_mesh.ring_segments = 96
	rim.mesh = rim_mesh
	rim.position = Vector3(0.0, -1.87, 3.6)
	var rim_material := StandardMaterial3D.new()
	rim_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rim_material.albedo_color = Color("#24cfff")
	rim_material.emission_enabled = true
	rim_material.emission = Color("#14aaff")
	rim_material.emission_energy_multiplier = 2.1
	rim.material_override = rim_material
	viewport.add_child(rim)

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
	lesson_controls.anchor_top = 0.94
	lesson_controls.anchor_bottom = 0.995
	lesson_controls.alignment = BoxContainer.ALIGNMENT_CENTER
	lesson_controls.add_theme_constant_override("separation", 8)
	lesson_controls.visible = false
	layer.add_child(lesson_controls)

	lesson_support_controls = HBoxContainer.new()
	lesson_support_controls.name = "LessonSupportControls"
	lesson_support_controls.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	lesson_support_controls.anchor_left = 0.05
	lesson_support_controls.anchor_right = 0.95
	lesson_support_controls.anchor_top = 0.885
	lesson_support_controls.anchor_bottom = 0.935
	lesson_support_controls.alignment = BoxContainer.ALIGNMENT_CENTER
	lesson_support_controls.add_theme_constant_override("separation", 6)
	lesson_support_controls.visible = false
	layer.add_child(lesson_support_controls)

	var not_worked_button := Button.new()
	not_worked_button.name = "LessonNotWorked"
	not_worked_button.text = "Не получилось"
	not_worked_button.custom_minimum_size = Vector2(104, 40)
	not_worked_button.add_theme_font_size_override("font_size", 12)
	not_worked_button.pressed.connect(_lesson_not_worked)
	lesson_support_controls.add_child(not_worked_button)

	var repeat_button := Button.new()
	repeat_button.name = "RepeatLessonStep"
	repeat_button.text = "Повторить"
	repeat_button.custom_minimum_size = Vector2(104, 40)
	repeat_button.add_theme_font_size_override("font_size", 12)
	repeat_button.pressed.connect(_repeat_lesson_step)
	lesson_support_controls.add_child(repeat_button)

	var help_button := Button.new()
	help_button.name = "LessonHelp"
	help_button.text = "Нужна помощь"
	help_button.custom_minimum_size = Vector2(104, 40)
	help_button.add_theme_font_size_override("font_size", 12)
	help_button.pressed.connect(_show_lesson_help)
	lesson_support_controls.add_child(help_button)

	var lesson_panel := PanelContainer.new()
	lesson_panel.name = "LessonInstructionPanel"
	lesson_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	lesson_panel.anchor_left = 0.07
	lesson_panel.anchor_right = 0.93
	lesson_panel.anchor_top = 0.67
	lesson_panel.anchor_bottom = 0.88
	lesson_panel.offset_left = 0
	lesson_panel.offset_right = 0
	lesson_panel.offset_top = 0
	lesson_panel.offset_bottom = 0
	var lesson_panel_style := StyleBoxFlat.new()
	lesson_panel_style.bg_color = Color(0.015, 0.045, 0.085, 0.92)
	lesson_panel_style.border_color = Color(0.20, 0.68, 0.88, 0.78)
	lesson_panel_style.set_border_width_all(2)
	lesson_panel_style.set_corner_radius_all(18)
	lesson_panel_style.content_margin_left = 22
	lesson_panel_style.content_margin_right = 22
	lesson_panel_style.content_margin_top = 14
	lesson_panel_style.content_margin_bottom = 14
	lesson_panel.add_theme_stylebox_override("panel", lesson_panel_style)
	lesson_panel.visible = false
	layer.add_child(lesson_panel)

	lesson_text = Label.new()
	lesson_text.name = "LessonInstructionText"
	lesson_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lesson_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lesson_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	lesson_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lesson_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lesson_text.add_theme_font_size_override("font_size", 19)
	lesson_text.add_theme_color_override("font_color", Color("#eff9ff"))
	lesson_panel.add_child(lesson_text)

	var back_step := Button.new()
	back_step.text = "Назад"
	back_step.custom_minimum_size = Vector2(82, 44)
	back_step.pressed.connect(_previous_lesson_step)
	lesson_controls.add_child(back_step)

	var next_step := Button.new()
	next_step.name = "NextLessonStep"
	next_step.text = "Следующий шаг"
	next_step.custom_minimum_size = Vector2(150, 44)
	next_step.pressed.connect(_next_lesson_step)
	lesson_controls.add_child(next_step)

	var close_lesson := Button.new()
	close_lesson.text = "К темам"
	close_lesson.custom_minimum_size = Vector2(82, 44)
	close_lesson.pressed.connect(_close_lesson)
	lesson_controls.add_child(close_lesson)

func _build_cinematic_audio() -> void:
	var portal_open_player := AudioStreamPlayer.new()
	portal_open_player.name = "PortalOpeningSound"
	portal_open_player.volume_db = -10.0
	add_child(portal_open_player)
	portal_open_player.stream = _make_portal_transition_sfx("open")
	set_meta("portal_open_player", portal_open_player)

	var portal_travel_player := AudioStreamPlayer.new()
	portal_travel_player.name = "PortalTravelSound"
	portal_travel_player.volume_db = -11.0
	add_child(portal_travel_player)
	portal_travel_player.stream = _make_portal_transition_sfx("travel")
	set_meta("portal_travel_player", portal_travel_player)

	var portal_arrival_player := AudioStreamPlayer.new()
	portal_arrival_player.name = "PortalArrivalSound"
	portal_arrival_player.volume_db = -14.0
	add_child(portal_arrival_player)
	portal_arrival_player.stream = _make_portal_transition_sfx("arrival")
	set_meta("portal_arrival_player", portal_arrival_player)

	var portal_return_player := AudioStreamPlayer.new()
	portal_return_player.name = "PortalReturnSound"
	portal_return_player.volume_db = -10.0
	add_child(portal_return_player)
	portal_return_player.stream = _make_portal_transition_sfx("return")
	set_meta("portal_return_player", portal_return_player)

	var whoosh_player := AudioStreamPlayer.new()
	whoosh_player.name = "CinematicWhoosh"
	whoosh_player.volume_db = -7.0
	add_child(whoosh_player)
	whoosh_player.stream = _make_sweep_sfx(0.78, 170.0, 55.0, 0.34)
	set_meta("whoosh_player", whoosh_player)

	var chime_player := AudioStreamPlayer.new()
	chime_player.name = "HologramChime"
	chime_player.volume_db = -12.0
	add_child(chime_player)
	chime_player.stream = _make_chime_sfx()
	set_meta("chime_player", chime_player)

func _make_sweep_sfx(duration: float, start_hz: float, end_hz: float, noise_mix: float) -> AudioStreamWAV:
	var rate := 22050
	var samples := int(duration * rate)
	var bytes := PackedByteArray()
	bytes.resize(samples * 2)
	for i in range(samples):
		var t := float(i) / float(rate)
		var progress := float(i) / float(samples)
		var envelope := pow(1.0 - progress, 1.7) * minf(1.0, progress * 12.0)
		var frequency := lerpf(start_hz, end_hz, progress)
		var phase := TAU * (start_hz * t + (end_hz - start_hz) * t * progress * 0.5)
		var tonal := sin(phase) * 0.42
		var noise := sin(float(i) * 12.9898) * cos(float(i) * 0.137)
		var value := clampf((tonal + noise * noise_mix) * envelope * 0.48, -1.0, 1.0)
		bytes.encode_s16(i * 2, int(value * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	return stream

func _make_chime_sfx() -> AudioStreamWAV:
	var rate := 22050
	var duration := 0.48
	var samples := int(duration * rate)
	var bytes := PackedByteArray()
	bytes.resize(samples * 2)
	for i in range(samples):
		var t := float(i) / float(rate)
		var envelope := exp(-t * 7.5)
		var tone := sin(TAU * 880.0 * t) * 0.55 + sin(TAU * 1320.0 * t) * 0.24
		var value := clampf(tone * envelope * 0.42, -1.0, 1.0)
		bytes.encode_s16(i * 2, int(value * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	return stream

func _make_portal_transition_sfx(kind: String) -> AudioStreamWAV:
	# Original offline procedural sound design: layered sub-bass, filtered noise,
	# resonant partials and shaped envelopes. No remote audio or runtime downloads.
	var rate := 24000
	var duration := 1.35
	if kind == "open":
		duration = 1.12
	elif kind == "arrival":
		duration = 0.92
	elif kind == "return":
		duration = 1.28
	var samples := int(duration * rate)
	var bytes := PackedByteArray()
	bytes.resize(samples * 4)
	var low_noise := 0.0
	var noise_rng := RandomNumberGenerator.new()
	noise_rng.seed = 49201 + kind.hash()
	for i in range(samples):
		var t := float(i) / float(rate)
		var p := float(i) / float(samples)
		var noise := noise_rng.randf_range(-1.0, 1.0)
		low_noise = lerpf(low_noise, noise, 0.075)
		var airy_noise := noise - low_noise
		var value := 0.0
		match kind:
			"open":
				var swell := pow(sin(minf(1.0, p) * PI * 0.5), 1.25)
				var fade := 1.0 - smoothstep(0.82, 1.0, p)
				var bass_phase := TAU * (43.0 * t + 19.0 * t * t)
				var rising_phase := TAU * (118.0 * t + 112.0 * t * t)
				var crackle_gate := pow(maxf(0.0, sin(t * 57.0) * sin(t * 91.0)), 8.0)
				value = (sin(bass_phase) * 0.31 + sin(rising_phase) * 0.12 + airy_noise * 0.24 + crackle_gate * noise * 0.12) * swell * fade
			"travel":
				var attack := smoothstep(0.0, 0.16, p)
				var body := sin(PI * p) * 0.72 + 0.28
				var fade := 1.0 - smoothstep(0.82, 1.0, p)
				var bass := sin(TAU * (58.0 * t + (34.0 - 58.0) * t * p * 0.5))
				var sweep := sin(TAU * (245.0 * t + (72.0 - 245.0) * t * p * 0.5))
				var shimmer := sin(TAU * (430.0 * t + (160.0 - 430.0) * t * p * 0.5))
				value = (bass * 0.28 + sweep * 0.19 + shimmer * 0.06 + airy_noise * 0.39) * attack * body * fade
			"arrival":
				var thump := sin(TAU * 54.0 * t) * exp(-t * 19.0) * 0.38
				var bell_env := exp(-t * 4.6)
				var bell := sin(TAU * 523.25 * t) * 0.20 + sin(TAU * 783.99 * t) * 0.13 + sin(TAU * 1046.5 * t) * 0.075
				var shimmer_env := exp(-t * 7.2)
				var shimmer := sin(TAU * 1568.0 * t + sin(t * 11.0) * 0.18) * 0.035
				value = thump + bell * bell_env + shimmer * shimmer_env + airy_noise * exp(-t * 8.0) * 0.055
			"return":
				var attack := smoothstep(0.0, 0.12, p)
				var fade := 1.0 - smoothstep(0.76, 1.0, p)
				var bass := sin(TAU * (38.0 * t + 29.0 * t * t)) * 0.25
				var rising := sin(TAU * (72.0 * t + 138.0 * t * t)) * 0.17
				var airy := airy_noise * (0.28 + 0.16 * sin(PI * p))
				var sparkle_gate := pow(maxf(0.0, sin(t * 73.0) * sin(t * 49.0)), 10.0)
				value = (bass + rising + airy + sparkle_gate * noise * 0.08) * attack * fade
		var edge_fade := minf(1.0, t * 55.0) * minf(1.0, (duration - t) * 48.0)
		value = clampf(value * edge_fade * 0.58, -0.92, 0.92)
		var pan := 0.0
		if kind == "travel":
			pan = sin(p * TAU) * 0.68
		elif kind == "return":
			pan = -sin(p * TAU) * 0.62
		elif kind == "open":
			pan = sin(p * PI) * 0.16
		var left_gain := sqrt((1.0 - pan) * 0.5)
		var right_gain := sqrt((1.0 + pan) * 0.5)
		bytes.encode_s16(i * 4, int(clampf(value * left_gain, -1.0, 1.0) * 32767.0))
		bytes.encode_s16(i * 4 + 2, int(clampf(value * right_gain, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = true
	stream.data = bytes
	return stream

func _on_portal_state_changed(state_name: String) -> void:
	match state_name:
		"OPENING":
			_play_cinematic_sfx("portal_open_player")
		"TRANSIT":
			_play_cinematic_sfx("portal_travel_player")
		"ARRIVING":
			_play_cinematic_sfx("portal_arrival_player")
		"RETURNING":
			_play_cinematic_sfx("portal_return_player")

func _play_cinematic_sfx(player_key: String) -> void:
	if not sound_enabled:
		return
	var player := get_meta(player_key) as AudioStreamPlayer
	if player != null:
		player.play()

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

	# Reveal the star field and nebula first, then bring EON forward through it.
	_play_cinematic_sfx("whoosh_player")
	var light_tween := create_tween().set_parallel(true)
	light_tween.tween_property(key_light, "light_energy", 1.35, 2.2)
	light_tween.tween_property(rim_light, "light_energy", 1.55, 2.2)
	var reveal := create_tween()
	reveal.tween_property(opening_darkness, "color:a", 0.0, 2.0)
	await reveal.finished
	await light_tween.finished

	# The approach has its own soft air-sweep accent and visible world-space travel.
	# NEON greets on the pedestal. Keep both character and camera at their authored
	# positions; the intro must not push the character toward the viewer or dolly the camera.
	_play_cinematic_sfx("chime_player")
	if character.has_method("greet"):
		character.call("greet")
	await get_tree().create_timer(0.55).timeout

	controls.visible = true
	for spoken_line in INTRO_LINES:
		if not sequence_running:
			return
		await _say(str(spoken_line), _estimate_speech_duration(str(spoken_line)))

	# Present all seven directions in order, not just the first one.
	await _present_all_topics()
	if not sequence_running:
		return

	await _say(CLOSING_LINE, _estimate_speech_duration(CLOSING_LINE))
	intro_seen = true
	_save_progress()
	current_screen = "universe"
	sequence_running = false
	controls.get_child(0).text = "К темам"

func _present_all_topics() -> void:
	for index in range(TRACKS.size()):
		if not sequence_running:
			return
		var orb := _create_hologram(index)
		var reveal_tween: Tween = _reveal_hologram(orb)
		# The sphere appears with a chime, then EON speaks its description.
		await _say(str(TRACKS[index].intro), _estimate_speech_duration(str(TRACKS[index].intro)))
		if reveal_tween.is_running():
			await reveal_tween.finished
		if index < TRACKS.size() - 1:
			await get_tree().create_timer(0.05).timeout

func _estimate_speech_duration(message: String) -> float:
	# Keep the welcome narration flowing: use a lighter safety margin so queued
	# phrases do not leave long artificial silences between one another.
	return maxf(1.45, float(message.length()) / 12.5 + 0.32)

func _on_tts_utterance_finished(utterance_id: int) -> void:
	_tts_last_completed_id = maxi(_tts_last_completed_id, utterance_id)
	tts_utterance_finished.emit(utterance_id)

func _say(message: String, fallback_duration: float) -> void:
	# Serialize Android TTS by a conservative text-length estimate. The old
	# 8-second watchdog called tts_stop() and cut every longer instruction off.
	var cancel_generation := _tts_cancel_generation
	var speech_duration := maxf(fallback_duration, _estimate_speech_duration(message))
	if sound_enabled and not speech_voice.is_empty():
		_tts_next_utterance_id += 1
		var utterance_id := _tts_next_utterance_id
		DisplayServer.tts_speak(message, speech_voice, 100, 0.96, 0.94, utterance_id, true)
		await get_tree().create_timer(speech_duration).timeout
	else:
		await get_tree().create_timer(maxf(1.0, minf(speech_duration, 3.0))).timeout
	if cancel_generation != _tts_cancel_generation:
		return

func _create_hologram(index: int) -> Node3D:
	var viewport := get_node("ImmersiveWorld/EONWorldViewport") as SubViewport
	var angle := deg_to_rad(-132.0 + float(index) * 44.0)
	_play_cinematic_sfx("chime_player")
	var orb := Node3D.new()
	orb.name = "TopicOrb_%02d" % index
	# Negative Z is the camera side. Keep every topic in front of EON, never behind him.
	var target := Vector3(sin(angle) * 0.62, cos(angle) * 1.58, -1.65)
	orb.position = target + Vector3(0, 0, 3.0)
	orb.set_meta("float_phase", float(index) * 0.82)
	orb.set_meta("base_y", target.y)
	orb.scale = Vector3.ONE * 0.08
	viewport.add_child(orb)


	# A single contained plasma body: no orbit rings, no decorative hoops.
	var core_container := Node3D.new()
	core_container.name = "LuminousCore"
	orb.add_child(core_container)
	var core := MeshInstance3D.new()
	core.name = "GlowingGlassSphere"
	var core_mesh := SphereMesh.new()
	core_mesh.radius = 0.43
	core_mesh.height = 0.86
	core_mesh.radial_segments = 64
	core_mesh.rings = 40
	core.mesh = core_mesh
	var plasma_material := ShaderMaterial.new()
	var plasma_shader := Shader.new()
	plasma_shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 19.19);
	return fract(p.x * p.y);
}
float noise21(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 uv = UV;
	float time = TIME;
	float latitude = (uv.y - 0.5) * 3.14159;
	float longitude = uv.x * 6.28318;
	vec2 flow = vec2(longitude * 2.0 + sin(latitude * 5.0 - time * 1.8),
		latitude * 7.0 + time * 2.4);
	float turbulence = noise21(flow * 3.2 + vec2(time * 0.8, -time * 0.55));
	float filament_a = pow(max(0.0, sin(flow.x * 3.2 + turbulence * 8.0 + sin(flow.y * 2.0) * 2.0)), 15.0);
	float filament_b = pow(max(0.0, sin(flow.y * 4.0 - flow.x * 1.7 + time * 3.1)), 22.0);
	float branching = pow(max(0.0, sin(flow.x * 7.0 + sin(flow.y * 3.0 + time) * 2.8)), 28.0);
	float arcs = clamp(filament_a * 0.8 + filament_b * 0.65 + branching * 0.45, 0.0, 1.0);
	float core_glow = exp(-abs(latitude) * 3.4) * (0.62 + turbulence * 0.38);
	float limb = smoothstep(0.0, 0.28, abs(latitude));
	vec3 deep_blue = vec3(0.008, 0.075, 0.22);
	vec3 electric = vec3(0.025, 0.42, 0.92);
	vec3 cyan = vec3(0.22, 0.86, 1.0);
	vec3 plasma = mix(deep_blue, electric, 0.35 + turbulence * 0.42);
	plasma = mix(plasma, cyan, arcs * 0.88 + core_glow * 0.18);
	float hot_center = pow(max(0.0, 1.0 - abs(latitude) * 2.7), 5.0);
	plasma = mix(plasma, vec3(0.78, 0.96, 1.0), hot_center * (0.22 + arcs * 0.35));
	ALBEDO = plasma;
	EMISSION = plasma * (0.75 + arcs * 5.0 + core_glow * 1.6);
	ALPHA = clamp(0.22 + limb * 0.20 + arcs * 0.72, 0.22, 0.94);
}
"""
	plasma_material.shader = plasma_shader
	core.material_override = plasma_material
	core_container.add_child(core)
	_add_plasma_lightning(core_container, index)

	var plasma_light := OmniLight3D.new()
	plasma_light.name = "PlasmaCoreLight"
	plasma_light.light_color = Color("#31bfff")
	plasma_light.light_energy = 1.15
	plasma_light.omni_range = 2.0
	orb.add_child(plasma_light)

	var title := Label3D.new()
	title.name = "HologramTitle"
	title.text = str(TRACKS[index].title)
	title.font_size = 22
	title.pixel_size = 0.0035
	title.modulate = Color("#effbff")
	title.outline_size = 7
	title.outline_modulate = Color("#075477")
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	title.position = Vector3(0, -0.64, 0)
	title.no_depth_test = true
	orb.add_child(title)

	var area := Area3D.new()
	area.name = "TouchTarget"
	area.input_ray_pickable = true
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.58
	collision.shape = shape
	area.add_child(collision)
	area.input_event.connect(_on_hologram_input_event.bind(index))
	orb.add_child(area)

	var glow := OmniLight3D.new()
	glow.name = "OrbAmbientGlow"
	glow.light_color = Color("#37cfff")
	glow.light_energy = 0.72
	glow.omni_range = 1.7
	orb.add_child(glow)
	holograms.append(orb)
	return orb

func _add_plasma_lightning(parent: Node3D, topic_index: int) -> void:
	# A handful of irregular branching discharges make each sphere read as contained ball lightning.
	# The arcs sit just above the glass surface and rotate with the plasma core, never forming rings.
	var arc_material := StandardMaterial3D.new()
	arc_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	arc_material.albedo_color = Color("#a8f5ff")
	arc_material.emission_enabled = true
	arc_material.emission = Color("#38cfff")
	arc_material.emission_energy_multiplier = 5.2
	arc_material.roughness = 0.22

	for arc_index in range(4):
		var points: Array[Vector3] = []
		var base_angle := -PI * 0.5 + (float(arc_index) - 1.5) * 0.34 + float(topic_index) * 0.13
		for step in range(8):
			var t := float(step) / 7.0
			var latitude := lerpf(-0.82, 0.82, t) + sin(t * TAU * 1.5 + float(topic_index) * 0.7 + float(arc_index)) * 0.055
			var longitude := base_angle + sin(t * 7.0 + float(arc_index) * 1.2) * 0.075
			var radius := 0.445
			points.append(Vector3(cos(latitude) * cos(longitude), sin(latitude), cos(latitude) * sin(longitude)) * radius)
		for segment_index in range(points.size() - 1):
			_add_plasma_segment(parent, "LightningArc_%02d_%02d" % [arc_index, segment_index], points[segment_index], points[segment_index + 1], 0.0042, arc_material)
		for branch_index in [2, 5]:
			var branch_start: Vector3 = points[branch_index]
			var branch_side := -1.0 if (arc_index + branch_index) % 2 == 0 else 1.0
			var branch_end := (branch_start.normalized() + Vector3(branch_side * 0.12, 0.16 * branch_side, 0.10)).normalized() * 0.49
			_add_plasma_segment(parent, "LightningBranch_%02d_%02d" % [arc_index, branch_index], branch_start, branch_end, 0.0028, arc_material)
			var spark := MeshInstance3D.new()
			spark.name = "LightningSpark_%02d_%02d" % [arc_index, branch_index]
			var spark_mesh := SphereMesh.new()
			spark_mesh.radius = 0.012
			spark_mesh.height = 0.024
			spark_mesh.radial_segments = 10
			spark_mesh.rings = 6
			spark.mesh = spark_mesh
			spark.position = branch_end
			spark.material_override = arc_material
			parent.add_child(spark)

func _add_plasma_segment(parent: Node, node_name: String, start: Vector3, finish: Vector3, radius: float, material: Material) -> void:
	var direction := finish - start
	if direction.length_squared() < 0.000001:
		return
	var segment_mesh := CylinderMesh.new()
	segment_mesh.top_radius = radius * 0.42
	segment_mesh.bottom_radius = radius
	segment_mesh.height = direction.length()
	segment_mesh.radial_segments = 5
	var segment := MeshInstance3D.new()
	segment.name = node_name
	segment.mesh = segment_mesh
	segment.position = (start + finish) * 0.5
	segment.quaternion = Quaternion(Vector3.UP, direction.normalized())
	segment.material_override = material
	parent.add_child(segment)

func _process(delta: float) -> void:
	var clock := float(Time.get_ticks_msec()) / 1000.0
	if current_screen == "universe":
		# Camera framing stays locked; only lighting and interface elements animate.
		if is_instance_valid(rim_light):
			rim_light.light_energy = 1.55 + sin(clock * 0.72) * 0.055
		if is_instance_valid(cinematic_rim_spot):
			cinematic_rim_spot.light_energy = 1.05 + sin(clock * 0.56) * 0.045
		if is_instance_valid(gold_kicker_spot):
			gold_kicker_spot.light_energy = 0.52 + sin(clock * 0.43 + 1.1) * 0.025
		for orb in holograms:
			if not is_instance_valid(orb):
				continue
			var phase := float(orb.get_meta("float_phase", 0.0))
			orb.position.y = float(orb.get_meta("base_y", orb.position.y)) + sin(clock * 1.25 + phase) * 0.035
			var core := orb.get_node_or_null("LuminousCore") as Node3D
			if core != null:
				var pulse := 1.0 + sin(clock * 2.8 + phase) * 0.09
				core.scale = Vector3.ONE * pulse
				core.rotation.y += delta * 0.22
				core.rotation.x = sin(clock * 0.34 + phase) * 0.035
	elif current_screen == "world":
		for orb in world_holograms:
			if not is_instance_valid(orb):
				continue
			var core := orb.get_node_or_null("SubtopicCore") as Node3D
			if core != null:
				var pulse := 1.0 + sin(clock * 3.1 + float(orb.get_index())) * 0.12
				core.scale = Vector3.ONE * pulse

func _reveal_hologram(orb: Node3D) -> Tween:
	var destination := orb.position - Vector3(0, 0, 3.0)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(orb, "position", destination, 0.72).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(orb, "scale", Vector3.ONE * 0.62, 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return tween

func _on_hologram_input_event(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_index: int, index: int) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_open_track(index)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_open_track(index)

func _open_track(index: int) -> void:
	if index < 0 or index >= TRACKS.size() or active_world != null:
		return
	selected_track = index
	current_lesson = -1
	lesson_controls.visible = false
	current_screen = "portal"
	sequence_running = false
	if is_instance_valid(character) and character.has_method("think"):
		character.call("think")
	_tts_cancel_generation += 1
	if DisplayServer.tts_is_speaking():
		DisplayServer.tts_stop()
	for panel in holograms:
		if is_instance_valid(panel):
			panel.queue_free()
	holograms.clear()
	await _enter_thematic_world(index)

func _enter_thematic_world(index: int) -> void:
	if world_viewport == null or portal_controller == null or character == null or camera == null:
		push_error("Не удалось запустить переход: компоненты 3D-мира не готовы.")
		current_screen = "universe"
		return
	var world_script: Script = load("res://scripts/eon_thematic_world.gd")
	active_world = Node3D.new()
	active_world.set_script(world_script)
	active_world.call("configure", index)
	set_meta("academy_camera_before_world", camera)
	if index == 0:
		# Fit the complete head unit and its lower control dock inside a portrait phone viewport.
		active_world.scale = Vector3.ONE * 0.55
		active_world.connect("cockpit_action_requested", Callable(self, "_on_cockpit_action_requested"))
		active_world.connect("learning_object_selected", Callable(self, "_on_learning_object_selected"))
	elif index == 1:
		# Smart-home set is deliberately compact; the 3x2 device grid remains inside portrait safe bounds.
		active_world.scale = Vector3.ONE * 0.52
	active_world.visible = false
	world_viewport.add_child(active_world)
	var portal: Node3D = portal_controller.call("create_portal", world_viewport, Vector3(0.0, 0.0, -2.35))
	await portal_controller.call("transition_to_world", camera, character, portal, active_world, Vector3(0.0, 0.0, 0.0), opening_darkness)
	# Activate the shared free-look camera only after the cinematic portal transit.
	active_world.call("_add_first_person_camera")
	var camera_rig := active_world.get_node_or_null("NEONFirstPersonCameraRig") as Node3D
	if camera_rig != null:
		var player_view := camera_rig.get_node_or_null("PlayerViewCamera") as Camera3D
		if player_view != null:
			camera = player_view
	if index == 0:
		# NEON stays fully visible beside the head unit, within the portrait safe area.
		character.position = Vector3(1.28, 1.45, 0.25)
		character.scale = Vector3.ONE * 0.38
	elif index == 1:
		# Lower NEON into the bottom safe zone so the complete character remains in frame.
		character.position = Vector3(0.0, -2.35, 0.25)
		character.scale = Vector3.ONE * 0.36
	current_screen = "world"
	controls.get_child(0).text = "В академию"
	lesson_controls.visible = false
	_show_world_holograms(index)
	await _say("Мы в теме «%s». С чего начнём?" % str(TRACKS[index].title), 3.0)

func _show_world_holograms(topic_index: int) -> void:
	for old_orb in world_holograms:
		if is_instance_valid(old_orb):
			old_orb.queue_free()
	world_holograms.clear()
	# Automotive learning is presented directly on the head-unit launcher, not as floating orbs.
	if topic_index == 0:
		return
	var topics: Array[String] = _world_subtopics(topic_index)
	for i in range(topics.size()):
		var orb := Node3D.new()
		orb.name = "WorldSubtopic_%02d" % i
		if topic_index == 1:
			# Smart-home shortcuts use a compact two-column grid, never a wide off-screen row.
			var smart_column := i % 2
			var smart_row := int(i / 2)
			orb.position = Vector3(-0.72 + float(smart_column) * 1.44, 1.05 - float(smart_row) * 0.72, -1.35)
			orb.scale = Vector3.ONE * 0.66
		else:
			var grid_column := i % 2
			var grid_row := int(i / 2)
			orb.position = Vector3(-0.72 + float(grid_column) * 1.44, 0.85 - float(grid_row) * 0.82, -1.35)
			orb.scale = Vector3.ONE * 0.72
		world_viewport.add_child(orb)

		var plasma := MeshInstance3D.new()
		plasma.name = "SubtopicCore"
		var plasma_mesh := SphereMesh.new()
		plasma_mesh.radius = 0.195
		plasma_mesh.height = 0.39
		plasma_mesh.radial_segments = 48
		plasma_mesh.rings = 32
		plasma.mesh = plasma_mesh
		var plasma_material := ShaderMaterial.new()
		var plasma_shader := Shader.new()
		plasma_shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 19.19);
	return fract(p.x * p.y);
}
void fragment() {
	vec2 uv = UV;
	float t = TIME;
	float a = uv.x * 6.28318;
	float b = (uv.y - 0.5) * 3.14159;
	float n = hash21(floor(vec2(a * 13.0, b * 17.0) + t * 0.7));
	float arc1 = pow(max(0.0, sin(a * 8.0 + sin(b * 13.0 - t * 2.8) * 2.6 + t * 3.0)), 17.0);
	float arc2 = pow(max(0.0, sin(a * 5.0 - b * 18.0 + sin(a * 9.0 + t * 2.0) * 2.0)), 22.0);
	float arc3 = pow(max(0.0, sin(a * 13.0 + b * 7.0 - t * 4.0 + n)), 26.0);
	float arcs = clamp(arc1 * 0.8 + arc2 * 0.65 + arc3 * 0.5, 0.0, 1.0);
	float nucleus = exp(-abs(b) * 4.0);
	vec3 energy = mix(vec3(0.012, 0.12, 0.36), vec3(0.12, 0.76, 1.0), 0.25 + arcs * 0.8);
	energy = mix(energy, vec3(0.86, 0.98, 1.0), nucleus * 0.48 + arcs * 0.42);
	ALBEDO = energy;
	EMISSION = energy * (1.0 + arcs * 4.8 + nucleus * 1.5);
	ALPHA = 0.30 + arcs * 0.62;
}
"""
		plasma_material.shader = plasma_shader
		plasma.material_override = plasma_material
		orb.add_child(plasma)

		var label := Label3D.new()
		label.name = "SubtopicLabel"
		label.text = topics[i]
		label.font_size = 18
		label.pixel_size = 0.0032
		label.position = Vector3(0.0, -0.43, 0.0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.modulate = Color("#eafaff")
		orb.add_child(label)

		var area := Area3D.new()
		area.name = "TouchTarget"
		area.input_ray_pickable = true
		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = 0.48
		collision.shape = shape
		area.add_child(collision)
		area.input_event.connect(_on_world_subtopic_input_event.bind(topic_index, i))
		orb.add_child(area)
		world_holograms.append(orb)

func _world_subtopics(topic_index: int) -> Array[String]:
	match topic_index:
		0:
			return ["Wi-Fi и интернет", "Bluetooth", "Навигация", "Android Auto / CarPlay", "Камера заднего вида", "Датчики TPMS"]
		1:
			return ["Подготовка и Wi-Fi", "Станция Мини 3", "ИК-пульт YNDX-0006", "Умная лампочка", "Светодиодная лента", "Хаб и Zigbee", "Сценарии", "Решение проблем"]
		2:
			return ["Настройки Android", "Подключения", "Приложения", "Файлы"]
		3:
			return ["Интернет и Wi-Fi", "Smart TV", "Приложения", "Изображение"]
		4:
			return ["Первый запрос", "Изображения", "Видео", "Полезные AI-сервисы"]
		5:
			return ["Установка APK", "Безопасность", "Полезные приложения"]
		_:
			return ["Изображения", "Видео", "Звук", "Творческие инструменты"]

func _on_world_subtopic_input_event(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_index: int, topic_index: int, subtopic_index: int) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_open_world_subtopic(topic_index, subtopic_index)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_open_world_subtopic(topic_index, subtopic_index)

func _open_world_subtopic(topic_index: int, subtopic_index: int) -> void:
	if current_screen != "world":
		return
	for orb in world_holograms:
		if is_instance_valid(orb):
			orb.visible = false
	if topic_index == 0:
		var car_lessons := [0, 3, 4, 19, 20, 21]
		_show_lesson(car_lessons[clampi(subtopic_index, 0, car_lessons.size() - 1)])
	elif topic_index == 1:
		var smart_home_lessons := [8, 15, 16, 17, 18, 10, 13, 14]
		_show_lesson(smart_home_lessons[clampi(subtopic_index, 0, smart_home_lessons.size() - 1)])
	elif topic_index == 3 and subtopic_index == 0:
		_show_lesson(1)
	elif topic_index == 4 and subtopic_index == 0:
		_show_lesson(2)
	else:
		var topics := _world_subtopics(topic_index)
		var chosen := topics[subtopic_index]
		_show_topic_or_lesson(chosen)

func _on_cockpit_action_requested(action_id: String) -> void:
	if current_screen != "world" or selected_track != 0:
		return
	for orb in world_holograms:
		if is_instance_valid(orb):
			orb.visible = false
	var lesson_by_action := {
		"wifi": 0,
		"bluetooth": 3,
		"navigation": 4,
		"settings": 5,
		"media": 6,
		"audio": 6
	}
	if lesson_by_action.has(action_id):
		active_world.call("highlight_cockpit_control", action_id)
		if is_instance_valid(character):
			active_world.call("show_cockpit_guide", action_id, character.global_position + Vector3(0.58, 0.12, 0.0))
		_show_lesson(int(lesson_by_action[action_id]))


func _on_learning_object_selected(object_id: String) -> void:
	if current_screen != "world" or selected_track != 0 or not is_instance_valid(active_world):
		return
	var lesson_by_object := {
		"amplifier_overview": 22,
		"amplifier_signal_inputs": 23,
		"amplifier_channel_outputs": 24,
		"amplifier_gain_filters": 25,
		"amplifier_power_safety": 26
	}
	if not lesson_by_object.has(object_id):
		return
	var target := active_world.get_node_or_null("FourChannelAmplifier/Hotspot_" + object_id) as Node3D
	if target != null:
		var camera_rig := active_world.get_node_or_null("NEONFirstPersonCameraRig") as Node3D
		if camera_rig != null and camera_rig.has_method("guide_to_node"):
			camera_rig.call("guide_to_node", target, 1.8, 1.0)
		if is_instance_valid(character):
			var neon_destination := target.global_position + Vector3(-0.55, 0.55, 0.0)
			var neon_tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			neon_tween.tween_property(character, "global_position", neon_destination, 1.0)
	_show_lesson(int(lesson_by_object[object_id]))

func _show_topic_or_lesson(title: String) -> void:
	if current_lesson >= 0:
		return
	current_screen = "world_lesson" if is_instance_valid(active_world) else "track"
	lesson_controls.visible = true
	lesson_controls.get_child(0).visible = false
	var next_button := lesson_controls.get_node("NextLessonStep") as Button
	next_button.text = "Скоро"
	next_button.disabled = true
	_say("Давайте разберём тему «%s». Я буду объяснять всё последовательно и простыми словами. Подробные практические шаги для этого направления будут добавлены отдельно." % title, 4.5)

func _show_lesson(index: int) -> void:
	if index < 0 or index >= LESSONS.size():
		return
	current_screen = "world_lesson" if is_instance_valid(active_world) else "track"
	if is_instance_valid(character) and character.has_method("greet"):
		character.call("greet")
	current_lesson = index
	var saved_step := int(progress.get_value("lessons", "lesson_%d_step" % index, 0))
	lesson_step = clampi(saved_step, 0, LESSONS[index].steps.size())
	lesson_controls.visible = true
	lesson_support_controls.visible = true
	lesson_controls.get_child(0).visible = true
	lesson_text.visible = true
	var lesson_panel := get_node("CinematicCaptions/LessonInstructionPanel") as PanelContainer
	lesson_panel.visible = true
	_lesson_sequence_generation += 1
	_present_lesson_step(true)

func _save_current_lesson_progress() -> void:
	if current_lesson < 0 or current_lesson >= LESSONS.size():
		return
	progress.set_value("lessons", "lesson_%d_step" % current_lesson, lesson_step)
	progress.set_value("lessons", "lesson_%d_completed" % current_lesson, lesson_step >= LESSONS[current_lesson].steps.size())
	_save_progress()

func _lesson_not_worked() -> void:
	if current_lesson < 0:
		return
	var line := "Ничего страшного. Не переходите дальше. Останьтесь на этом шаге, проверьте название меню и повторите действие спокойно. Я подожду."
	_say(line, _estimate_speech_duration(line))

func _repeat_lesson_step() -> void:
	if current_lesson < 0 or current_lesson >= LESSONS.size():
		return
	if lesson_step >= LESSONS[current_lesson].steps.size():
		lesson_step = 0
		_save_current_lesson_progress()
	_present_lesson_step(true)

func _show_lesson_help() -> void:
	if current_lesson < 0:
		return
	var line := "Давайте разберёмся. Сверьте модель устройства и названия пунктов с инструкцией производителя. Не меняйте неизвестные параметры и не отправляйте мне пароли, PIN-коды или коды подтверждения. Если экран отличается, остановитесь на этом шаге."
	_say(line, _estimate_speech_duration(line))

func _next_lesson_step() -> void:
	if current_lesson < 0:
		return
	var lesson: Dictionary = LESSONS[current_lesson]
	if lesson_step < lesson.steps.size():
		_lesson_sequence_generation += 1
		lesson_step += 1
		_save_current_lesson_progress()
		_present_lesson_step(true)

func _previous_lesson_step() -> void:
	if current_lesson < 0:
		return
	_lesson_sequence_generation += 1
	lesson_step = maxi(0, lesson_step - 1)
	_save_current_lesson_progress()
	_present_lesson_step(true)

func _close_lesson() -> void:
	_lesson_sequence_generation += 1
	current_lesson = -1
	if is_instance_valid(lesson_text):
		lesson_text.visible = false
	var lesson_panel := get_node_or_null("CinematicCaptions/LessonInstructionPanel") as PanelContainer
	if lesson_panel != null:
		lesson_panel.visible = false
	lesson_controls.visible = false
	lesson_support_controls.visible = false
	lesson_controls.get_child(0).visible = true
	caption.text = ""
	caption.visible = false
	if is_instance_valid(active_world):
		current_screen = "world"
		controls.get_child(0).text = "В академию"
		_show_world_holograms(selected_track)
	else:
		current_screen = "universe"
		_restore_academy_topics()
		controls.get_child(0).text = "К темам"

func _present_lesson_step(announce: bool = true) -> void:
	if current_lesson < 0 or current_lesson >= LESSONS.size():
		return
	var lesson: Dictionary = LESSONS[current_lesson]
	var steps: Array = lesson.steps
	var next_button := lesson_controls.get_node("NextLessonStep") as Button
	var previous_button := lesson_controls.get_child(0) as Button
	previous_button.disabled = lesson_step == 0
	if lesson_step >= steps.size():
		if is_instance_valid(character) and character.has_method("celebrate_success"):
			character.call("celebrate_success")
		next_button.text = "Урок завершён"
		next_button.disabled = true
		_save_current_lesson_progress()
		lesson_text.text = "УРОК ЗАВЕРШЁН\n\n%s\n\nВсе шаги пройдены." % lesson.title
		if announce:
			var finish_line := "Отлично. Мы прошли урок «%s»." % lesson.title
			_say(finish_line, _estimate_speech_duration(finish_line))
		return
	next_button.disabled = false
	next_button.text = "Готово, дальше"
	lesson_text.text = "УРОК: %s\nШАГ %d ИЗ %d\n\n%s" % [lesson.title, lesson_step + 1, steps.size(), str(steps[lesson_step])]
	if announce:
		var spoken_line := "Шаг %d из %d. %s" % [lesson_step + 1, steps.size(), str(steps[lesson_step])]
		if selected_track == 1 and current_screen == "world_lesson" and lesson_step == 0:
			spoken_line = "Следующий урок: %s. %s" % [lesson.title, spoken_line]
		_say(spoken_line, _estimate_speech_duration(spoken_line))

func _skip_intro() -> void:
	if not sequence_running:
		if current_screen == "world":
			_return_to_academy()
		elif current_screen == "world_lesson":
			_close_lesson()
		elif current_screen == "track":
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
	_restore_academy_topics()
	current_screen = "universe"
	controls.get_child(0).text = "К темам"
	intro_seen = true
	_save_progress()
	caption.text = ""
	caption.visible = false

func _return_to_academy() -> void:
	if not is_instance_valid(active_world) or portal_controller == null:
		return
	current_screen = "returning"
	lesson_controls.visible = false
	for orb in world_holograms:
		if is_instance_valid(orb):
			orb.queue_free()
	world_holograms.clear()
	await portal_controller.call("return_to_academy", camera, character, active_world, Vector3(0, -1.96, 3.6), opening_darkness)
	active_world = null
	var academy_camera := get_meta("academy_camera_before_world", null) as Camera3D
	if academy_camera != null:
		camera = academy_camera
		camera.current = true
	remove_meta("academy_camera_before_world")
	current_screen = "universe"
	controls.get_child(0).text = "К темам"
	_restore_academy_topics()

func _restore_academy_topics() -> void:
	# Rebuild the seven academy orbs through the same entrance animation as first launch.
	# Keep restored topics at the same final scale as the initial reveal (0.78), never at the spawn scale (0.08).
	# _create_hologram starts each orb at scale 0.08 and three units behind its final position.
	for old_panel in holograms:
		if is_instance_valid(old_panel):
			old_panel.queue_free()
	holograms.clear()
	for index in range(TRACKS.size()):
		var panel := _create_hologram(index)
		_reveal_hologram(panel)

func _returning_visit() -> void:
	# Returning users get a short welcome, not the full cinematic again.
	key_light.light_energy = 1.35
	rim_light.light_energy = 1.55
	opening_darkness.color.a = 0.0
	character.position = Vector3(0, -1.96, 3.6)
	controls.visible = true
	controls.get_child(0).text = "К темам"
	lesson_controls.visible = false
	current_screen = "universe"
	# Use the same reveal path as every other return so returning users never see spawn-scale orbs.
	_restore_academy_topics()
	await _say("С возвращением! Я NEON. Продолжим изучать технологии вместе.", 3.4)
	caption.text = ""
	caption.visible = false

func _toggle_sound() -> void:
	sound_enabled = not sound_enabled
	if not sound_enabled:
		_tts_cancel_generation += 1
		DisplayServer.tts_stop()
		(get_node_or_null("CinematicWhoosh") as AudioStreamPlayer).stop()
		(get_node_or_null("HologramChime") as AudioStreamPlayer).stop()
		(get_node_or_null("PortalOpeningSound") as AudioStreamPlayer).stop()
		(get_node_or_null("PortalTravelSound") as AudioStreamPlayer).stop()
		(get_node_or_null("PortalArrivalSound") as AudioStreamPlayer).stop()
		(get_node_or_null("PortalReturnSound") as AudioStreamPlayer).stop()
	controls.get_child(1).text = "Звук: вкл." if sound_enabled else "Звук: выкл."
	_save_progress()

func _exit_tree() -> void:
	DisplayServer.tts_stop()
