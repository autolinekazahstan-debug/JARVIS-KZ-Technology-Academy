# JARVIS KZ Technology Academy

## Visual acceptance

The canonical character appearance is locked in [docs/NEON_CHARACTER_CANON.md](docs/NEON_CHARACTER_CANON.md). This specification is the single source of truth for the model, materials, ornament placement, proportions, four required views, animation behavior and acceptance checks. Do not ask the user to redesign or reconfirm these details.

The mandatory NEON visual requirements and APK gate are documented in [docs/VISUAL_ACCEPTANCE_GATE.md](docs/VISUAL_ACCEPTANCE_GATE.md). Current asset research and known blockers are tracked in [docs/NEON_ASSET_RESEARCH_2026-12-06.md](docs/NEON_ASSET_RESEARCH_2026-12-06.md).


> **Постоянное имя главного персонажа: NEON (НЕОН).** Имя утверждено пользователем 6 декабря 2026 года и является окончательным. Во всех новых текстах, интерфейсах, озвучке и материалах использовать только NEON. Старые `EON`/`JARVIS_EON` в именах файлов, классов и узлов Godot могут временно сохраняться как технические идентификаторы ради совместимости, но это не имя персонажа.

**Статус на 6 декабря 2026:** базовая версия ранее проходила CI и экспортировала Android ARM64 debug APK. Текущая ветка `fix/neon-visual-acceptance-real-assets` содержит новые визуальные изменения; её smoke-тесты и Android-сборка проверяются отдельно. Ни один APK этой ветки не считается принятым до полного прохождения CI и проверки визуальных критериев. Проверка на физическом устройстве ещё не выполнена; голосовой слой не считать реализованным.

JARVIS KZ Technology Academy — Android-приложение в формате интерактивной технологической академии для начинающих пользователей любого возраста. Главный проводник — дружелюбный анимированный 3D-персонаж NEON, который встречает пользователя, объясняет технологии простым русским языком и сопровождает обучение.

## Утверждённый образ NEON

- **Внешность (неизменяемый канон):** элегантный EVE-inspired парящий робот-компаньон с вытянутым яйцевидным/каплевидным корпусом, интегрированной верхней частью, чёрной овальной лицевой панелью, двумя голубыми глазами, небольшими боковыми плавниками и золотыми казахскими орнаментами. Только по [единственному утверждённому визуальному эталону](docs/JARVIS_VISUAL_REFERENCE.md). Не делать шар, квадрат, простую капсулу или гуманоид. Не спрашивать пользователя повторно о внешности.
- **Голос:** максимально естественный мужской, тёплый, спокойный и разборчивый, с естественной русской интонацией.
- Эти требования обязательны для всех следующих этапов. Отходить от них или заменять их упрощёнными вариантами без нового согласования нельзя.

## Главная идея

Сделать современные технологии доступными людям, которым сложно начать пользоваться ИИ, Android-устройствами и цифровыми инструментами. Для первых уроков достаточно Android-смартфона; программирование и знание английского не требуются.

## Основные направления

1. **Автомобильные технологии:** Android-магнитолы, прошивки, настройка и приложения.
2. **Умный дом:** Smart TV, Android-проекторы, домашние серверы и Windows.
3. **Искусственный интеллект:** ChatGPT, голосовые помощники и ИИ-агенты.
4. **Создание приложений:** APK, сайты и собственные проекты со смартфона.
5. **Медиа и творчество:** видео, фотографии, дизайн и социальные сети.

## Принципы проекта

- Русскоязычный и понятный интерфейс.
- Обучение с нуля, пошагово, на реальных примерах.
- 3D-персонаж — проводник, а не декоративная заставка.
- Бесплатные и open-source решения в приоритете.
- Проверять лицензии, безопасность, совместимость и реальную работоспособность.
- Не обещать функции, которые ещё не реализованы.
- Сначала небольшой работающий прототип, затем расширение.
- Не снижать утверждённые требования к образу и голосу NEON ради упрощения реализации.

## Предварительный технологический стек

- **Godot 4** — 3D-сцена, персонаж и интерактивный интерфейс; подтвердить тестовым Android export.
- **Android APK** — первая целевая платформа.
- **Android Speech / Text-to-Speech или альтернативный движок** — оценить по качеству русского мужского голоса, офлайн-возможностям, лицензии и размеру APK.
- **ИИ-консультант** — подключаемый модуль; провайдер и режим работы выбрать после оценки стоимости, приватности и доступности.
- **Локальное хранение** — прогресс обучения на устройстве; серверное расширение предусмотреть архитектурно, но не делать обязательным для первого прототипа.
- **YouTube и Telegram** — внешние источники видео, инструкций и сообщества.

## Этапы

1. Утверждённая концепция, образ и голос NEON — зафиксированы.
2. Исходный каркас Godot 4 — добавлен; редакторная проверка, запуск и Android export ещё не выполнены.
3. Подготовка и проверка 3D-модели негуманоидного парящего робота NEON, материалов и базовых анимаций; параллельно — тест естественного мужского русского голоса.
4. Первый APK: главный экран, выбор направлений, навигация и первый интерактивный урок.
5. Голосовое общение и ИИ-консультант.
6. Библиотека уроков, видео, инструкций и практических заданий.
7. Запуск Telegram, YouTube, TikTok и Instagram и продвижение академии.

## Текущее состояние MVP-каркаса

В `godot/` находятся стартовая сцена, приветствие, домашний экран с пятью направлениями, экран направления, четырёхшаговый урок, локальное сохранение прогресса и настройки. На приветственном и главном экранах отображается нативный 3D-персонаж NEON. Переключатель звука сохраняет настройку, но аудио ещё не подключено.

**Ожидает подтверждения:** успешный CI этой версии, экспорт нового APK, установка и визуальный smoke-test на телефоне. Подробности — в [техническом статусе](docs/TECHNICAL_SPIKE.md) и [README каркаса Godot](godot/README.md).

## Продвижение

- APK — основная точка входа в академию.
- Telegram — сообщество, инструкции, поддержка и анонсы.
- YouTube — подробные уроки.
- TikTok — короткие практические демонстрации.
- Instagram — публикации, визуальные материалы и продвижение.

## Документация разработки

- [Техническое задание MVP](docs/MVP_SPEC.md)
- [Автоматическая проверка Godot в GitHub Actions](docs/CI_VALIDATION.md)
- [Android debug APK export](docs/ANDROID_EXPORT.md)
- [Утверждённый визуальный эталон NEON](docs/JARVIS_VISUAL_REFERENCE.md)
- [Визуальный бриф NEON](docs/JARVIS_CHARACTER_BRIEF.md)
- [Библиотека визуальных референсов](docs/JARVIS_VISUAL_REFERENCE_LIBRARY.md)
- [Требования к 3D-ассету и проверке модели](docs/3D_ASSET_PIPELINE.md)
- [Реестр бесплатного открытого стека и лицензий](docs/OPEN_SOURCE_STACK.md)
- [Runtime-сцена и поведение NEON](docs/JARVIS_RUNTIME_CONTROLLER.md)
- [UX-сценарий и структура экранов](docs/UX_FLOW.md)
- [Реестр решений и предложений](docs/DECISIONS_AND_IDEAS.md)
- [Общая дорожная карта](docs/PROJECT_PLAN.md)

## Правила фиксации и изменения курса

Утверждённые пользователем требования обязательны. Новые идеи не подменяют их. Изменения вносятся небольшими проверяемыми шагами в отдельной ветке, проверяются чтением и оформляются через Pull Request. Не выполнять слияние без отдельного разрешения пользователя; не менять публичность репозитория, секреты и разрешения.

**Текущий технический результат:** визуальный канон закреплён в `docs/JARVIS_VISUAL_REFERENCE.md`. Процедурная модель заменяется настоящим rigged GLB, который воспроизводимо строится локальным Blender Python-сценарием из открытого ПО. Проверка формы, импорта и анимаций выполняется в GitHub Actions; визуальная приёмка рендера и APK ещё не завершена. Пользователь не должен запускать инструменты разработки на телефоне.


Обновление дизайна NEON: гладкий яйцевидный парящий робот-компаньон с чёрным овальным экраном лица, голубыми глазами и золотыми казахскими орнаментами. Проверка и Android ARM64 APK: автоматический workflow запускается изменением с маркером `[build-apk]`.


**Обязательное решение от 6 декабря 2026:** единственный визуальный эталон — EVE-inspired белый летающий робот-компаньон с казахскими золотыми орнаментами. Предыдущая версия силуэта отменена. Все детали и запреты закреплены в `docs/JARVIS_VISUAL_REFERENCE.md`. Коммит для автоматической проверки и сборки Android APK.


## Последняя подтверждённая контрольная точка

Разработка продолжается от [контрольной точки 6 декабря 2026](docs/BUILD_CHECKPOINT_2026-12-06.md). Последняя успешная сборка: [GitHub Actions #414](https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47633126872), commit `69ddcfacf59a44385f48a6b0ffd611a8826991d0`. В ней добавлены кинематографическая атмосфера, bloom, depth fog, процедурное небо, динамическая подсветка портала, холодный контровой и тёплый акцентный прожекторы, а также едва заметное движение камеры. APK автоматически проверен и экспортирован; визуальная приёмка этой новой сборки на устройстве ожидается. Не повторять заново реализованные этапы EON, шаровой молнии, порталов и автомобильного интерфейса. PR #17 остаётся Draft и не сливается без отдельного разрешения.


## Переработка орнаментов EON — 6 декабря 2026

Предыдущие тонкие золотые линии на корпусе не прошли визуальную проверку: на экране телефона они практически не читались. Они заменены более крупной композицией на передней поверхности корпуса:

- две симметричные эмблемы «қошқар мүйіз» с выраженными завитками;
- широкая золотая линия-воротник под лицевой панелью;
- геометрическая казахская плетёнка на нижней части груди;
- отдельные золотые акценты на плечах;
- усиленное золотое свечение и двусторонние поверхности декоративных трубок, чтобы орнамент не исчезал при изменении угла обзора.

Орнамент строится по кривизне корпуса, а не располагается плоской наклейкой перед роботом. Smoke test теперь проверяет наличие всех крупных элементов, их положение на видимой передней стороне и параметры материала. Новый Android APK должен пройти CI и экспорт, после чего требуется визуальная проверка на телефоне. До этой проверки нельзя считать дизайн принятым.


## Kazakh ornament and greeting acceptance

The EON character uses a historically grounded Kazakh decorative composition rather than generic gold swirls:

- **Қошқар мүйіз**: a symmetrical pair of horn curls connected to one central stem on the front shell.
- **Су өрнегі**: a continuous raised double-edge ribbon spiralling around the complete 3D body, including its sides and back.
- **Тұмарша**: repeating diamond stitches integrated into the wrapped ribbon.
- **Құс қанаты**: feather-like motifs attached directly to both moving side petals.

On the greeting animation, the right petal rises in a deliberate wave while its feather ornament moves with it. Smoke tests check the ribbon, motif count, petal attachment, and actual greeting rotation. This is a visual implementation checkpoint; final appearance still requires inspection on a physical Android display. Validation request: full ARM64 Android APK build for the wrapped ornament and greeting-petal pass.


## Утверждённый визуальный эталон NEON

С 6 декабря 2026 года канонический образ NEON — белый глянцевый перламутровый робот с отдельной округлой головой, чёрной овальной лицевой панелью, двумя голубыми глазами-полумесяцами, вытянутыми боковыми лопастями и аккуратной золотой казахской отделкой. Фон академии — футуристический сине-золотой интерьер с панорамным ночным городом Астана и круглой светящейся голубой платформой. Интерьер и персонаж реализуются как 3D-сцена; NEON не является плоской картинкой.


## Канонический референс NEON и академии — 6 декабря 2026

Последнее загруженное пользователем изображение `1002147119.png` (1536×1404) полностью заменяет прежние словесные описания персонажа и фона. Это единственный визуальный эталон для двух этапов: (1) перенос композиции академии, панорамной Астаны, растений, мебели, отражающего пола и круглой голубой платформы в отдельную 3D-сцену; (2) точная доработка NEON с перламутровой округлой головой, чёрным лицом, голубыми глазами-полумесяцами, каплевидным корпусом, двумя длинными узкими орнаментированными лопастями, золотой эмблемой и узкой вертикальной орнаментальной лентой. При приветствии одна лопасть поднимается и 2–3 раза мягко машет, вторая остаётся неподвижной. Никаких больших «усов» из золотых завитков и широкой спирали вокруг всего корпуса.

Подробный канон и критерии визуальной приёмки: [docs/JARVIS_VISUAL_REFERENCE.md](docs/JARVIS_VISUAL_REFERENCE.md). Исходный PNG пока приложен в разговоре; бинарная загрузка в GitHub недоступна через текущий текстовый Contents-инструмент, поэтому не утверждать, что файл уже закоммичен. Визуальная приёмка выполняется по скриншоту Android APK, а не только по успешному запуску Godot.


<!-- [build-apk] Validate the approved NEON reference composition, revised ornament and greeting pass. -->


<!-- [build-apk] Verify NEON proportions, front-facing labels and academy composition regression tests. -->


## Free NEON character asset pipeline

- Source: `godot/tools/build_neon_character.py`, a deterministic Blender Python build script.
- Runtime asset: `godot/assets/models/neon_character.glb`, generated during CI from the source script.
- Model contains a skeletal rig and five required animation states: Idle, Greeting, Listening, Thinking, Success.
- The GLB is imported by `godot/scenes/jarvis_eon_model.tscn`; `neon_rigged_model_controller.gd` maps the character states to imported clips.
- Blender is free/open-source. The pipeline uses no paid generators, credit systems, API keys, external textures or runtime network access.
- CI validates GLB structure, skin, mesh count and clip names, then uploads a render preview for visual review.
- The model is an original scripted Blender asset, not an imported low-poly placeholder. Its visual approval remains pending until the render is inspected.
- The exact approved room image remains a separate binary-asset blocker. The scene intentionally keeps the reference image intact and hides the additional 3D robot while the original figure remains in that image.


## Canonical NEON character reference — 7 December 2026

The user supplied the canonical four-view NEON design reference on 7 December 2026. The character must match its smooth white pearl ceramic shell, large rounded head, deep black oval face visor, two bright cyan oval eyes, turquoise Kazakh ornamental scrollwork with restrained gold inlay, broad decorated chest shield, ornamented back, and slim articulated side arms. This image supersedes earlier generic/procedural mascot interpretations. The Blender source `godot/tools/build_neon_character.py` was revised to model these features and export the rigged GLB locally. A successful export or mesh-count check is not visual approval: inspect the rendered preview against the supplied reference before acceptance.
